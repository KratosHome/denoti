import ActivityKit
import AppIntents
import Foundation

@available(iOS 17.0, *)
struct TimerAttributes: ActivityAttributes {
    typealias ContentState = TimerState
}

@available(iOS 17.0, *)
struct TimerCommandIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Denoti Timer"
    static var isDiscoverable: Bool { false }
    static var authenticationPolicy: IntentAuthenticationPolicy { .requiresAuthentication }

    @Parameter(title: "Action") var action: String
    @Parameter(title: "Session") var token: String

    init() {}

    init(_ command: TimerCommand, state: TimerState) {
        action = command.rawValue
        token = state.token
    }

    func perform() async throws -> some IntentResult {
        try await execute()
        return .result()
    }

    private func execute() async throws {
        #if TIMER_WIDGET
        // Only the host has the capability to resolve the opaque session token.
        throw TimerActivityError.unavailable
        #else
        guard let command = TimerCommand(rawValue: action) else { throw TimerActivityError.unavailable }
        try await TimerActivityController.shared.perform(command, token: token)
        #endif
    }
}

enum TimerActivityError: Error {
    case unavailable
}
