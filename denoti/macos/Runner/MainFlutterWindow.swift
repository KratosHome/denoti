import Cocoa
import FlutterMacOS
import UserNotifications

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    contentMinSize = NSSize(width: 360, height: 510)
    appearance = NSAppearance(named: .darkAqua)
    backgroundColor = NSColor(srgbRed: 12 / 255, green: 16 / 255, blue: 32 / 255, alpha: 1)
    center()

    RegisterGeneratedPlugins(registry: flutterViewController)
    registerReminderChannel(flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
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
