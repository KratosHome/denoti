#if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
import Foundation
#if os(iOS)
import ManagedSettings
#endif

// Only limit settings cross the App Group boundary, never application tokens or usage.
struct LimitAlert: Codable {
  static let prefix = "denoti.app-limit."
  static let group = "group.app.denoti.journal.timerprobe"

  enum Failure: Error { case unavailable }

  let event: String
  // Optional so existing notification-only limits decode unchanged.
  let restrictAccess: Bool?
  let title: String?
  let warning: String?
  let reached: String?
  let before: Int?
  let minutes: Int
  let period: String
  let start: Int?
  let end: Int?

  init(fields: [String: Any], period: String, minutes: Int, start: Int?, end: Int?, days: Int) throws {
    guard days <= 7 else { throw Failure.unavailable }
    if let value = fields["restrictAccess"] {
      guard let flag = value as? NSNumber, CFGetTypeID(flag) == CFBooleanGetTypeID()
      else { throw Failure.unavailable }
      restrictAccess = flag.boolValue
    } else {
      restrictAccess = nil
    }
    self.event = UUID().uuidString
    self.minutes = minutes
    self.period = period
    self.start = start
    self.end = end
    if fields["notifyBefore"] == nil {
      guard restrictAccess == true else { throw Failure.unavailable }
      before = nil
      title = nil
      warning = nil
      reached = nil
      return
    }
    guard let lead = fields["notifyBefore"] as? NSNumber,
          CFGetTypeID(lead) == CFNumberGetTypeID(), !CFNumberIsFloatType(lead),
          let before = lead as? Int,
          [0, 5, 10, 15, 30].contains(before), before < minutes,
          let title = fields["alertTitle"] as? String, !title.isEmpty,
          let reached = fields["reachedText"] as? String, !reached.isEmpty
    else { throw Failure.unavailable }
    let warning = before == 0 ? nil : fields["warningText"] as? String
    guard before == 0 || warning?.isEmpty == false else { throw Failure.unavailable }
    self.title = title
    self.warning = warning
    self.reached = reached
    self.before = before
  }

  static func file(for activity: String) -> URL? {
    guard activity.hasPrefix(prefix), UUID(uuidString: String(activity.dropFirst(prefix.count))) != nil
    else { return nil }
    return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)?
      .appendingPathComponent(activity + ".plist")
  }

  var interval: (start: DateComponents, end: DateComponents, repeats: Bool) {
    var first = DateComponents(hour: 0, minute: 0, second: 0)
    var last = DateComponents(hour: 23, minute: 59, second: 59)
    if period == "week" {
      first.weekday = 2
      last.weekday = 1
    } else if let start, let end {
      first.year = start / 10000
      first.month = start / 100 % 100
      first.day = start % 100
      last.year = end / 10000
      last.month = end / 100 % 100
      last.day = end % 100
    }
    return (first, last, period != "custom")
  }

  private func dayKey(_ date: Date) -> Int {
    var calendar = Calendar(identifier: .gregorian)
    calendar.firstWeekday = 2
    let first = period == "week" ? calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? date : date
    return calendar.component(.year, from: first) * 10000 + calendar.component(.month, from: first) * 100
      + calendar.component(.day, from: first)
  }

  func hasEnded(at date: Date) -> Bool {
    end.map { $0 < dayKey(date) } ?? false
  }

  // Changing the notification settings does not start a new limit period.
  private func periodKey(at now: Date) -> String? {
    let day = dayKey(now)
    if let start, let end, !(start...end).contains(day) { return nil }
    return "\(period).\(start ?? day).\(end ?? 0).\(minutes)"
  }

  func restrictionKey(at now: Date) -> String? {
    restrictAccess == true ? periodKey(at: now) : nil
  }

  func delivery(event: String, warning: Bool, previous: String?, now: Date) -> (body: String, marker: String)? {
    guard event == self.event, let body = warning ? self.warning : reached,
          let reachedMarker = periodKey(at: now) else { return nil }
    let marker = warning ? reachedMarker + ".warning" : reachedMarker
    guard previous != marker, previous != reachedMarker else { return nil }
    return (body, marker)
  }
}

#if os(iOS)
// A dedicated store lets a single limit expire without lifting any other shield.
@available(iOS 16.0, *)
struct LimitShield {
  private let settings: ManagedSettingsStore
  private let marker: URL

  init?(_ activity: String) {
    guard let url = LimitAlert.file(for: activity) else { return nil }
    settings = ManagedSettingsStore(named: .init(activity))
    marker = url.appendingPathExtension("shield")
  }

  func apply(_ application: ApplicationToken, key: String) {
    // A missing reset marker must never leave an indefinite restriction.
    do {
      try key.write(to: marker, atomically: true, encoding: .utf8)
      settings.shield.applications = [application]
    } catch {
      clear()
    }
  }

  @discardableResult
  func reconcile(_ rule: LimitAlert?, at date: Date = Date()) -> Bool {
    guard settings.shield.applications?.isEmpty == false else { return false }
    guard let key = rule?.restrictionKey(at: date),
          (try? String(contentsOf: marker, encoding: .utf8)) == key else {
      clear()
      return false
    }
    return true
  }

  func clear() {
    settings.shield.applications = nil
    try? FileManager.default.removeItem(at: marker)
  }
}
#endif
#endif
