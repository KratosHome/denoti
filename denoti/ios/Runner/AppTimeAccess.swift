#if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
import DeviceActivity
import FamilyControls
import Flutter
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
    let report = DeviceActivityReport(
      .init("denoti.app-usage"),
      filter: DeviceActivityFilter(segment: .daily(during: interval))
    )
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
