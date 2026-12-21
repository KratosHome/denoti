import Foundation
import FlutterMacOS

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
    print("App usage storage and timing passed")
  }
}
