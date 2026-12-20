import Foundation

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
    func date(_ month: Int, _ day: Int) -> Date {
      calendar.date(from: DateComponents(year: 2025, month: month, day: day))!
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
    let march = try store.totals(from: date(3, 1), to: midnight)
    precondition(march.count == 1 && march[0]["milliseconds"] as? Int64 == 3500)
    precondition(march[0]["name"] as? String == "Old")
    let april = try store.totals(from: midnight, to: date(5, 1))
    precondition(april.compactMap { $0["bundleID"] as? String } == ["b", "a"])
    precondition(april.compactMap { $0["milliseconds"] as? Int64 } == [4000, 2000])
    let week = try store.totals(from: date(3, 31), to: date(4, 7))
    precondition(week[0]["name"] as? String == name && week[0]["milliseconds"] as? Int64 == 5500)

    for (month, day, hours) in [(3, 9, 23), (11, 2, 25)] {
      try store.add(bundleID: "dst", name: "Clock", from: date(month, day - 1),
                    to: date(month, day + 2))
      let rows = try store.totals(from: date(month, day), to: date(month, day + 1))
      precondition(rows.count == 1 && rows[0]["milliseconds"] as? Int64 == Int64(hours * 3600000))
    }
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
