import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  private let markdown = DenotiMarkdownFiles()
  private let webAuth = DenotiWebAuth()
  private var flutterUIObservation: NSKeyValueObservation?
  private var cover: UILabel?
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
    // Flutter removes the splash on its first frame, even mid-animation.
    if let splash = controller.splashScreenView {
      splash.isUserInteractionEnabled = false
      splash.layer.speed = 2
      if !UIAccessibility.isReduceMotionEnabled,
         let book = splash.subviews.first(where: { $0 is UIImageView }) {
        let lift = CAKeyframeAnimation(keyPath: "transform.scale")
        lift.values = [1, 1.035, 1]
        lift.calculationMode = .cubic
        lift.duration = 0.38
        book.layer.add(lift, forKey: "journalEntrance")
      }
    }
    flutterUIObservation = StartupTrace.observeFlutterUI(controller)
    StartupTrace.measure("registerWebAuth") {
      webAuth.register(controller.binaryMessenger, host: window)
    }
    StartupTrace.measure("registerMarkdown") {
      markdown.register(controller.binaryMessenger, host: controller)
    }
    if #available(iOS 17.0, *) {
      StartupTrace.measure("registerTimerActivity") {
        TimerActivityController.shared.register(controller.binaryMessenger)
      }
    }
    let privacy = FlutterMethodChannel(
      name: "app.denoti.journal/privacy", binaryMessenger: controller.binaryMessenger)
    privacy.setMethodCallHandler { [weak self] call, result in
      guard call.method == "ready" else { return result(FlutterMethodNotImplemented) }
      self?.ready = true
      self?.revealIfReady()
      result(nil)
    }
  }

  override func sceneDidDisconnect(_ scene: UIScene) {
    flutterUIObservation = nil
    webAuth.disconnect()
    if #available(iOS 17.0, *) { TimerActivityController.shared.disconnect() }
    markdown.disconnect()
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

  // UIKit may take the switcher snapshot before Flutter paints its next frame.
  private func conceal() {
    ready = false
    guard let window else { return }
    let label = cover ?? UILabel()
    label.frame = window.bounds
    label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    label.backgroundColor = UIColor(red: 12 / 255, green: 16 / 255, blue: 32 / 255, alpha: 1)
    label.text = "Denoti"
    label.textAlignment = .center
    label.font = .systemFont(ofSize: 28, weight: .bold)
    label.textColor = .white
    label.isUserInteractionEnabled = true
    label.accessibilityViewIsModal = true
    window.addSubview(label)
    cover = label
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
