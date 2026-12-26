import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let notifications = DenotiNotifications()
  private let protection = DenotiProtection()
  private let voice = DenotiVoice()

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    #if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiAppTime") {
      AppTimeAccess.register(registrar)
    }
    #endif
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiReminder") {
      notifications.register(registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiProtection") {
      protection.register(registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiBackup") {
      DenotiBackupChannel.register(registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiVoice") {
      voice.register(registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiTabs") {
      registrar.register(DenotiTabsFactory(registrar.messenger()), withId: "app.denoti.journal/tabs")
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
  private let symbols = ["book", "checkmark.circle", "square.and.pencil", "chart.bar", "timer", "gearshape"]

  init(frame: CGRect, id: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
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
          let values = data["labels"] as? [String], values.count == symbols.count,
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
    bar.unselectedItemTintColor = color("muted")
    bar.semanticContentAttribute = data["rtl"] as? Bool == true ? .forceRightToLeft : .forceLeftToRight
    if labels != values {
      labels = values
      let style = UIImage.SymbolConfiguration(pointSize: 25, weight: .medium)
      bar.items = values.enumerated().map { i, label in
        let image = UIImage(systemName: symbols[i], withConfiguration: style)
        let item = UITabBarItem(title: nil, image: image, tag: i)
        item.accessibilityLabel = label
        item.selectedImage = UIImage(systemName: symbols[i] + ".fill", withConfiguration: style) ?? image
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
