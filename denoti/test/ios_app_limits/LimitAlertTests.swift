import Foundation

@main struct LimitAlertTests {
  static func main() throws {
    func alert(_ before: Any, _ period: String = "day", days: Int = 1, minutes: Int = 60) throws -> LimitAlert {
      try LimitAlert(fields: ["notifyBefore": before, "alertTitle": "Limit", "warningText": "Warning",
                             "reachedText": "Reached", "app": "never-share-token"],
                     period: period, minutes: minutes, start: period == "custom" ? 20261231 : nil,
                     end: period == "custom" ? 20270101 : nil, days: days)
    }
    let calendar = Calendar(identifier: .gregorian)
    func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
      calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }
    let first = date(2026, 12, 31), next = date(2027, 1, 1)
    for before in [0, 5, 10, 15, 30] {
      let daily = try alert(before)
      precondition(daily.interval.repeats && daily.interval.start.hour == 0 && daily.interval.end.hour == 23)
      let early = daily.delivery(event: daily.event, warning: true, previous: nil, now: first)
      precondition(early?.body == (before == 0 ? nil : "Warning"))
      if let early {
        precondition(daily.delivery(event: daily.event, warning: true, previous: early.marker, now: first) == nil)
      }
      let final = daily.delivery(event: daily.event, warning: false, previous: early?.marker, now: first)!
      precondition(final.body == "Reached")
      let edited = try alert(before)
      precondition(edited.delivery(event: daily.event, warning: false, previous: nil, now: next) == nil)
      for warning in [false, true] {
        precondition(edited.delivery(event: edited.event, warning: warning, previous: final.marker, now: first) == nil)
      }
      precondition(edited.delivery(event: edited.event, warning: false, previous: final.marker, now: next) != nil)
    }
    let week = try alert(5, "week", days: 7)
    precondition(week.interval.repeats && week.interval.start.weekday == 2 && week.interval.end.weekday == 1)
    let last = week.delivery(event: week.event, warning: false, previous: nil, now: first)!.marker
    precondition(week.delivery(event: week.event, warning: false, previous: last, now: date(2027, 1, 3)) == nil)
    precondition(week.delivery(event: week.event, warning: true, previous: last, now: date(2027, 1, 4)) != nil)

    let data = try PropertyListEncoder().encode(alert(10, "custom", days: 2))
    precondition(data.range(of: Data("never-share-token".utf8)) == nil)
    // The previous build stored only notification settings, with no restriction flag.
    precondition(data.range(of: Data("restrictAccess".utf8)) == nil)
    let custom = try PropertyListDecoder().decode(LimitAlert.self, from: data)
    precondition(custom.restrictionKey(at: first) == nil && custom.before == 10)
    precondition(!custom.interval.repeats && custom.interval.start.day == 31 && custom.interval.end.day == 1)
    precondition(!custom.hasEnded(at: next) && custom.hasEnded(at: date(2027, 1, 2)))
    for day in [first, next] {
      precondition(custom.delivery(event: custom.event, warning: false, previous: nil, now: day) != nil)
    }
    for day in [date(2026, 12, 30), date(2027, 1, 2)] {
      precondition(custom.delivery(event: custom.event, warning: true, previous: nil, now: day) == nil)
    }
    for before in [-1, 1, 20, 60] { precondition((try? alert(before)) == nil) }
    precondition((try? alert(false)) == nil && (try? alert(5.0)) == nil)
    precondition((try? alert(5, minutes: 5)) == nil)
    precondition((try? alert(5, "custom", days: 8)) == nil)
    precondition((try? alert(0, "month", days: 31)) == nil)

    func restriction(_ period: String, days: Int, minutes: Int = 60, withAlert: Bool = false) throws -> LimitAlert {
      var fields: [String: Any] = ["restrictAccess": true]
      if withAlert {
        fields["notifyBefore"] = 5
        fields["alertTitle"] = "Limit"
        fields["warningText"] = "Warning"
        fields["reachedText"] = "Reached"
      }
      return try LimitAlert(fields: fields, period: period, minutes: minutes,
                            start: period == "custom" ? 20261231 : nil,
                            end: period == "custom" ? 20270101 : nil, days: days)
    }
    let silent = try restriction("day", days: 1)
    precondition(silent.restrictionKey(at: first) != nil && silent.before == nil)
    precondition(silent.delivery(event: silent.event, warning: false, previous: nil, now: first) == nil)
    precondition(silent.restrictionKey(at: first) != silent.restrictionKey(at: next))
    let both = try restriction("day", days: 1, withAlert: true)
    precondition(both.restrictionKey(at: first) == silent.restrictionKey(at: first))
    precondition(both.delivery(event: both.event, warning: false, previous: nil, now: first)?.body == "Reached")
    let longer = try restriction("day", days: 1, minutes: 120)
    precondition(silent.restrictionKey(at: first) != longer.restrictionKey(at: first))
    let weekly = try restriction("week", days: 7)
    precondition(weekly.restrictionKey(at: first) == weekly.restrictionKey(at: date(2027, 1, 3)))
    precondition(weekly.restrictionKey(at: first) != weekly.restrictionKey(at: date(2027, 1, 4)))
    let bounded = try restriction("custom", days: 2)
    precondition(bounded.restrictionKey(at: first) != nil)
    precondition(bounded.restrictionKey(at: first) == bounded.restrictionKey(at: next))
    precondition(bounded.restrictionKey(at: date(2026, 12, 30)) == nil)
    precondition(bounded.restrictionKey(at: date(2027, 1, 2)) == nil)
    precondition((try? restriction("month", days: 31)) == nil)
    precondition((try? restriction("custom", days: 8)) == nil)
    for invalid in [1 as Any, "true", false] {
      precondition((try? LimitAlert(fields: ["restrictAccess": invalid], period: "day", minutes: 60,
                                    start: nil, end: nil, days: 1)) == nil)
    }
    try checkClockChanges(daily: both, weekly: weekly, custom: bounded)
    print("iOS alerts, restrictions, restarts, time zones and calendar resets passed")
  }

  private static func checkClockChanges(daily: LimitAlert, weekly: LimitAlert, custom: LimitAlert) throws {
    // Change only this test process's calendar defaults, as if travelling with saved limits.
    let original = NSTimeZone.default
    defer { NSTimeZone.default = original }
    let formatter = ISO8601DateFormatter()
    func utc(_ value: String) -> Date { formatter.date(from: value + "Z")! }

    NSTimeZone.default = TimeZone(identifier: "America/New_York")!
    let sunday = utc("2026-01-04T23:30:00")
    let week = weekly.restrictionKey(at: sunday)!
    let lastEvening = utc("2026-12-30T23:30:00")
    precondition(custom.restrictionKey(at: lastEvening) == nil)
    let first = utc("2024-11-03T05:30:00"), repeated = utc("2024-11-03T06:30:00")
    let marker = daily.delivery(event: daily.event, warning: false, previous: nil, now: first)!.marker
    let saved = try PropertyListEncoder().encode(daily)
    let restored = try PropertyListDecoder().decode(LimitAlert.self, from: saved)
    precondition(restored.restrictionKey(at: repeated) == marker)
    for warning in [false, true] {
      precondition(restored.delivery(event: daily.event, warning: warning, previous: marker, now: repeated) == nil)
    }
    // The local day lasts 25 or 23 hours. Reset at midnight in both cases.
    for start in ["2024-11-04T05:00:00", "2024-03-11T04:00:00"] {
      let midnight = utc(start)
      let previous = restored.restrictionKey(at: midnight.addingTimeInterval(-1))!
      precondition(restored.restrictionKey(at: midnight) != previous)
      precondition(restored.delivery(event: daily.event, warning: true, previous: previous, now: midnight) != nil)
    }

    NSTimeZone.default = TimeZone(identifier: "Europe/Kyiv")!
    precondition(weekly.restrictionKey(at: sunday) != week)
    precondition(custom.restrictionKey(at: lastEvening) != nil)
    precondition(custom.hasEnded(at: utc("2027-01-01T22:00:00")))
  }
}
