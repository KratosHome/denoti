#if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
import FamilyControls
import Flutter

@MainActor enum AppTimeAccess {
  private static var requesting = false

  static func register(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "app.denoti.journal/app-time", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard #available(iOS 16.0, *), !ProcessInfo.processInfo.isiOSAppOnMac else {
        return result("unavailable")
      }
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

  private static func status() -> String {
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
#endif
