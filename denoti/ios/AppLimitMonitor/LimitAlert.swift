#if DENOTI_FAMILY_CONTROLS && !targetEnvironment(simulator)
import Foundation

// Only the alert settings cross the App Group boundary, never application tokens or usage.
struct LimitAlert: Codable {
  static let prefix = "denoti.app-limit."
  static let group = "group.app.denoti.journal.timerprobe"

  enum Failure: Error { case unavailable }

  let event: String
  let title: String
  let warning: String?
  let reached: String
  let before: Int
  let minutes: Int
  let period: String
  let start: Int?
  let end: Int?

  init(fields: [String: Any], period: String, minutes: Int, start: Int?, end: Int?, days: Int) throws {
    guard days <= 7, let lead = fields["notifyBefore"] as? NSNumber,
          CFGetTypeID(lead) == CFNumberGetTypeID(), !CFNumberIsFloatType(lead),
          let before = lead as? Int,
          [0, 5, 10, 15, 30].contains(before), before < minutes,
          let title = fields["alertTitle"] as? String, !title.isEmpty,
          let reached = fields["reachedText"] as? String, !reached.isEmpty
    else { throw Failure.unavailable }
    let warning = before == 0 ? nil : fields["warningText"] as? String
    guard before == 0 || warning?.isEmpty == false else { throw Failure.unavailable }
    self.event = UUID().uuidString
    self.title = title
    self.warning = warning
    self.reached = reached
    self.before = before
    self.minutes = minutes
    self.period = period
    self.start = start
    self.end = end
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

  // A save changes the event ID, but changing settings must not replay an alert
  // for the same duration and calendar period.
  func delivery(event: String, warning: Bool, previous: String?, now: Date) -> (body: String, marker: String)? {
    guard event == self.event, let body = warning ? self.warning : reached else { return nil }
    let day = dayKey(now)
    if let start, let end, !(start...end).contains(day) { return nil }
    let reachedMarker = "\(period).\(start ?? day).\(end ?? 0).\(minutes)"
    let marker = warning ? reachedMarker + ".warning" : reachedMarker
    guard previous != marker, previous != reachedMarker else { return nil }
    return (body, marker)
  }
}
#endif
