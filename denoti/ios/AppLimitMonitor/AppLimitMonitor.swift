#if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
import DeviceActivity
import Foundation
import UserNotifications

final class AppLimitMonitor: DeviceActivityMonitor {
  private static let lock = NSLock()

  override func eventWillReachThresholdWarning(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
    super.eventWillReachThresholdWarning(event, activity: activity)
    deliver(event.rawValue, activity: activity.rawValue, warning: true)
  }

  override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
    super.eventDidReachThreshold(event, activity: activity)
    deliver(event.rawValue, activity: activity.rawValue, warning: false)
  }

  private func deliver(_ event: String, activity: String, warning: Bool) {
    Self.lock.lock()
    defer { Self.lock.unlock() }
    let defaults = UserDefaults.standard
    guard let url = LimitAlert.file(for: activity), let data = try? Data(contentsOf: url),
          let alert = try? PropertyListDecoder().decode(LimitAlert.self, from: data),
          let message = alert.delivery(event: event, warning: warning,
            previous: defaults.string(forKey: activity), now: Date()) else { return }

    let center = UNUserNotificationCenter.current()
    let content = UNMutableNotificationContent()
    content.title = alert.title
    content.body = message.body
    content.sound = .default
    // Both thresholds can arrive together when the user has already reached the limit.
    let trigger = warning ? UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false) : nil
    if !warning { center.removePendingNotificationRequests(withIdentifiers: [activity]) }
    defaults.set(message.marker, forKey: activity)
    center.add(UNNotificationRequest(identifier: activity, content: content, trigger: trigger))
  }
}
#endif
