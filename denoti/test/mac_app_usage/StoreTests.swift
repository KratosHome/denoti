import AppKit
import FlutterMacOS
import SQLite3

@main
struct StoreTests {
  static func main() throws {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try files.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try? files.removeItem(at: root) }
    let url = root.appendingPathComponent("usage.sqlite")

    NSTimeZone.default = TimeZone(identifier: "America/New_York")!
    let calendar = Calendar(identifier: .gregorian)
    func date(_ month: Int, _ day: Int, year: Int = 2025) -> Date {
      calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }
    let midnight = date(4, 1)
    let name = "Мій 'Редактор' 🎨"
    do {
      let store = try AppUsageStore(url: url)
      try store.add(bundleID: "a", name: "Old", from: midnight.addingTimeInterval(-3.5),
                    to: midnight.addingTimeInterval(0.5))
      try store.add(bundleID: "a", name: name, from: midnight.addingTimeInterval(0.5),
                    to: midnight.addingTimeInterval(2))
      try store.add(bundleID: "b", name: name, from: midnight.addingTimeInterval(2),
                    to: midnight.addingTimeInterval(6))
      try store.add(bundleID: "ignored", name: "Idle", from: midnight, to: midnight)
    }
    // Reopen a populated build 51 database without the new table or index.
    do {
      var db: OpaquePointer?
      precondition(sqlite3_open(url.path, &db) == SQLITE_OK)
      defer { sqlite3_close(db) }
      precondition(sqlite3_exec(db, "DROP TABLE app_limits; DROP INDEX app_usage_by_bundle", nil, nil, nil) == SQLITE_OK)
    }
    let store = try AppUsageStore(url: url)
    func days(_ row: [String: Any]) -> [String: Int64] {
      let values = row["days"] as! [String: Int64]
      precondition(row["milliseconds"] as? Int64 == values.values.reduce(0, +))
      return values
    }
    let march = try store.totals(from: date(3, 1), to: midnight)
    precondition(march.count == 1 && march[0]["milliseconds"] as? Int64 == 3500)
    precondition(march[0]["name"] as? String == "Old")
    precondition(days(march[0]) == ["20250331": 3500])
    let april = try store.totals(from: midnight, to: date(5, 1))
    precondition(april.compactMap { $0["bundleID"] as? String } == ["b", "a"])
    precondition(april.compactMap { $0["milliseconds"] as? Int64 } == [4000, 2000])
    let week = try store.totals(from: date(3, 31), to: date(4, 7))
    precondition(week[0]["name"] as? String == name && week[0]["milliseconds"] as? Int64 == 5500)
    precondition(days(week[0]) == ["20250331": 3500, "20250401": 2000])
    precondition(days(week[1]) == ["20250401": 4000])

    let newYear = date(1, 1, year: 2026)
    let third = date(1, 3, year: 2026)
    try store.add(bundleID: "b", name: "Old", from: newYear.addingTimeInterval(-1), to: newYear)
    try store.add(bundleID: "b", name: "New", from: third, to: third.addingTimeInterval(2))
    try store.add(bundleID: "a", name: "Tie", from: newYear, to: newYear.addingTimeInterval(3))
    let acrossYears = try store.totals(from: date(12, 31), to: date(1, 4, year: 2026))
    precondition(acrossYears.compactMap { $0["bundleID"] as? String } == ["a", "b"])
    precondition(days(acrossYears[0]) == ["20260101": 3000])
    precondition(days(acrossYears[1]) == ["20251231": 1000, "20260103": 2000])
    precondition(acrossYears[1]["name"] as? String == "New")
    let january = try store.totals(from: newYear, to: third)
    precondition(january.count == 1 && days(january[0]) == ["20260101": 3000])

    for (month, day, hours) in [(3, 9, 23), (11, 2, 25)] {
      try store.add(bundleID: "dst", name: "Clock", from: date(month, day - 1),
                    to: date(month, day + 2))
      let rows = try store.totals(from: date(month, day), to: date(month, day + 1))
      precondition(rows.count == 1 && rows[0]["milliseconds"] as? Int64 == Int64(hours * 3600000))
      let key = String(format: "2025%02d%02d", month, day)
      precondition(days(rows[0]) == [key: Int64(hours * 3600000)])
    }

    let boundary = date(6, 2)
    let epoch = Int64(boundary.timeIntervalSince1970 * 1000)
    let codec = FlutterStandardMessageCodec.sharedInstance()
    let snapshot = codec.encode([
      ["planID": 7, "from": epoch + 2500],
      ["planID": 7, "from": epoch - 1000, "to": epoch + 1300],
      ["planID": 8, "from": epoch - 9000],
      ["planID": 7, "from": epoch - 2000, "to": epoch + 500],
      ["planID": 7, "from": epoch - 6000, "to": epoch - 4500],
    ])
    let entries = codec.decode(snapshot) as! [[String: Int64]]
    let running = entries.map { AppUsageTimer($0)! }
    func sample(_ start: TimeInterval, _ end: TimeInterval, _ timers: [AppUsageTimer]) throws {
      try store.add(bundleID: "editor", name: name, from: boundary.addingTimeInterval(start),
                    to: boundary.addingTimeInterval(end), timers: timers)
    }
    func report() throws -> [String: Any] {
      let rows = try AppUsageStore(url: url).totals(from: date(6, 1), to: date(6, 3))
      precondition(rows.count == 1)
      return rows[0]
    }
    try sample(-8, -3, running)
    try store.setLink(bundleID: "editor", areaID: "work", planID: 7)
    try sample(-3, 5, running)
    try sample(5, 8, [])
    let linked = try report()
    precondition(linked["areaID"] as? String == "work" && linked["planID"] as? Int64 == 7)
    precondition(days(linked) == ["20250601": 8000, "20250602": 8000])
    let overlap: [String: Int64] = ["20250601": 2000, "20250602": 3800]
    precondition(linked["taskDays"] as? [String: Int64] == overlap)

    try store.setLink(bundleID: "editor", areaID: nil, planID: 8)
    try sample(8, 10, running + running)
    let changed = try report()
    precondition(changed["areaID"] == nil && changed["planID"] as? Int64 == 8)
    precondition(changed["taskDays"] as? [String: Int64] == ["20250602": 2000])
    try store.setLink(bundleID: "editor", areaID: "study", planID: nil)
    try sample(10, 11, running)
    let area = try report()
    precondition(area["areaID"] as? String == "study" && area["planID"] == nil && area["taskDays"] == nil)
    try store.setLink(bundleID: "editor", areaID: nil, planID: nil)
    let cleared = try report()
    precondition(cleared["areaID"] == nil && cleared["planID"] == nil && cleared["taskDays"] == nil)
    try store.setLink(bundleID: "editor", areaID: "work", planID: 7)
    let restored = try report()
    precondition(days(restored) == ["20250601": 8000, "20250602": 11000])
    precondition(restored["taskDays"] as? [String: Int64] == overlap)

    func checkLimit(_ id: String, on date: Date, used: Int64, enabled: Bool = true) throws -> [String: Any] {
      let rows = try AppUsageStore(url: url).limits(now: date)
      let matches = rows.filter { $0["id"] as? String == id }
      precondition(matches.count == 1)
      precondition(matches[0]["enabled"] as? Bool == enabled && matches[0]["usedMs"] as? Int64 == used)
      return matches[0]
    }
    let daily: [String: Any] = ["id": "a", "period": "day", "minutes": 60, "enabled": true]
    try store.setLimit(codec.decode(codec.encode(daily)) as! [String: Any])
    let dayLimit = try checkLimit("a", on: midnight, used: 2000)
    precondition(dayLimit["name"] as? String == "Tie" && dayLimit["minutes"] as? Int64 == 60)
    try store.setLink(bundleID: "a", areaID: "work", planID: nil)
    let linkedArea = try checkLimit("a", on: date(4, 2), used: 0)
    precondition(linkedArea["areaID"] as? String == "work" && linkedArea["planID"] == nil)
    try store.setLink(bundleID: "a", areaID: nil, planID: 7)
    let linkedPlan = try checkLimit("a", on: date(4, 2), used: 0)
    precondition(linkedPlan["areaID"] == nil && linkedPlan["planID"] as? Int64 == 7)
    try store.setLink(bundleID: "a", areaID: nil, planID: nil)
    let unlinked = try checkLimit("a", on: date(4, 2), used: 0)
    precondition(unlinked["areaID"] == nil && unlinked["planID"] == nil)
    let weekly: [String: Any] = ["id": "a", "period": "week", "minutes": 10080, "enabled": true]
    try store.setLimit(weekly)
    _ = try checkLimit("a", on: date(4, 6), used: 5500) // Sunday still includes March 31.
    _ = try checkLimit("a", on: date(4, 7), used: 0)
    try store.setLimit(["id": "b", "period": "week", "minutes": 5, "enabled": true])
    _ = try checkLimit("b", on: newYear, used: 1000)
    _ = try checkLimit("b", on: third, used: 3000)
    try store.setLimit(["id": "b", "period": "month", "minutes": 44640, "enabled": false])
    let disabled = try checkLimit("b", on: third, used: 2000, enabled: false)
    precondition(disabled["period"] as? String == "month" && disabled["minutes"] as? Int64 == 44640)
    let custom: [String: Any] = ["id": "dst", "period": "custom", "start": 20250309, "end": 20250310,
                                 "minutes": 2880, "enabled": true]
    try store.setLimit(custom)
    _ = try checkLimit("dst", on: date(3, 8), used: 0)
    _ = try checkLimit("dst", on: date(3, 9), used: 23 * 3600000)
    let ended = try checkLimit("dst", on: date(11, 2), used: 47 * 3600000)
    precondition(ended["start"] as? Int64 == 20250309 && ended["end"] as? Int64 == 20250310)
    try store.setLimit(["id": "dst", "period": "day", "minutes": 1440, "enabled": true])
    let autumn = try checkLimit("dst", on: date(11, 2), used: 25 * 3600000)
    precondition(autumn["start"] == nil && autumn["end"] == nil)

    let invalid: [[String: Any]] = [
      ["id": ""], ["id": "a\0b"], ["id": "unseen"], ["period": "year"], ["minutes": 0],
      ["minutes": 1441], ["minutes": true], ["minutes": 7.5], ["enabled": 1],
      ["period": "custom"], ["period": "custom", "start": 20250229, "end": 20250301],
      ["period": "custom", "start": 20250401, "end": 20250301],
      ["period": "custom", "start": 20240229, "end": 20240229, "minutes": 1441],
    ]
    for entry in invalid {
      do {
        try store.setLimit(daily.merging(entry) { _, value in value })
        preconditionFailure("Invalid limit accepted: \(entry)")
      } catch {}
    }
    _ = try checkLimit("a", on: midnight, used: 5500)
    try store.setLimit(["id": "b", "period": "month", "minutes": 44640, "enabled": true])
    _ = try checkLimit("b", on: third, used: 2000)
    try store.setLimit(["id": "b", "remove": true])
    let remaining = try store.limits(now: third)
    precondition(Set(remaining.compactMap { $0["id"] as? String }) == ["dst", "a"])
    let unchanged = try store.totals(from: newYear, to: date(1, 4, year: 2026))
    precondition(unchanged.count == 2 && days(unchanged[1]) == ["20260103": 2000])

    // Upgrade a build 52 limit. Reopen the store for every increment to test relaunches.
    let alertsURL = root.appendingPathComponent("alerts.sqlite")
    do {
      var db: OpaquePointer?
      precondition(sqlite3_open(alertsURL.path, &db) == SQLITE_OK)
      defer { sqlite3_close(db) }
      precondition(sqlite3_exec(db, """
        CREATE TABLE app_limits (bundle_id TEXT PRIMARY KEY, period TEXT, minutes INTEGER,
                                 enabled INTEGER, start_day INTEGER, end_day INTEGER) WITHOUT ROWID;
        INSERT INTO app_limits VALUES ('app', 'day', 6, 1, NULL, NULL)
        """, nil, nil, nil) == SQLITE_OK)
    }
    let alerts = try AppUsageStore(url: alertsURL)
    func tick(_ day: Date, _ start: TimeInterval, _ end: TimeInterval, _ expected: String? = nil) throws {
      let actual = try AppUsageStore(url: alertsURL).add(bundleID: "app", name: name,
        from: day.addingTimeInterval(start), to: day.addingTimeInterval(end))
      precondition(actual == expected.map { AppUsageStore.Alert(title: "Ліміт", body: $0) })
    }
    let rule: [String: Any] = ["id": "app", "period": "day", "minutes": 6, "enabled": true,
      "notifyBefore": 5, "alertTitle": "Ліміт", "warningText": "Ще 5 хв", "reachedText": "Час вичерпано"]
    func save(_ fields: [String: Any] = [:]) throws {
      let data = rule.merging(fields) { _, new in new }
      try alerts.setLimit(codec.decode(codec.encode(data)) as! [String: Any])
    }
    try tick(midnight, 0, 59)
    let migrated = try alerts.limits(now: midnight)
    precondition(migrated.count == 1 && migrated[0]["notifyBefore"] == nil && migrated[0]["minutes"] as? Int64 == 6)
    try save()
    try tick(midnight, 59, 59.999)
    try tick(midnight, 59.999, 60, "Ще 5 хв")
    try save()
    try tick(midnight, 60, 359.9)
    try tick(midnight, 359.9, 361, "Час вичерпано")
    try tick(midnight, 361, 370)
    for value in [0, 5, 10, 15, 30] {
      try save(["minutes": 60, "notifyBefore": value])
      let row = try alerts.limits(now: midnight)[0]
      precondition(row["notifyBefore"] as? Int64 == Int64(value))
    }
    let badAlerts: [[String: Any]] = [
      ["notifyBefore": -1], ["notifyBefore": 1], ["notifyBefore": true], ["notifyBefore": 5.0],
      ["minutes": 5], ["minutes": 4], ["warningText": ""], ["alertTitle": "x\0y"], ["reachedText": false],
    ]
    for fields in badAlerts {
      do { try save(fields); preconditionFailure("Invalid alert accepted: \(fields)") } catch {}
    }
    let april2 = date(4, 2)
    try save(["enabled": false])
    try tick(april2, -5, 65)
    try save()
    try tick(april2, 65, 70) // Already past the warning on re-enable.
    try tick(april2, 70, 365, "Час вичерпано")
    try tick(date(4, 3), 0, 365, "Час вичерпано") // Never send both alerts in one tick.
    try save(["period": "week"])
    try tick(newYear, -40, 20, "Ще 5 хв")
    try tick(third, 0, 300, "Час вичерпано")
    try tick(date(1, 5, year: 2026), -40, 20)
    try tick(date(1, 5, year: 2026), 20, 60, "Ще 5 хв")
    try save(["period": "month", "minutes": 1, "notifyBefore": 0])
    try tick(date(2, 1, year: 2026), -40, 59)
    try tick(date(2, 2, year: 2026), 0, 1, "Час вичерпано")
    try save(["period": "custom", "start": 20260301, "end": 20260302])
    try tick(date(3, 1, year: 2026), -120, 30)
    try tick(date(3, 2, year: 2026), 0, 30, "Ще 5 хв")
    try tick(date(3, 3, year: 2026), 0, 330)
    try alerts.setLimit(["id": "app", "period": "day", "enabled": true, "minutes": 1])
    try tick(date(3, 4, year: 2026), 0, 65)
    try save()
    try alerts.setLimit(["id": "app", "remove": true])
    try tick(date(3, 5, year: 2026), 0, 365)

    var clock = AppUsageClock()
    let a = AppUsageClock.App(id: "a", name: "A")
    let b = AppUsageClock.App(id: "b", name: "B")
    func transition(_ app: AppUsageClock.App?, _ seconds: TimeInterval, idle: TimeInterval = 0,
                    uptime: TimeInterval? = nil) -> String? {
      let span = clock.advance(to: app, now: midnight.addingTimeInterval(seconds),
                               uptime: uptime ?? seconds, idle: idle)
      return span.map { "\($0.app.id) \(Int($0.end.timeIntervalSince($0.start)))" }
    }
    precondition(transition(a, 0) == nil)
    precondition(transition(b, 5) == "a 5")
    precondition(transition(b, 5) == nil)
    precondition(transition(b, 315, idle: 310) == "b 300")
    precondition(transition(a, 600) == nil)
    precondition(transition(nil, 606) == "a 6")
    precondition(transition(b, 900) == nil)
    precondition(transition(a, 1900, uptime: 903) == "b 3")
    precondition(transition(b, 1000, uptime: 907) == nil) // Clock set back.
    precondition(transition(nil, 1006, uptime: 913) == "b 6")
    precondition(transition(nil, 1100, uptime: 915) == nil)
    precondition(transition(a, 8000, uptime: 917) == nil) // Wake starts a fresh interval.
    precondition(transition(a, 8015, uptime: 932) == "a 15")
    precondition(transition(a, 9000, uptime: 2) == nil) // Uptime reset.
    precondition(transition(nil, 9003, uptime: 5) == "a 3")

    checkPauses(at: midnight)
    try checkZoneChange(at: midnight, url: root.appendingPathComponent("travel.sqlite"))
    print("App usage storage, timing, sleep, time zones and limit alerts passed")
  }

  static func checkPauses(at now: Date) {
    var pauses = AppUsagePauses()
    let timer = Timer(timeInterval: 15, repeats: true) { _ in preconditionFailure() }
    defer { timer.invalidate() }
    for event in [NSWorkspace.screensDidSleepNotification, NSWorkspace.willSleepNotification,
                  NSWorkspace.sessionDidResignActiveNotification, NSWorkspace.screensDidSleepNotification,
                  NSWorkspace.didWakeNotification, NSWorkspace.didActivateApplicationNotification,
                  NSWorkspace.screensDidWakeNotification] {
      pauses.update(event, heartbeat: timer, now: now)
      // Foundation clamps distantFuture to the maximum supported timer date.
      precondition(pauses.active && timer.fireDate.timeIntervalSince(now) > 86400)
    }
    pauses.update(NSWorkspace.sessionDidBecomeActiveNotification, heartbeat: timer, now: now)
    pauses.update(NSWorkspace.didActivateApplicationNotification, heartbeat: timer, now: now.addingTimeInterval(3))
    precondition(!pauses.active && timer.fireDate == now.addingTimeInterval(15))
  }

  static func checkZoneChange(at midnight: Date, url: URL) throws {
    let originalZone = NSTimeZone.default
    defer { NSTimeZone.default = originalZone }
    let app = AppUsageClock.App(id: "reader", name: "Reader")
    var clock = AppUsageClock()
    func sample(_ offset: TimeInterval, _ uptime: TimeInterval) throws -> AppUsageStore.Alert? {
      guard let span = clock.advance(to: app, now: midnight.addingTimeInterval(offset),
                                     uptime: uptime, idle: 0) else { return nil }
      return try AppUsageStore(url: url).add(bundleID: app.id, name: app.name, from: span.start,
                                            to: span.end, calendar: span.calendar)
    }
    _ = try sample(-120, 100)
    _ = try sample(-70, 150)
    try AppUsageStore(url: url).setLimit(["id": app.id, "period": "day", "minutes": 1,
      "enabled": true, "notifyBefore": 0, "alertTitle": "Limit", "reachedText": "Reached"])
    // Tokyo is already on April 1. The last 10 seconds in New York belong to March 31.
    NSTimeZone.default = TimeZone(identifier: "Asia/Tokyo")!
    let crossing = try sample(-60, 160)
    precondition(crossing == AppUsageStore.Alert(title: "Limit", body: "Reached"))
    _ = try sample(-50, 170)
    clock = AppUsageClock()
    _ = try sample(3600, 3)
    let next = try sample(3650, 53)
    precondition(next == crossing)
    NSTimeZone.default = originalZone
    let store = try AppUsageStore(url: url)
    let rows = try store.totals(from: midnight.addingTimeInterval(-86400), to: midnight.addingTimeInterval(86400))
    precondition(rows.count == 1 && rows[0]["days"] as? [String: Int64] == ["20250331": 60000, "20250401": 60000])
  }
}
