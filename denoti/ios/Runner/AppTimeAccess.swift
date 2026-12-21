#if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
import DeviceActivity
import FamilyControls
import Flutter
import ManagedSettings
import SwiftUI
import UIKit

@MainActor enum AppTimeAccess {
  private static var requesting = false

  static func register(_ registrar: FlutterPluginRegistrar) {
    guard #available(iOS 16.0, *), !ProcessInfo.processInfo.isiOSAppOnMac,
          Bundle.main.url(forResource: "AppUsageReport", withExtension: "appex", subdirectory: "Extensions") != nil
    else { return }
    registrar.register(AppUsageReportFactory(), withId: "app.denoti.journal/app-usage-report")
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
  private static weak var picker: UIViewController?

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
    guard picker == nil else {
      result(FlutterError(code: "busy", message: nil, details: nil))
      return
    }
    switch call.method {
    case "clearUsageGroup":
      save([], for: group, result: result)
    case "selectUsageApps":
      guard let presenter, presenter.viewIfLoaded?.window != nil, presenter.presentedViewController == nil else {
        result(FlutterError(code: "busy", message: nil, details: nil))
        return
      }
      present(on: presenter, group: group, apps: current[group] ?? [], result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func present(
    on presenter: UIViewController, group: String, apps: Set<ApplicationToken>, result: @escaping FlutterResult
  ) {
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
    let done = button(.done) { save(selection.applicationTokens, for: group, result: result) }
    done.isEnabled = !apps.isEmpty
    let content = FamilyActivityPicker(selection: Binding(
      get: { selection },
      set: {
        selection = $0
        done.isEnabled = $0.categoryTokens.isEmpty && $0.webDomainTokens.isEmpty &&
          (!apps.isEmpty || !$0.applicationTokens.isEmpty)
      }
    ))
    let host = UIHostingController(rootView: content)
    host.navigationItem.rightBarButtonItem = done
    host.navigationItem.leftBarButtonItem = button(.cancel) { result(false) }
    navigation.setViewControllers([host], animated: false)
    picker = navigation
    presenter.present(navigation, animated: true)
  }
}

@available(iOS 16.0, *)
private final class AppUsageReportFactory: NSObject, FlutterPlatformViewFactory {
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier id: Int64, arguments args: Any?) -> FlutterPlatformView {
    AppUsageReportView(frame: frame, arguments: args)
  }
}

@available(iOS 16.0, *)
private final class AppUsageReportView: UIView, FlutterPlatformView {
  private var host: UIViewController?

  init(frame: CGRect, arguments: Any?) {
    super.init(frame: frame)
    guard AppTimeAccess.status() == "approved",
          let params = arguments as? [String: Any],
          let from = params["from"] as? NSNumber, let to = params["to"] as? NSNumber,
          from.doubleValue < to.doubleValue else { return }
    let interval = DateInterval(
      start: Date(timeIntervalSince1970: from.doubleValue / 1000),
      end: Date(timeIntervalSince1970: to.doubleValue / 1000)
    )
    var filter = DeviceActivityFilter(segment: .daily(during: interval))
    if let value = params["group"] {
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
    let report = DeviceActivityReport(.init("denoti.app-usage"), filter: filter)
      .environment(\.locale, Locale(identifier: params["locale"] as? String ?? Locale.current.identifier))
    let controller = UIHostingController(rootView: report)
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
