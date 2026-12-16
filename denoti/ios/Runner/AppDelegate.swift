import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiReminder") {
      registerReminderChannel(registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DenotiTabs") {
      registrar.register(DenotiTabsFactory(registrar.messenger()), withId: "app.denoti.journal/tabs")
    }
  }
}

private func registerReminderChannel(_ messenger: FlutterBinaryMessenger) {
  let channel = FlutterMethodChannel(name: "app.denoti.journal/reminder", binaryMessenger: messenger)
  channel.setMethodCallHandler { call, result in
    guard call.method == "sync", let args = call.arguments as? [String: Any] else {
      result(FlutterMethodNotImplemented)
      return
    }

    let ask = args["requestPermission"] as? Bool == true
    let date = args["date"] as? [Int]
    Task { @MainActor in
      let center = UNUserNotificationCenter.current()
      let id = "app.denoti.journal.reminder"
      func clear() {
        center.removePendingNotificationRequests(withIdentifiers: [id])
        center.removeDeliveredNotifications(withIdentifiers: [id])
      }

      if date == nil && !ask {
        clear()
        result(true)
        return
      }

      do {
        let allowed: Bool
        if ask {
          allowed = try await center.requestAuthorization(options: [.alert, .sound])
        } else {
          let settings = await center.notificationSettings()
          allowed = [.authorized, .provisional].contains(settings.authorizationStatus)
        }
        guard allowed, let date, date.count == 5, let body = args["body"] as? String else {
          clear()
          result(allowed && date == nil)
          return
        }

        let components = DateComponents(
          calendar: Calendar(identifier: .gregorian),
          year: date[0], month: date[1], day: date[2], hour: date[3], minute: date[4]
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let content = UNMutableNotificationContent()
        content.title = "Denoti"
        content.body = body
        content.sound = .default
        try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        result(true)
      } catch {
        clear()
        result(false)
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
  private let symbols = ["book", "checklist", "chart.bar", "gearshape"]

  init(frame: CGRect, id: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "app.denoti.journal/tabs/\(id)", binaryMessenger: messenger)
    bar = UITabBar(frame: frame)
    super.init()
    bar.overrideUserInterfaceStyle = .dark
    bar.tintColor = UIColor(red: 0.79, green: 0.72, blue: 1, alpha: 1)
    bar.delegate = self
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
    bar.semanticContentAttribute = data["rtl"] as? Bool == true ? .forceRightToLeft : .forceLeftToRight
    if labels != values {
      labels = values
      bar.items = values.enumerated().map { i, title in
        let item = UITabBarItem(title: title, image: UIImage(systemName: symbols[i]), tag: i)
        item.selectedImage = UIImage(systemName: symbols[i] + ".fill") ?? item.image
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
