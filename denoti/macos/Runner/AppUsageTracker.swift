import Cocoa
import FlutterMacOS
import UserNotifications

// Close each interval exactly once, even when an activation and a timer coincide.
struct AppUsageClock {
  struct App {
    let id: String
    let name: String
  }

  private var active: App?
  private var last: Date?
  private var uptime: TimeInterval = 0
  private static let idleLimit: TimeInterval = 300

  mutating func advance(to app: App?, now: Date, uptime current: TimeInterval, idle: TimeInterval)
    -> (app: App, start: Date, end: Date)? {
    defer {
      last = now
      uptime = current
      active = idle < Self.idleLimit ? app : nil
    }
    guard let previous = active, let start = last else { return nil }
    // Sleep and manual clock changes must not inflate usage.
    let seconds = min(now.timeIntervalSince(start), current - uptime)
    let end = start.addingTimeInterval(seconds - max(0, idle - Self.idleLimit))
    return end > start ? (previous, start, end) : nil
  }
}

@MainActor
final class AppUsageTracker: NSObject {
  private let preference = "appUsageEnabled"
  private var store: AppUsageStore?
  private var clock = AppUsageClock()
  private var timer: Timer?
  private var taskTimers: [AppUsageTimer] = []
  private var pausedUntil = Set<Notification.Name>()
  private var writeFailed = false
  private let iconQueue = DispatchQueue(label: "app.denoti.journal.app-icons", qos: .userInitiated)

  func register(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "app.denoti.journal/app-time", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      if call.method == "macAppIcon" {
        guard let id = call.arguments as? String, !id.isEmpty else { return result(nil) }
        self.iconQueue.async {
          let data = autoreleasepool { Self.iconPNG(for: id) }
          DispatchQueue.main.async { result(data.map { FlutterStandardTypedData(bytes: $0) }) }
        }
        return
      }
      if call.method == "macUsageTimers" {
        guard let entries = call.arguments as? [[String: Int64]] else {
          return result(FlutterError(code: "timers", message: nil, details: nil))
        }
        let next = entries.compactMap(AppUsageTimer.init)
        guard next.count == entries.count else {
          return result(FlutterError(code: "timers", message: nil, details: nil))
        }
        if next != self.taskTimers {
          // Include starts since the last sample and close pauses at this snapshot.
          self.taskTimers += next
          self.sample()
          self.taskTimers = next
        }
        return result(true)
      }
      do {
        if call.method == "macSetUsageLimit" {
          guard let args = call.arguments as? [String: Any] else {
            return result(FlutterError(code: "limit", message: nil, details: nil))
          }
          self.sample()
          try self.database().setLimit(args)
          return result(true)
        }
        if call.method == "macSetUsageLink" {
          guard let args = call.arguments as? [String: Any], let id = args["bundleID"] as? String,
            args["areaID"] == nil || args["areaID"] is NSNull || args["areaID"] is String,
            args["planID"] == nil || args["planID"] is NSNull || args["planID"] is Int64 else {
            return result(FlutterError(code: "link", message: nil, details: nil))
          }
          self.sample()
          try self.database().setLink(bundleID: id, areaID: args["areaID"] as? String,
                                      planID: args["planID"] as? Int64)
          return result(true)
        }
        guard call.method == "macUsage" else { return result(FlutterMethodNotImplemented) }
        guard let args = call.arguments as? [String: Any],
              let from = args["from"] as? NSNumber, let to = args["to"] as? NSNumber,
              from.int64Value < to.int64Value else {
          return result(FlutterError(code: "range", message: nil, details: nil))
        }
        if let enabled = args["enabled"] as? Bool {
          if enabled { try self.start() } else { self.stop() }
          UserDefaults.standard.set(enabled, forKey: self.preference)
        }
        if self.timer != nil { self.sample() }
        let store = try self.database()
        let rows = try store.totals(
          from: Date(timeIntervalSince1970: from.doubleValue / 1000),
          to: Date(timeIntervalSince1970: to.doubleValue / 1000))
        let limits = try store.limits()
        result(["enabled": self.timer != nil, "apps": rows, "limits": limits, "failed": self.writeFailed])
        self.writeFailed = false
      } catch {
        result(FlutterError(code: "storage", message: nil, details: self.timer != nil))
      }
    }
    if UserDefaults.standard.bool(forKey: preference) {
      do { try start() } catch { writeFailed = true }
    }
  }

  private nonisolated static func iconPNG(for bundleID: String) -> Data? {
    let workspace = NSWorkspace.shared
    let icon = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first?.icon
      ?? workspace.urlForApplication(withBundleIdentifier: bundleID).map { workspace.icon(forFile: $0.path) }
    guard let icon, let bitmap = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: 64, pixelsHigh: 64, bitsPerSample: 8,
      samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
      bytesPerRow: 0, bitsPerPixel: 0
    ), let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return nil }
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = context
    context.imageInterpolation = .high
    icon.draw(in: NSRect(x: 0, y: 0, width: 64, height: 64), from: .zero, operation: .copy, fraction: 1)
    return bitmap.representation(using: .png, properties: [:])
  }

  private func database() throws -> AppUsageStore {
    if let store { return store }
    let files = FileManager.default
    let support = try files.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                appropriateFor: nil, create: true)
    let directory = support.appendingPathComponent("AppUsage", isDirectory: true)
    try files.createDirectory(at: directory, withIntermediateDirectories: true)
    let db = try AppUsageStore(url: directory.appendingPathComponent("usage.sqlite"))
    store = db
    return db
  }

  private func start() throws {
    guard timer == nil else { return }
    _ = try database()
    let center = NSWorkspace.shared.notificationCenter
    for event in [NSWorkspace.didActivateApplicationNotification,
                  NSWorkspace.willSleepNotification, NSWorkspace.didWakeNotification,
                  NSWorkspace.screensDidSleepNotification, NSWorkspace.screensDidWakeNotification,
                  NSWorkspace.sessionDidResignActiveNotification, NSWorkspace.sessionDidBecomeActiveNotification] {
      center.addObserver(self, selector: #selector(changed(_:)), name: event, object: nil)
    }
    NotificationCenter.default.addObserver(self, selector: #selector(stop),
      name: NSApplication.willTerminateNotification, object: nil)
    let heartbeat = Timer(timeInterval: 15, target: self, selector: #selector(tick),
                          userInfo: nil, repeats: true)
    heartbeat.tolerance = 2
    RunLoop.main.add(heartbeat, forMode: .common)
    timer = heartbeat
    sample()
  }

  @objc private func stop() {
    guard let timer else { return }
    timer.invalidate()
    self.timer = nil
    NSWorkspace.shared.notificationCenter.removeObserver(self)
    NotificationCenter.default.removeObserver(self)
    record(next: nil)
    pausedUntil.removeAll()
    clock = AppUsageClock()
  }

  @objc private func changed(_ notification: Notification) {
    switch notification.name {
    case NSWorkspace.willSleepNotification: pausedUntil.insert(NSWorkspace.didWakeNotification)
    case NSWorkspace.screensDidSleepNotification: pausedUntil.insert(NSWorkspace.screensDidWakeNotification)
    case NSWorkspace.sessionDidResignActiveNotification:
      pausedUntil.insert(NSWorkspace.sessionDidBecomeActiveNotification)
    default: pausedUntil.remove(notification.name)
    }
    sample(notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)
  }

  @objc private func tick() { sample() }

  private func sample(_ activated: NSRunningApplication? = nil) {
    guard timer != nil else { return }
    guard pausedUntil.isEmpty, let app = activated ?? NSWorkspace.shared.frontmostApplication,
          app.activationPolicy == .regular, let id = app.bundleIdentifier,
          id != "com.apple.loginwindow", let name = app.localizedName
    else { return record(next: nil) }
    record(next: .init(id: id, name: name))
  }

  private func record(next: AppUsageClock.App?) {
    // Only the elapsed idle time is queried, never individual input events.
    let idle = CGEventSource.secondsSinceLastEventType(.combinedSessionState,
                                                       eventType: CGEventType(rawValue: UInt32.max)!)
    guard let span = clock.advance(to: next, now: Date(),
      uptime: ProcessInfo.processInfo.systemUptime, idle: idle) else { return }
    do {
      guard let alert = try store?.add(bundleID: span.app.id, name: span.app.name, from: span.start,
                                      to: span.end, timers: taskTimers), timer != nil else { return }
      let content = UNMutableNotificationContent()
      content.title = "\(alert.title) · \(span.app.name)"
      content.body = alert.body
      content.sound = .default
      let request = UNNotificationRequest(identifier: "denoti.app-limit.\(UUID().uuidString)",
                                          content: content, trigger: nil)
      UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    } catch {
      writeFailed = true
    }
  }
}
