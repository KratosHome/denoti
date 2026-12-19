import ActivityKit
import Flutter
import UIKit
import UserNotifications

@available(iOS 17.0, *)
@MainActor
final class TimerActivityController {
    static let shared = TimerActivityController()
    private typealias Card = Activity<TimerAttributes>
    private let defaults = UserDefaults.standard
    private let notificationKey = "timer.notifications"
    private let displayKey = "timer.lockScreen"
    private let sessionKey = "timer.presentation"
    private var channel: FlutterMethodChannel?
    private var queue: Task<Void, Never>?

    private struct Session: Codable {
        let token: String
        let timer: TimerSnapshot
    }

    private struct Command: Encodable {
        let action: TimerCommand
        let timer: TimerSnapshot
    }

    private struct Response: Decodable {
        let applied: Bool
        let snapshot: TimerSnapshot?
        let cancel: String?
    }

    private var last: Session? {
        guard let data = defaults.data(forKey: sessionKey) else { return nil }
        return try? JSONDecoder().decode(Session.self, from: data)
    }

    private var showTimer: Bool { defaults.object(forKey: displayKey) as? Bool ?? true }
    private var allowed: Bool { ActivityAuthorizationInfo().areActivitiesEnabled }
    private var current: Card? {
        Card.activities.first { $0.activityState == .active || $0.activityState == .stale }
    }

    func register(_ messenger: FlutterBinaryMessenger) {
        let bridge = FlutterMethodChannel(name: "app.denoti.journal/timer-activity", binaryMessenger: messenger)
        channel = bridge
        bridge.setMethodCallHandler { [weak self] call, result in
            guard let self else { return result(FlutterMethodNotImplemented) }
            let previous = self.queue
            self.queue = Task {
                await previous?.value
                do {
                    switch call.method {
                    case "settings":
                        result(await self.settings())
                    case "configure":
                        guard let values = call.arguments as? [String: Bool],
                              let display = values["lockScreen"], let alerts = values["notifications"]
                        else { throw TimerActivityError.unavailable }
                        self.defaults.set(alerts, forKey: self.notificationKey)
                        self.defaults.set(display, forKey: self.displayKey)
                        if !display { await self.end() }
                        result(await self.settings())
                    case "sync":
                        let timer = try (call.arguments as? String).map {
                            try JSONDecoder().decode(TimerSnapshot.self, from: Data($0.utf8))
                        }
                        try await self.publish(timer)
                        result(self.allowed ? "ok" : "denied")
                    default: result(FlutterMethodNotImplemented)
                    }
                } catch {
                    result(FlutterError(code: "timer", message: error.localizedDescription, details: nil))
                }
            }
        }
    }

    func disconnect() {
        channel?.setMethodCallHandler(nil)
        channel = nil
    }

    private func settings() async -> [String: Any] {
        let permission = await UNUserNotificationCenter.current().notificationSettings()
        let notify = defaults.object(forKey: notificationKey) as? Bool ?? true
        var result: [String: Any] = [
            "notifications": notify,
            "notificationsAllowed": permission.authorizationStatus != .denied,
            "lockScreen": showTimer,
            "allowed": allowed
        ]
        if let last, last.timer.startedUs == nil, current?.content.state.token == last.token {
            result["pausedKey"] = last.timer.key
        }
        return result
    }

    private func end() async {
        defaults.removeObject(forKey: sessionKey)
        for activity in Card.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    private func publish(_ timer: TimerSnapshot?) async throws {
        guard showTimer, allowed, let timer else {
            await end()
            return
        }
        let previous = last
        if previous?.timer == timer, previous?.token == current?.content.state.token { return }
        let session = Session(token: UUID().uuidString, timer: timer)
        let state = timer.presentation(token: session.token)
        let content = ActivityContent(state: state, staleDate: state.endsAt)
        if let current {
            await current.update(content)
        } else {
            // Respect a swipe to dismiss the card until the user starts another interval.
            if let old = previous?.timer, old.key == timer.key, old.startedUs == timer.startedUs { return }
            guard UIApplication.shared.applicationState == .active, state.startedAt != nil else { return }
            _ = try Card.request(attributes: TimerAttributes(), content: content, pushType: nil)
        }
        defaults.set(try JSONEncoder().encode(session), forKey: sessionKey)
    }

    func perform(_ action: TimerCommand, token: String) async throws {
        let previous = queue
        let task = Task {
            await previous?.value
            try await self.execute(action, token: token)
        }
        queue = Task { _ = try? await task.value }
        try await task.value
    }

    private func execute(_ action: TimerCommand, token: String) async throws {
        guard showTimer, allowed, let session = last, session.token == token,
              let card = current, card.content.state.accepts(action, token: token, now: Date())
        else { throw TimerActivityError.unavailable }
        let request = try JSONEncoder().encode(Command(action: action, timer: session.timer))
        let input = String(decoding: request, as: UTF8.self)
        let output: String?
        if let channel {
            output = await withCheckedContinuation { reply in
                channel.invokeMethod("command", arguments: input) { reply.resume(returning: $0 as? String) }
            }
        } else {
            output = await TimerWorker().run(input)
        }
        guard let output else { throw TimerActivityError.unavailable }
        let response = try JSONDecoder().decode(Response.self, from: Data(output.utf8))
        if response.applied, let id = response.cancel, id.hasPrefix("denoti.timer.") {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
        }
        try await publish(response.snapshot)
        if !response.applied { throw TimerActivityError.unavailable }
    }
}

// On a cold start iOS runs the intent in the app without creating a scene.
// Reuse the same Dart transaction and scheduling rules as the visible app.
@available(iOS 17.0, *)
@MainActor
private final class TimerWorker {
    private let engine = FlutterEngine(name: "denoti-timer", project: nil, allowHeadlessExecution: true)
    private var reply: CheckedContinuation<String?, Never>?

    func run(_ input: String) async -> String? {
        guard engine.run(withEntrypoint: "timerCommandMain") else { return nil }
        let bridge = FlutterMethodChannel(name: "app.denoti.journal/timer-command", binaryMessenger: engine.binaryMessenger)
        defer {
            bridge.setMethodCallHandler(nil)
            engine.destroyContext()
        }
        return await withCheckedContinuation { continuation in
            reply = continuation
            bridge.setMethodCallHandler { [weak self] call, result in
                switch call.method {
                case "request": result(input)
                case "result":
                    result(nil)
                    self?.finish(call.arguments as? String)
                default: result(FlutterMethodNotImplemented)
                }
            }
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(8))
                self?.finish(nil)
            }
        }
    }

    private func finish(_ value: String?) {
        reply?.resume(returning: value)
        reply = nil
    }
}
