import Flutter
import UIKit
import os.signpost

@MainActor
enum StartupTrace {
  private static let delegateStart = Int64(Date().timeIntervalSince1970 * 1_000_000)
  private static let log: OSLog? = {
    guard let flag = Bundle.main.object(forInfoDictionaryKey: "DenotiStartupTrace") as? String,
          flag == "true" || flag == "1" else { return nil }
    _ = delegateStart
    return OSLog(subsystem: "app.denoti.journal", category: "Startup")
  }()

  static func mark(_ type: OSSignpostType, _ name: StaticString) {
    guard let log else { return }
    os_signpost(type, log: log, name: name)
  }

  static func observeFlutterUI(_ controller: FlutterViewController) -> NSKeyValueObservation? {
    guard let log else { return nil }
    return controller.observe(\.isDisplayingFlutterUI, options: [.initial, .new]) { _, change in
      if change.newValue == true {
        os_signpost(.event, log: log, name: "displayingFlutterUI")
      }
    }
  }

  static func measure<T>(_ name: StaticString, _ work: () -> T) -> T {
    guard log != nil else { return work() }
    mark(.begin, name)
    defer { mark(.end, name) }
    return work()
  }

  // The channel can queue during launch. Log the original offsets, not the receipt time.
  static func register(_ bridge: FlutterImplicitEngineBridge) {
    guard let log else { return }
    let events: [String: StaticString] = [
      "dartMain": "dartMain", "bindingReady": "bindingReady",
      "pathStart": "pathStart", "pathEnd": "pathEnd",
      "dbStart": "dbStart", "dbEnd": "dbEnd",
      "statusStart": "statusStart", "statusEnd": "statusEnd",
      "firstFrame": "firstFrame", "welcomeFrame": "welcomeFrame", "coverFrame": "coverFrame",
      "startTap": "startTap", "dayFrame": "dayFrame", "lockFrame": "lockFrame",
      "dayNextBegin": "dayNextBegin", "dayNextEnd": "dayNextEnd",
      "startupError": "startupError",
    ]
    let channel = FlutterMethodChannel(
      name: "app.denoti.journal/startup", binaryMessenger: bridge.applicationRegistrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard let value = call.arguments as? Int64, value >= 0, let name = events[call.method] else {
        return result(FlutterMethodNotImplemented)
      }
      if call.method == "dartMain" {
        os_signpost(.event, log: log, name: name, "delegate_to_dart_us=%{public}lld", value - delegateStart)
      } else {
        os_signpost(.event, log: log, name: name, "from_dart_us=%{public}lld", value)
      }
      result(nil)
    }
  }
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let notifications: DenotiNotifications
  private let protection: DenotiProtection
  private let voice: DenotiVoice

  override init() {
    StartupTrace.mark(.begin, "appDelegateInit")
    notifications = DenotiNotifications()
    protection = DenotiProtection()
    voice = DenotiVoice()
    super.init()
    StartupTrace.mark(.end, "appDelegateInit")
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    StartupTrace.measure("didFinishLaunching") {
      super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    StartupTrace.mark(.begin, "engineRegistration")
    defer { StartupTrace.mark(.end, "engineRegistration") }
    StartupTrace.register(engineBridge)
    StartupTrace.measure("generatedPlugins") {
      GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiHealth") {
      HealthAccess.register(registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiNetwork") {
      DenotiNetwork.register(registrar.messenger())
    }
    #if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiAppTime") {
      StartupTrace.measure("registerAppTime") { AppTimeAccess.register(registrar) }
    }
    #endif
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiReminder") {
      StartupTrace.measure("registerNotifications") { notifications.register(registrar.messenger()) }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiProtection") {
      StartupTrace.measure("registerProtection") { protection.register(registrar.messenger()) }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiVoice") {
      StartupTrace.measure("registerVoice") { voice.register(registrar.messenger()) }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiTabs") {
      StartupTrace.measure("registerTabs") {
        registrar.register(DenotiTabsFactory(registrar.messenger()), withId: "app.denoti.journal/tabs")
      }
    }
  }
}

private final class DenotiTabsFactory: NSObject, FlutterPlatformViewFactory {
  let messenger: FlutterBinaryMessenger

  init(_ messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier id: Int64, arguments args: Any?) -> FlutterPlatformView {
    DenotiTabs(frame: frame, id: id, args: args, messenger: messenger)
  }
}

private final class DenotiTabs: NSObject, FlutterPlatformView, UITabBarDelegate {
  private let channel: FlutterMethodChannel
  private let bar: UITabBar
  private var labels = [String]()
  private let icons = ["SolarDay", "SolarPlans", "SolarNotes", "SolarStats", "SolarApps", "SolarSettings"]

  init(frame: CGRect, id: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    StartupTrace.mark(.begin, "createDayTabs")
    defer { StartupTrace.mark(.end, "createDayTabs") }
    channel = FlutterMethodChannel(name: "app.denoti.journal/tabs/\(id)", binaryMessenger: messenger)
    bar = UITabBar(frame: frame)
    super.init()
    bar.delegate = self
    bar.itemPositioning = .fill
    if #available(iOS 26.0, *) {
      // Liquid Glass draws its own capsule. Keep the enclosing view clear.
      let appearance = UITabBarAppearance()
      appearance.configureWithTransparentBackground()
      appearance.shadowColor = .clear
      bar.standardAppearance = appearance
      bar.scrollEdgeAppearance = appearance
      bar.backgroundColor = .clear
      bar.isOpaque = false
    }
    update(args)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "update" else { result(FlutterMethodNotImplemented); return }
      self?.update(call.arguments)
      result(nil)
    }
  }

  deinit { channel.setMethodCallHandler(nil) }

  private func update(_ args: Any?) {
    guard let data = args as? [String: Any],
          let values = data["labels"] as? [String], values.count == icons.count,
          let index = data["index"] as? Int, values.indices.contains(index) else { return }
    func color(_ key: String) -> UIColor? {
      guard let rgb = (data[key] as? NSNumber)?.uint32Value else { return nil }
      return UIColor(
        red: CGFloat((rgb >> 16) & 255) / 255,
        green: CGFloat((rgb >> 8) & 255) / 255,
        blue: CGFloat(rgb & 255) / 255,
        alpha: 1
      )
    }
    bar.overrideUserInterfaceStyle = data["light"] as? Bool == true ? .light : .dark
    bar.tintColor = color("tint")
    bar.semanticContentAttribute = data["rtl"] as? Bool == true ? .forceRightToLeft : .forceLeftToRight
    let muted = color("muted") ?? .secondaryLabel
    if labels != values || bar.unselectedItemTintColor != muted {
      labels = values
      bar.unselectedItemTintColor = muted
      bar.items = values.enumerated().map { i, label in
        // Liquid Glass can override the tint of inactive template images.
        let icon = UIImage(named: icons[i])?.withTintColor(muted, renderingMode: .alwaysOriginal)
        let item = UITabBarItem(
          title: nil,
          image: icon,
          selectedImage: UIImage(named: icons[i] + "Selected")
        )
        item.tag = i
        item.accessibilityLabel = label
        return item
      }
    }
    bar.selectedItem = bar.items?[index]
  }

  func view() -> UIView { bar }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    channel.invokeMethod("select", arguments: item.tag)
  }
}
