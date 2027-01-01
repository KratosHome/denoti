import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  private let backup = DenotiBackupChannel()
  private let markdown = DenotiMarkdownFiles()
  private let supportScreenshot = DenotiSupportScreenshot()
  private let webAuth = DenotiWebAuth()
  private var flutterUIObservation: NSKeyValueObservation?
  private var cover: UIImageView?
  private var allowsSwitcherPreview = false
  private var ready = false
  private var firstActivation = true
  private var firstReveal = true

  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    StartupTrace.mark(.begin, "sceneConnection")
    defer { StartupTrace.mark(.end, "sceneConnection") }
    StartupTrace.measure("flutterSceneConnection") {
      super.scene(scene, willConnectTo: session, options: connectionOptions)
    }
    if let response = connectionOptions.notificationResponse {
      DenotiNotifications.captureTap(response)
    }
    guard let window, let controller = window.rootViewController as? FlutterViewController else { return }
    // Hand the still first frame to Flutter, which draws the entire stroke.
    if let splash = controller.splashScreenView {
      splash.isUserInteractionEnabled = false
      splash.layer.speed = 2
    }
    flutterUIObservation = StartupTrace.observeFlutterUI(controller)
    StartupTrace.measure("registerWebAuth") {
      webAuth.register(controller.binaryMessenger, host: window)
    }
    StartupTrace.measure("registerBackup") {
      backup.register(controller.binaryMessenger, host: controller)
    }
    StartupTrace.measure("registerMarkdown") {
      markdown.register(controller.binaryMessenger, host: controller)
    }
    supportScreenshot.register(controller.binaryMessenger, host: controller)
    if #available(iOS 17.0, *) {
      StartupTrace.measure("registerTimerActivity") {
        TimerActivityController.shared.register(controller.binaryMessenger)
      }
    }
    let privacy = FlutterMethodChannel(
      name: "app.denoti.journal/privacy", binaryMessenger: controller.binaryMessenger)
    privacy.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "setSwitcherPreview":
        self?.setSwitcherPreview(call.arguments)
      case "ready":
        self?.ready = true
        self?.revealIfReady()
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
  }

  override func sceneDidDisconnect(_ scene: UIScene) {
    allowsSwitcherPreview = false
    flutterUIObservation = nil
    backup.disconnect()
    webAuth.disconnect()
    if #available(iOS 17.0, *) { TimerActivityController.shared.disconnect() }
    markdown.disconnect()
    supportScreenshot.disconnect()
    super.sceneDidDisconnect(scene)
  }

  override func sceneWillResignActive(_ scene: UIScene) {
    conceal()
    super.sceneWillResignActive(scene)
  }

  override func sceneWillEnterForeground(_ scene: UIScene) {
    StartupTrace.mark(.event, "sceneWillEnterForeground")
    super.sceneWillEnterForeground(scene)
  }

  override func sceneDidEnterBackground(_ scene: UIScene) {
    conceal()
    super.sceneDidEnterBackground(scene)
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    if firstActivation {
      firstActivation = false
      StartupTrace.mark(.event, "firstSceneActive")
    } else {
      StartupTrace.mark(.event, "sceneReactivated")
    }
    revealIfReady()
  }

  static func makePrivacyCover() -> UIImageView {
    let book = UIImageView(image: UIImage(named: "LaunchImage"))
    book.contentMode = .center
    book.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    book.backgroundColor = UIColor(red: 15 / 255, green: 18 / 255, blue: 25 / 255, alpha: 1)
    book.isUserInteractionEnabled = true
    book.accessibilityViewIsModal = true
    book.isAccessibilityElement = true
    book.accessibilityLabel = "Denoti"
    return book
  }

  // Only an explicit boolean from the current journal can opt out of the cover.
  func setSwitcherPreview(_ permission: Any?) {
    allowsSwitcherPreview = (permission as? NSNumber).map {
      CFGetTypeID($0) == CFBooleanGetTypeID() && $0.boolValue
    } ?? false
  }

  // UIKit may take the switcher snapshot before Flutter paints its next frame.
  func conceal() {
    ready = false
    guard !allowsSwitcherPreview, let window else { return }
    let book = cover ?? Self.makePrivacyCover()
    book.frame = window.bounds
    window.addSubview(book)
    cover = book
  }

  private func revealIfReady() {
    guard ready, window?.windowScene?.activationState == .foregroundActive else { return }
    if let cover {
      cover.removeFromSuperview()
      self.cover = nil
      StartupTrace.mark(.event, "privacyCoverRemoved")
    }
    if firstReveal {
      firstReveal = false
      StartupTrace.mark(.event, "firstSceneReady")
    }
  }
}
