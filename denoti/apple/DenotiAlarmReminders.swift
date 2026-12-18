import Foundation
import UserNotifications

/// Local notification fallback. These actions never reschedule the underlying
/// series. In particular a snooze is one independent, non-repeating request.
@MainActor
final class DenotiAlarmReminders {
  static let shared = DenotiAlarmReminders()

  private let center = UNUserNotificationCenter.current()
  private let prefix = "denoti.alarm."
  private let regular = "denoti.alarm.actions"
  private let stopOnly = "denoti.alarm.stop-only"
  private let stop = "denoti.alarm.stop"
  private let snooze = "denoti.alarm.snooze"
  private let delay: TimeInterval = 600
  private let freshness: TimeInterval = 120
  private var active: Set<Int>?
  private var ringing: [Int: UNNotification] = [:]
  private var settled: [String: Date] = [:]
  private var failure: String?

  private init() {}

  private func id(_ request: UNNotificationRequest) -> Int? {
    guard request.identifier.hasPrefix(prefix),
          let part = request.identifier.dropFirst(prefix.count).split(separator: ".").first,
          let value = Int(part), value > 0 else { return nil }
    return value
  }

  private func snoozeKey(_ id: Int) -> String { "\(prefix)\(id).snooze" }

  private typealias Slot = (request: UNNotificationRequest, date: Date)

  // File availability can change between syncs. Resolve each sound only once
  // per pass, even for a long series. An empty filename means system audio.
  private struct Sounds {
    private var files: [String: String] = [:]

    mutating func file(_ id: String) -> String {
      if let cached = files[id] { return cached }
      let name = id == "system" ? "" : SoundFiles.alarmURL(id)?.lastPathComponent ?? ""
      files[id] = name
      return name
    }

    mutating func apply(_ id: String, to content: UNMutableNotificationContent) {
      let name = file(id)
      content.sound = name.isEmpty ? .default :
        UNNotificationSound(named: UNNotificationSoundName(rawValue: name))
      content.userInfo["denotiSound"] = id
      content.userInfo["denotiAlarmFile"] = name
    }

    mutating func fallback(_ content: UNNotificationContent) -> Bool {
      guard let id = content.userInfo["denotiSound"] as? String, id != "system" else { return false }
      // The queued fallback remains in effect until a successful reschedule.
      return content.userInfo["denotiAlarmFile"] as? String == "" || file(id).isEmpty
    }
  }

  // Keep the last locale on background launch, before Flutter is ready.
  func startup() async {
    let registered = await center.notificationCategories()
    if !Set(registered.map(\.identifier)).isSuperset(of: [regular, stopOnly]) {
      register(registered, stopTitle: "Stop", snoozeTitle: "Snooze for 10 min")
    }
  }

  private func register(
    _ current: Set<UNNotificationCategory>, stopTitle: String, snoozeTitle: String
  ) {
    let end = UNNotificationAction(identifier: stop, title: stopTitle)
    let later = UNNotificationAction(identifier: snooze, title: snoozeTitle)
    var categories = current.filter { $0.identifier != regular && $0.identifier != stopOnly }
    for (identifier, actions) in [(regular, [later, end]), (stopOnly, [end])] {
      categories.insert(UNNotificationCategory(
        identifier: identifier, actions: actions, intentIdentifiers: [], options: .customDismissAction
      ))
    }
    center.setNotificationCategories(categories)
  }

  private func permission(ask: Bool = false) async -> String {
    let status = await center.notificationSettings().authorizationStatus
    switch status {
    case .authorized, .provisional: return "ok"
    case .notDetermined:
      guard ask else { return "unset" }
      do { return try await center.requestAuthorization(options: [.alert, .sound]) ? "ok" : "denied" }
      catch { return "error" }
    default: return "denied"
    }
  }

  private func request(_ row: [String: Any], title: String, sounds: inout Sounds) -> Slot? {
    guard let alarm = row["id"] as? Int, alarm > 0,
          let date = row["date"] as? [Int], date.count == 5,
          let body = row["body"] as? String, !body.isEmpty,
          let allow = row["snooze"] as? Bool else { return nil }
    let gregorian = Calendar(identifier: .gregorian)
    let fields = DateComponents(
      year: date[0], month: date[1], day: date[2], hour: date[3], minute: date[4], second: 0
    )
    guard fields.isValidDate(in: gregorian), let instant = gregorian.date(from: fields)
    else { return nil }
    // A calendar embedded in the trigger pins its time zone. Convert the
    // Gregorian input to local calendar fields that float with the device.
    let when = Calendar.current.dateComponents(
      [.era, .year, .month, .day, .hour, .minute, .second], from: instant
    )
    let key = "\(prefix)\(alarm)." + date.map(String.init).joined(separator: "-")
    let name = row["sound"] as? String ?? "system"
    let content = UNMutableNotificationContent()
    content.title = title
    content.body = body
    sounds.apply(name, to: content)
    content.categoryIdentifier = allow ? regular : stopOnly
    let request = UNNotificationRequest(
      identifier: key, content: content,
      trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)
    )
    return (request, instant)
  }

  func sync(_ args: [String: Any]) async -> [String: Any] {
    guard let rows = args["alarms"] as? [[String: Any]], let ids = args["activeIds"] as? [Int]
    else { return state("error") }
    let enabled = Set(ids)
    let cancelled = Set(args["cancelIds"] as? [Int] ?? [])
    let title = args["reminderLabel"] as? String ?? "Reminder"
    var wanted: [String: Slot] = [:]
    var sounds = Sounds()
    for row in rows {
      guard let slot = request(row, title: title, sounds: &sounds),
            let alarm = id(slot.request), enabled.contains(alarm),
            wanted[slot.request.identifier] == nil else { return state("error") }
      wanted[slot.request.identifier] = slot
    }

    let ask = args["requestPermission"] as? Bool == true
    let status = await permission(ask: ask)
    failure = nil
    active = status == "denied" || status == "unset" ? [] : enabled
    if status == "ok" {
      register(
        await center.notificationCategories(),
        stopTitle: args["stopLabel"] as? String ?? "Stop",
        snoozeTitle: args["snoozeLabel"] as? String ?? "Snooze for 10 min"
      )
    }
    let pending = await center.pendingNotificationRequests()
    let delivered = await center.deliveredNotifications()
    func disabled(_ alarm: Int) -> Bool {
      active?.contains(alarm) == false || cancelled.contains(alarm)
    }
    let expired = pending.compactMap { req -> String? in
      guard let alarm = id(req) else { return nil }
      if req.identifier == snoozeKey(alarm) { return disabled(alarm) ? req.identifier : nil }
      return wanted[req.identifier] == nil || active?.contains(alarm) == false ? req.identifier : nil
    }
    if !expired.isEmpty { center.removePendingNotificationRequests(withIdentifiers: expired) }
    for alert in delivered + Array(ringing.values) {
      if let alarm = id(alert.request), disabled(alarm) { dismiss(alert) }
    }

    guard status == "ok" else { return state(status) }
    let old = Dictionary(uniqueKeysWithValues: pending.map { ($0.identifier, $0) })
    // Use the same identifier for edits of an existing occurrence. Other Denoti
    // notifications, including the cycle reminder, have their own namespaces.
    for (key, (item, next)) in wanted {
      // The selected minute can pass while the permission dialog is open.
      let future = next > Date()
      guard future,
            (item.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() == next else {
        if old[key] != nil { center.removePendingNotificationRequests(withIdentifiers: [key]) }
        let missed = ask && old[key] == nil && !delivered.contains { $0.request.identifier == key }
        if future || missed { failure = "error" }
        continue
      }
      if let previous = old[key]?.content,
         let trigger = old[key]?.trigger as? UNCalendarNotificationTrigger,
         !trigger.repeats, trigger.dateComponents.calendar == nil,
         trigger.dateComponents.timeZone == nil, trigger.nextTriggerDate() == next,
         previous.title == item.content.title,
         previous.body == item.content.body,
         previous.categoryIdentifier == item.content.categoryIdentifier,
         previous.userInfo["denotiSound"] as? String == item.content.userInfo["denotiSound"] as? String,
         previous.userInfo["denotiAlarmFile"] as? String == item.content.userInfo["denotiAlarmFile"] as? String {
        continue
      }
      do { try await center.add(item) }
      catch {
        center.removePendingNotificationRequests(withIdentifiers: [key])
        failure = "error"
      }
    }
    let scheduled = await center.pendingNotificationRequests()
    if failure == nil {
      let keys = Set(scheduled.map(\.identifier))
      if wanted.contains(where: { !keys.contains($0.key) && $0.value.date > Date() }) {
        failure = "limit"
      }
    }
    return state(failure ?? "ok", scheduled: scheduled, delivered: delivered, resolved: sounds)
  }

  private func fresh(_ alert: UNNotification) -> Bool {
    guard let alarm = id(alert.request), active?.contains(alarm) != false,
          alert.date > (settled[alert.request.identifier] ?? .distantPast) else { return false }
    return (0..<freshness).contains(-alert.date.timeIntervalSinceNow)
  }

  func presented(_ alert: UNNotification) {
    guard let alarm = id(alert.request), fresh(alert) else { return }
    if let current = ringing[alarm], current.date >= alert.date { return }
    ringing[alarm] = alert
  }

  private func dismiss(_ alert: UNNotification) {
    let key = alert.request.identifier
    if let alarm = id(alert.request), ringing[alarm]?.request.identifier == key {
      ringing.removeValue(forKey: alarm)
    }
    settled[key] = Date()
    center.removeDeliveredNotifications(withIdentifiers: [key])
  }

  private func state(
    _ status: String, scheduled: [UNNotificationRequest] = [], delivered: [UNNotification] = [],
    resolved: Sounds = Sounds()
  ) -> [String: Any] {
    settled = settled.filter { -$0.value.timeIntervalSinceNow < freshness }
    ringing = ringing.filter { fresh($0.value) }
    for alert in delivered { presented(alert) }
    var later: [String: Int] = [:]
    var sounds = resolved
    var soundFallback = ringing.values.contains { sounds.fallback($0.request.content) }
    for req in scheduled {
      guard let alarm = id(req), active?.contains(alarm) != false else { continue }
      if req.identifier == snoozeKey(alarm) {
        guard let due = req.content.userInfo["until"] as? Int,
              due > Int(Date().timeIntervalSince1970 * 1000) else { continue }
        later[String(alarm)] = due
      }
      if sounds.fallback(req.content) { soundFallback = true }
    }
    let deferred = ringing.compactMap { alarm, alert in
      alert.request.identifier == snoozeKey(alarm) ? alarm : nil
    }
    return [
      "mode": "reminder", "status": status, "ringing": ringing.keys.sorted(),
      "snoozed": later, "snoozedRinging": deferred.sorted(), "soundFallback": soundFallback
    ]
  }

  func snapshot() async -> [String: Any] {
    let status = await permission()
    guard status == "ok" else {
      active = []
      ringing.removeAll()
      return state(status)
    }
    return state(
      failure ?? status, scheduled: await center.pendingNotificationRequests(),
      delivered: await center.deliveredNotifications()
    )
  }

  private func deferOnce(_ alert: UNNotification) async -> Bool {
    guard let alarm = id(alert.request), fresh(alert),
          alert.request.content.categoryIdentifier == regular,
          alert.request.identifier != snoozeKey(alarm),
          let content = alert.request.content.mutableCopy() as? UNMutableNotificationContent
    else { return false }
    let key = snoozeKey(alarm)
    let pending = await center.pendingNotificationRequests()
    // The system can redeliver an action after a cold launch. Keep the
    // original deadline instead of extending the snooze another ten minutes.
    if pending.contains(where: { $0.identifier == key }) {
      dismiss(alert)
      return true
    }
    guard pending.count < 64, await permission() == "ok", fresh(alert) else { return false }
    content.categoryIdentifier = stopOnly
    var sounds = Sounds()
    sounds.apply(content.userInfo["denotiSound"] as? String ?? "system", to: content)
    content.userInfo["until"] = Int(Date().addingTimeInterval(delay).timeIntervalSince1970 * 1000)
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
    do {
      try await center.add(UNNotificationRequest(identifier: key, content: content, trigger: trigger))
      guard await center.pendingNotificationRequests().contains(where: { $0.identifier == key })
      else { return false }
      dismiss(alert)
      return true
    } catch { return false }
  }

  func control(_ action: String, id: Int) async -> Bool {
    switch action {
    case "snooze":
      guard let alert = ringing[id] else { return false }
      return await deferOnce(alert)
    case "stop":
      if let alert = ringing[id] {
        dismiss(alert)
      } else {
        // The list can also cancel a snooze while its ten minutes are running.
        let key = snoozeKey(id)
        guard await center.pendingNotificationRequests().contains(where: { $0.identifier == key })
        else { return false }
        center.removePendingNotificationRequests(withIdentifiers: [key])
        center.removeDeliveredNotifications(withIdentifiers: [key])
        settled[key] = Date()
      }
      return true
    default: return false
    }
  }

  func handle(_ response: UNNotificationResponse) async {
    let alert = response.notification
    guard id(alert.request) != nil else { return }
    switch response.actionIdentifier {
    case snooze:
      if !(await deferOnce(alert)) && fresh(alert) { failure = "error" }
    case stop, UNNotificationDismissActionIdentifier: dismiss(alert)
    case UNNotificationDefaultActionIdentifier: presented(alert)
    default: break
    }
  }

  /// Remove only old fallback requests after upgrading to an AlarmKit system.
  func clear() async {
    active = []
    ringing.removeAll()
    let pending = await center.pendingNotificationRequests().filter { id($0) != nil }
    let delivered = await center.deliveredNotifications().filter { id($0.request) != nil }
    if !pending.isEmpty { center.removePendingNotificationRequests(withIdentifiers: pending.map(\.identifier)) }
    if !delivered.isEmpty {
      center.removeDeliveredNotifications(withIdentifiers: delivered.map(\.request.identifier))
    }
  }
}
