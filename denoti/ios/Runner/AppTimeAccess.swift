#if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
import Combine
import DeviceActivity
import FamilyControls
import Flutter
import ManagedSettings
import SwiftUI
import UIKit
import UserNotifications

@MainActor enum AppTimeAccess {
  private static var requesting = false
  private static var authorization: AnyCancellable?

  static func register(_ registrar: FlutterPluginRegistrar) {
    guard #available(iOS 16.0, *), !ProcessInfo.processInfo.isiOSAppOnMac,
          Bundle.main.url(forResource: "AppUsageReport", withExtension: "appex", subdirectory: "Extensions") != nil
    else { return }
    // Screen Time can be revoked while a different tab is open.
    authorization = AuthorizationCenter.shared.$authorizationStatus
      .removeDuplicates()
      .filter { $0 == .denied }
      .receive(on: DispatchQueue.main)
      .sink { _ in AppUsageLimits.revokeMonitoring() }
    registrar.register(AppUsageReportFactory(), withId: "app.denoti.journal/app-usage-report")
    registrar.register(AppUsageReportFactory(label: true), withId: "app.denoti.journal/app-limit-label")
    let channel = FlutterMethodChannel(name: "app.denoti.journal/app-time", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "screenTimeStatus":
        result(status())
      case "requestScreenTime":
        Task { @MainActor in result(await request()) }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    let links = FlutterMethodChannel(name: "app.denoti.journal/app-time-links", binaryMessenger: registrar.messenger())
    links.setMethodCallHandler { call, result in
      AppUsageLinks.handle(call, presenter: registrar.viewController, result: result)
    }
    let limits = FlutterMethodChannel(name: "app.denoti.journal/app-time-limits", binaryMessenger: registrar.messenger())
    limits.setMethodCallHandler { call, result in
      AppUsageLimits.handle(call, presenter: registrar.viewController, result: result)
    }
  }

  fileprivate static func status() -> String {
    let value = AuthorizationCenter.shared.authorizationStatus
    if value == .approved { return "approved" }
    #if compiler(>=6.3)
    if #available(iOS 26.4, *), value == .approvedWithDataAccess { return "approved" }
    #endif
    if value == .denied { return "denied" }
    if value == .notDetermined { return "notDetermined" }
    return "unavailable"
  }

  @available(iOS 16.0, *)
  private static func request() async -> String {
    guard !requesting, status() != "approved" else { return status() }
    requesting = true
    defer { requesting = false }
    do {
      try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
      return status()
    } catch FamilyControlsError.authorizationCanceled {
      return status()
    } catch FamilyControlsError.restricted {
      return "denied"
    } catch {
      return status() == "denied" ? "denied" : "failed"
    }
  }
}

@available(iOS 16.0, *)
@MainActor private enum AppUsageLinks {
  private static let key = "appTime.applicationGroups"

  static func groups() throws -> [String: Set<ApplicationToken>] {
    guard let data = UserDefaults.standard.data(forKey: key) else { return [:] }
    return try PropertyListDecoder().decode([String: Set<ApplicationToken>].self, from: data)
  }

  private static func save(_ apps: Set<ApplicationToken>, for group: String, result: FlutterResult) {
    guard AppTimeAccess.status() == "approved" else {
      result(FlutterError(code: "denied", message: nil, details: nil))
      return
    }
    do {
      // Moving an application to another group must not count it twice.
      var updated = try groups().mapValues { $0.subtracting(apps) }
      updated[group] = apps
      let data = try PropertyListEncoder().encode(updated.filter { !$0.value.isEmpty })
      UserDefaults.standard.set(data, forKey: key)
      result(true)
    } catch {
      result(FlutterError(code: "storage", message: nil, details: nil))
    }
  }

  static func handle(_ call: FlutterMethodCall, presenter: UIViewController?, result: @escaping FlutterResult) {
    guard AppTimeAccess.status() == "approved" else {
      result(FlutterError(code: "denied", message: nil, details: nil))
      return
    }
    guard let current = try? groups() else {
      result(FlutterError(code: "storage", message: nil, details: nil))
      return
    }
    if call.method == "usageGroups" {
      result(current.mapValues(\.count))
      return
    }
    guard let group = call.arguments as? String, !group.isEmpty else {
      result(FlutterError(code: "invalidGroup", message: nil, details: nil))
      return
    }
    guard !AppUsagePicker.busy else {
      result(FlutterError(code: "busy", message: nil, details: nil))
      return
    }
    switch call.method {
    case "clearUsageGroup":
      save([], for: group, result: result)
    case "selectUsageApps":
      AppUsagePicker.present(on: presenter, apps: current[group] ?? [], result: result) { apps in
        save(apps, for: group, result: result)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

@available(iOS 16.0, *)
@MainActor private enum AppUsagePicker {
  private static weak var picker: UIViewController?
  static var busy: Bool { picker != nil }

  static func present(
    on presenter: UIViewController?, apps: Set<ApplicationToken> = [], single: Bool = false,
    result: @escaping FlutterResult, save: @escaping (Set<ApplicationToken>) -> Void
  ) {
    guard picker == nil, let presenter, presenter.viewIfLoaded?.window != nil,
          presenter.presentedViewController == nil else {
      result(FlutterError(code: "busy", message: nil, details: nil))
      return
    }
    let navigation = UINavigationController()
    navigation.isModalInPresentation = true
    func button(_ item: UIBarButtonItem.SystemItem, action: @escaping () -> Void) -> UIBarButtonItem {
      UIBarButtonItem(systemItem: item, primaryAction: UIAction { [weak navigation] _ in
        guard let navigation, !navigation.isBeingDismissed else { return }
        navigation.dismiss(animated: true) {
          picker = nil
          action()
        }
      })
    }
    var selection = FamilyActivitySelection(includeEntireCategory: false)
    selection.applicationTokens = apps
    let done = button(.done) { save(selection.applicationTokens) }
    done.isEnabled = !apps.isEmpty
    let content = FamilyActivityPicker(selection: Binding(
      get: { selection },
      set: {
        selection = $0
        done.isEnabled = $0.categoryTokens.isEmpty && $0.webDomainTokens.isEmpty &&
          (single ? $0.applicationTokens.count == 1 : !apps.isEmpty || !$0.applicationTokens.isEmpty)
      }
    ))
    let host = UIHostingController(rootView: content)
    host.navigationItem.rightBarButtonItem = done
    host.navigationItem.leftBarButtonItem = button(.cancel) { result(single ? nil : false) }
    navigation.setViewControllers([host], animated: false)
    picker = navigation
    presenter.present(navigation, animated: true)
  }
}

@available(iOS 16.0, *)
private struct UsageLimit: Codable {
  let id: String
  let app: ApplicationToken
  let period: String
  let minutes: Int
  var enabled: Bool
  let start: Int?
  let end: Int?
  let alert: LimitAlert?

  var metadata: [String: Any] {
    var fields: [String: Any] = ["id": id, "period": period, "minutes": minutes, "enabled": enabled]
    fields["start"] = start
    fields["end"] = end
    fields["notifyBefore"] = alert?.before
    if alert?.restrictAccess == true {
      fields["restrictAccess"] = true
      if enabled, let shield = LimitShield(LimitAlert.prefix + id) {
        fields["restricted"] = shield.reconcile(alert)
      }
    }
    return fields
  }

  init?(id: String, app: ApplicationToken, fields: [String: Any]) throws {
    guard let period = fields["period"] as? String, let minutes = fields["minutes"] as? Int,
          let enabled = fields["enabled"] as? Bool, minutes > 0 else { return nil }
    self.id = id
    self.app = app
    self.period = period
    self.minutes = minutes
    self.enabled = enabled
    start = period == "custom" ? fields["start"] as? Int : nil
    end = period == "custom" ? fields["end"] as? Int : nil
    let days: Int
    switch period {
    case "day": days = 1
    case "week": days = 7
    case "month": days = 31
    case "custom":
      var calendar = Calendar(identifier: .gregorian)
      calendar.timeZone = TimeZone(secondsFromGMT: 0)!
      func date(_ value: Int?) -> Date? {
        guard let value, (19000101...99991231).contains(value) else { return nil }
        let parts = DateComponents(year: value / 10000, month: value / 100 % 100, day: value % 100)
        return parts.isValidDate(in: calendar) ? calendar.date(from: parts) : nil
      }
      guard let first = date(start), let last = date(end), first <= last,
            let difference = calendar.dateComponents([.day], from: first, to: last).day else { return nil }
      days = difference + 1
    default: return nil
    }
    guard minutes <= days * 1440 else { return nil }
    if fields["restrictAccess"] as? Bool == true,
       let ownID = Bundle.main.bundleIdentifier, Application(bundleIdentifier: ownID).token == app {
      throw LimitAlert.Failure.unavailable
    }
    alert = fields["notifyBefore"] == nil && fields["restrictAccess"] == nil ? nil :
      try LimitAlert(fields: fields, period: period, minutes: minutes, start: start, end: end, days: days)
  }

  static func monitor(id: String, old: UsageLimit?, limit: UsageLimit?) throws {
    let activity = DeviceActivityName(LimitAlert.prefix + id)
    let center = DeviceActivityCenter()
    let url = LimitAlert.file(for: activity.rawValue)
    let notifications = UNUserNotificationCenter.current()
    let wasRestricted = old?.alert?.restrictAccess == true
    guard let limit, limit.enabled, let alert = limit.alert, !alert.hasEnded(at: Date()) else {
      if let url { try? FileManager.default.removeItem(at: url) }
      if wasRestricted { LimitShield(activity.rawValue)?.clear() }
      center.stopMonitoring([activity])
      notifications.removePendingNotificationRequests(withIdentifiers: [activity.rawValue])
      return
    }
    guard let url, let plugins = Bundle.main.builtInPlugInsURL,
          FileManager.default.fileExists(atPath: plugins.appendingPathComponent("AppLimitMonitor.appex").path)
    else { throw LimitAlert.Failure.unavailable }
    let interval = alert.interval
    let lead = alert.before ?? 0
    let schedule = DeviceActivitySchedule(intervalStart: interval.start, intervalEnd: interval.end,
      repeats: interval.repeats, warningTime: lead == 0 ? nil : DateComponents(minute: lead))
    let threshold = DateComponents(minute: limit.minutes)
    let event: DeviceActivityEvent
    if #available(iOS 17.4, *) {
      event = DeviceActivityEvent(applications: [limit.app], threshold: threshold, includesPastActivity: true)
    } else {
      event = DeviceActivityEvent(applications: [limit.app], threshold: threshold)
    }
    // The extension can receive a callback before startMonitoring returns.
    let previous = try? Data(contentsOf: url)
    try PropertyListEncoder().encode(alert).write(to: url, options: .atomic)
    notifications.removePendingNotificationRequests(withIdentifiers: [activity.rawValue])
    do {
      try center.startMonitoring(activity, during: schedule, events: [.init(alert.event): event])
      if wasRestricted { LimitShield(activity.rawValue)?.reconcile(alert) }
    } catch {
      if let previous { try previous.write(to: url, options: .atomic) }
      else { try? FileManager.default.removeItem(at: url) }
      throw error
    }
  }
}

@available(iOS 16.0, *)
@MainActor private enum AppUsageLimits {
  private static let key = "appTime.limits"
  private static var updating = false
  // A canceled editor leaves no persisted token.
  private static var pending: (id: String, app: ApplicationToken)?

  private static func load() throws -> [UsageLimit] {
    guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
    return try PropertyListDecoder().decode([UsageLimit].self, from: data)
  }

  static func revokeMonitoring() {
    pending = nil
    guard var limits = try? load() else { return }
    var activities = [DeviceActivityName]()
    for index in limits.indices where limits[index].enabled && limits[index].alert != nil {
      let name = LimitAlert.prefix + limits[index].id
      limits[index].enabled = false
      if let url = LimitAlert.file(for: name) { try? FileManager.default.removeItem(at: url) }
      if limits[index].alert?.restrictAccess == true { LimitShield(name)?.clear() }
      activities.append(.init(name))
    }
    guard !activities.isEmpty else { return }
    if let data = try? PropertyListEncoder().encode(limits) { UserDefaults.standard.set(data, forKey: key) }
    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: activities.map(\.rawValue))
    Task.detached { DeviceActivityCenter().stopMonitoring(activities) }
  }

  static func token(for id: String) -> ApplicationToken? {
    if let pending, pending.id == id { return pending.app }
    return try? load().first { $0.id == id }?.app
  }

  static func handle(_ call: FlutterMethodCall, presenter: UIViewController?, result: @escaping FlutterResult) {
    guard AppTimeAccess.status() == "approved" else {
      pending = nil
      result(FlutterError(code: "denied", message: nil, details: nil))
      return
    }
    guard !updating || call.method == "usageLimits" else {
      result(FlutterError(code: "busy", message: nil, details: nil))
      return
    }
    let restrict = (call.arguments as? [String: Any])?["restrictAccess"] as? Bool == true
    let unavailable = FlutterError(code: restrict ? "restrictionUnavailable" : "monitorUnavailable",
                                   message: nil, details: nil)
    do {
      var limits = try load()
      switch call.method {
      case "usageLimits":
        result(limits.map(\.metadata))
      case "selectLimitApp":
        AppUsagePicker.present(on: presenter, single: true, result: result) { apps in
          guard AppTimeAccess.status() == "approved", apps.count == 1, let app = apps.first else {
            result(FlutterError(code: "selection", message: nil, details: nil))
            return
          }
          if let saved = limits.first(where: { $0.app == app }) {
            pending = nil
            result(saved.id)
          } else {
            if pending?.app != app { pending = (UUID().uuidString, app) }
            result(pending?.id)
          }
        }
      case "setUsageLimit":
        guard !AppUsagePicker.busy, let fields = call.arguments as? [String: Any],
              let id = fields["id"] as? String else {
          result(FlutterError(code: "invalidApp", message: nil, details: nil))
          return
        }
        let previous = limits.firstIndex { $0.id == id }
        let old = previous.map { limits[$0] }
        guard let app = old?.app ?? (pending?.id == id ? pending?.app : nil) else {
          result(FlutterError(code: "invalidApp", message: nil, details: nil))
          return
        }
        if fields["remove"] as? Bool == true {
          if let previous { limits.remove(at: previous) }
        } else if let limit = try UsageLimit(id: id, app: app, fields: fields) {
          if let previous { limits[previous] = limit } else { limits.append(limit) }
        } else {
          result(FlutterError(code: "invalidLimit", message: nil, details: nil))
          return
        }
        let data = try PropertyListEncoder().encode(limits)
        let new = limits.first { $0.id == id }
        updating = true
        Task {
          defer { updating = false }
          if old?.alert != nil || new?.alert != nil {
            do {
              try await Task.detached(priority: .userInitiated) {
                try UsageLimit.monitor(id: id, old: old, limit: new)
              }.value
            } catch {
              result(unavailable)
              return
            }
          }
          UserDefaults.standard.set(data, forKey: key)
          if AppTimeAccess.status() == "denied" {
            revokeMonitoring()
            result(unavailable)
            return
          }
          if pending?.id == id { pending = nil }
          result(true)
        }
      default: result(FlutterMethodNotImplemented)
      }
    } catch LimitAlert.Failure.unavailable {
      result(unavailable)
    } catch {
      result(FlutterError(code: "storage", message: nil, details: nil))
    }
  }
}

@available(iOS 16.0, *)
private final class AppUsageReportFactory: NSObject, FlutterPlatformViewFactory {
  private let label: Bool
  init(label: Bool = false) { self.label = label }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier id: Int64, arguments args: Any?) -> FlutterPlatformView {
    AppUsageReportView(frame: frame, arguments: args, label: label)
  }
}

@available(iOS 16.0, *)
private final class AppUsageReportView: UIView, FlutterPlatformView {
  private var host: UIViewController?

  init(frame: CGRect, arguments: Any?, label: Bool) {
    super.init(frame: frame)
    guard AppTimeAccess.status() == "approved", let params = arguments as? [String: Any] else { return }
    if label {
      guard let id = params["id"] as? String, let app = AppUsageLimits.token(for: id) else { return }
      let name = Label(app).labelStyle(.titleAndIcon).font(.body.weight(.medium))
        .lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
      install(name, params: params)
      return
    }
    guard let from = params["from"] as? NSNumber, let to = params["to"] as? NSNumber,
          from.doubleValue < to.doubleValue else { return }
    let interval = DateInterval(
      start: Date(timeIntervalSince1970: from.doubleValue / 1000),
      end: Date(timeIntervalSince1970: to.doubleValue / 1000)
    )
    if params["devices"] as? Bool == true {
      guard params["limitID"] == nil, params["group"] == nil, params["taskGroups"] == nil else { return }
      // Current user only. Keep the default, device-local filter for limits and app groups.
      let filter = DeviceActivityFilter(
        segment: .daily(during: interval), devices: .init([.iPhone, .iPad, .mac])
      )
      install(DeviceActivityReport(.init("denoti.devices"), filter: filter), params: params)
      return
    }
    var filter = DeviceActivityFilter(segment: .daily(during: interval))
    if let value = params["limitID"] {
      guard let id = value as? String, let app = AppUsageLimits.token(for: id) else { return }
      filter.applications = [app]
    } else if let value = params["group"] {
      // An empty filter would expose the unfiltered report.
      guard let group = value as? String, let groups = try? AppUsageLinks.groups() else { return }
      var apps = groups[group] ?? []
      if group.hasPrefix("area:"), let tasks = params["taskGroups"] as? [String] {
        for key in tasks where key.hasPrefix("plan:") {
          if let tokens = groups[key] { apps.formUnion(tokens) }
        }
      }
      guard !apps.isEmpty else { return }
      filter.applications = apps
    }
    let context = params["limitID"] == nil ? "denoti.app-usage" : "denoti.app-limit"
    install(DeviceActivityReport(.init(context), filter: filter), params: params)
  }

  private func install<Content: View>(_ content: Content, params: [String: Any]) {
    let locale = Locale(identifier: params["locale"] as? String ?? Locale.current.identifier)
    let controller = UIHostingController(rootView: content.environment(\.locale, locale))
    controller.overrideUserInterfaceStyle = params["dark"] as? Bool == true ? .dark : .light
    controller.view.backgroundColor = .clear
    host = controller
  }

  required init?(coder: NSCoder) { nil }
  func view() -> UIView { self }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    guard let host else { return }
    if window == nil {
      host.willMove(toParent: nil)
      host.view.removeFromSuperview()
      host.removeFromParent()
      return
    }
    var responder = next
    while let current = responder, !(current is UIViewController) { responder = current.next }
    guard let parent = responder as? UIViewController, host.parent == nil else { return }
    parent.addChild(host)
    host.view.frame = bounds
    host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    addSubview(host.view)
    host.didMove(toParent: parent)
  }
}
#endif
