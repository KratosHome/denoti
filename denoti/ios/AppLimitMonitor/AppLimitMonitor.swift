#if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
import DeviceActivity
import Foundation
import ManagedSettings
import UserNotifications

final class AppLimitMonitor: DeviceActivityMonitor {
  private static let lock = NSLock()

  override func intervalDidStart(for activity: DeviceActivityName) {
    super.intervalDidStart(for: activity)
    resetIfNeeded(activity.rawValue, at: Date())
  }

  override func intervalDidEnd(for activity: DeviceActivityName) {
    super.intervalDidEnd(for: activity)
    // The last scheduled second is 23:59:59. An old schedule can also
    // end during an edit, so only lift a shield outside its actual period.
    resetIfNeeded(activity.rawValue, at: Date().addingTimeInterval(1))
  }

  private func rule(_ activity: String) -> LimitAlert? {
    guard let url = LimitAlert.file(for: activity), let data = try? Data(contentsOf: url) else { return nil }
    return try? PropertyListDecoder().decode(LimitAlert.self, from: data)
  }

  private func resetIfNeeded(_ activity: String, at date: Date) {
    Self.lock.lock()
    defer { Self.lock.unlock() }
    let current = rule(activity)
    if current?.restrictAccess == true || current == nil {
      LimitShield(activity)?.reconcile(current, at: date)
    }
  }

  override func eventWillReachThresholdWarning(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
    super.eventWillReachThresholdWarning(event, activity: activity)
    deliver(event.rawValue, activity: activity.rawValue, warning: true)
  }

  override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
    super.eventDidReachThreshold(event, activity: activity)
    deliver(event.rawValue, activity: activity.rawValue, warning: false)
  }

  private func deliver(_ event: String, activity: String, warning: Bool) {
    // Resolve the token from the event itself, outside the lock. Neither the
    // Flutter channel nor the shared configuration needs the application token.
    var application: ApplicationToken?
    if !warning, let current = rule(activity), current.event == event, current.restrictAccess == true {
      let events = DeviceActivityCenter().events(for: .init(activity))
      if let apps = events[.init(event)]?.applications, apps.count == 1 { application = apps.first }
    }
    Self.lock.lock()
    defer { Self.lock.unlock() }
    guard let alert = rule(activity), alert.event == event else { return }
    let now = Date()
    if let application, let key = alert.restrictionKey(at: now), let shield = LimitShield(activity) {
      shield.apply(application, key: key)
      // The runner can remove or replace this schedule while we apply the shield.
      guard rule(activity)?.event == event else {
        shield.reconcile(rule(activity))
        return
      }
    }
    let defaults = UserDefaults.standard
    guard let title = alert.title,
          let message = alert.delivery(event: event, warning: warning,
            previous: defaults.string(forKey: activity), now: now) else { return }

    let center = UNUserNotificationCenter.current()
    let content = UNMutableNotificationContent()
    content.title = title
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
