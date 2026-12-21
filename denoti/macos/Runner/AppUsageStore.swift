import Foundation
import SQLite3

// Journal timers stay in memory. All bounds are epoch milliseconds.
struct AppUsageTimer: Equatable {
  let planID: Int64
  let from: Int64
  let to: Int64

  init?(_ entry: [String: Int64]) {
    guard let planID = entry["planID"], planID > 0, let from = entry["from"] else { return nil }
    self.planID = planID
    self.from = from
    to = entry["to"] ?? .max
  }
}

/// Local calendar-day totals only. No window titles or activity timeline.
final class AppUsageStore {
  struct Alert: Equatable {
    let title: String
    let body: String
  }

  private enum Failure: Error { case storage, invalidData }
  private let db: OpaquePointer
  private let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

  init(url: URL) throws {
    var handle: OpaquePointer?
    guard sqlite3_open(url.path, &handle) == SQLITE_OK, let connection = handle else {
      sqlite3_close(handle)
      throw Failure.storage
    }
    let schema = """
      CREATE TABLE IF NOT EXISTS app_usage (
        day INTEGER NOT NULL,
        bundle_id TEXT NOT NULL,
        name TEXT NOT NULL,
        milliseconds INTEGER NOT NULL CHECK (milliseconds > 0),
        PRIMARY KEY (day, bundle_id)
      ) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS app_links (
        bundle_id TEXT PRIMARY KEY,
        area_id TEXT,
        plan_id INTEGER,
        CHECK (area_id IS NOT NULL OR plan_id IS NOT NULL)
      ) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS app_task_usage (
        day INTEGER NOT NULL,
        bundle_id TEXT NOT NULL,
        plan_id INTEGER NOT NULL,
        milliseconds INTEGER NOT NULL CHECK (milliseconds > 0),
        PRIMARY KEY (day, bundle_id, plan_id)
      ) WITHOUT ROWID;
      CREATE INDEX IF NOT EXISTS app_usage_by_bundle ON app_usage(bundle_id, day);
      CREATE TABLE IF NOT EXISTS app_limits (
        bundle_id TEXT PRIMARY KEY,
        period TEXT NOT NULL CHECK (period IN ('day', 'week', 'month', 'custom')),
        minutes INTEGER NOT NULL CHECK (minutes > 0),
        enabled INTEGER NOT NULL CHECK (enabled IN (0, 1)),
        start_day INTEGER,
        end_day INTEGER,
        CHECK ((period = 'custom' AND start_day IS NOT NULL AND end_day IS NOT NULL AND start_day <= end_day)
            OR (period <> 'custom' AND start_day IS NULL AND end_day IS NULL))
      ) WITHOUT ROWID
      """
    guard sqlite3_exec(connection, schema, nil, nil, nil) == SQLITE_OK else {
      sqlite3_close(connection)
      throw Failure.storage
    }
    // Limits created before build 53 remain silent until the user opts in.
    if sqlite3_table_column_metadata(connection, nil, "app_limits", "notify_before",
                                     nil, nil, nil, nil, nil) != SQLITE_OK {
      let upgrade = """
        BEGIN IMMEDIATE;
        ALTER TABLE app_limits ADD COLUMN notify_before INTEGER CHECK (notify_before IN (0, 5, 10, 15, 30));
        ALTER TABLE app_limits ADD COLUMN alert_title TEXT;
        ALTER TABLE app_limits ADD COLUMN warning_text TEXT;
        ALTER TABLE app_limits ADD COLUMN reached_text TEXT;
        COMMIT;
        """
      guard sqlite3_exec(connection, upgrade, nil, nil, nil) == SQLITE_OK else {
        sqlite3_close(connection)
        throw Failure.storage
      }
    }
    db = connection
  }

  deinit { sqlite3_close(db) }

  private func prepare(_ sql: String) throws -> OpaquePointer {
    var statement: OpaquePointer?
    guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
      throw Failure.storage
    }
    return statement
  }

  // Keep the recorded local day stable across time-zone changes.
  private func day(_ date: Date, _ calendar: Calendar) -> Int64 {
    Int64(calendar.component(.year, from: date) * 10000
      + calendar.component(.month, from: date) * 100 + calendar.component(.day, from: date))
  }

  func setLimit(_ input: [String: Any]) throws {
    guard let id = input["id"] as? String, !id.isEmpty, !id.contains("\0") else { throw Failure.invalidData }
    func flag(_ key: String) throws -> Bool {
      guard let value = input[key] as? NSNumber, CFGetTypeID(value) == CFBooleanGetTypeID()
      else { throw Failure.invalidData }
      return value.boolValue
    }
    func integer(_ key: String) throws -> Int64 {
      guard let value = input[key] as? NSNumber, CFGetTypeID(value) == CFNumberGetTypeID(),
        !CFNumberIsFloatType(value) else { throw Failure.invalidData }
      return value.int64Value
    }
    let remove = input["remove"] == nil ? false : try flag("remove")
    let stmt = try prepare(remove ? "DELETE FROM app_limits WHERE bundle_id = ?" : """
      INSERT INTO app_limits(bundle_id, period, minutes, enabled, start_day, end_day,
                             notify_before, alert_title, warning_text, reached_text)
      SELECT ?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10 WHERE EXISTS (SELECT 1 FROM app_usage WHERE bundle_id = ?1)
      ON CONFLICT(bundle_id) DO UPDATE SET period = excluded.period, minutes = excluded.minutes,
        enabled = excluded.enabled, start_day = excluded.start_day, end_day = excluded.end_day,
        notify_before = excluded.notify_before, alert_title = excluded.alert_title,
        warning_text = excluded.warning_text, reached_text = excluded.reached_text
      """)
    defer { sqlite3_finalize(stmt) }
    guard sqlite3_bind_text(stmt, 1, id, -1, transient) == SQLITE_OK else { throw Failure.storage }
    if !remove {
      guard let period = input["period"] as? String else { throw Failure.invalidData }
      let minutes = try integer("minutes")
      let enabled = try flag("enabled")
      let days: Int
      switch period {
      case "day": days = 1
      case "week": days = 7
      case "month": days = 31
      case "custom":
        let start = try integer("start"), end = try integer("end")
        days = try customDays(start, end)
        guard sqlite3_bind_int64(stmt, 5, start) == SQLITE_OK, sqlite3_bind_int64(stmt, 6, end) == SQLITE_OK
        else { throw Failure.storage }
      default: throw Failure.invalidData
      }
      guard minutes > 0, minutes <= Int64(days * 1440),
        period == "custom" || (input["start"] == nil && input["end"] == nil)
      else { throw Failure.invalidData }
      guard sqlite3_bind_text(stmt, 2, period, -1, transient) == SQLITE_OK,
        sqlite3_bind_int64(stmt, 3, minutes) == SQLITE_OK,
        sqlite3_bind_int(stmt, 4, enabled ? 1 : 0) == SQLITE_OK else { throw Failure.storage }
      if input["notifyBefore"] != nil {
        let lead = try integer("notifyBefore")
        guard [0, 5, 10, 15, 30].contains(lead), lead < minutes else { throw Failure.invalidData }
        guard sqlite3_bind_int64(stmt, 7, lead) == SQLITE_OK else { throw Failure.storage }
        func bindText(_ key: String, _ index: Int32) throws {
          guard let text = input[key] as? String, !text.isEmpty, !text.contains("\0") else { throw Failure.invalidData }
          guard sqlite3_bind_text(stmt, index, text, -1, transient) == SQLITE_OK else { throw Failure.storage }
        }
        try bindText("alertTitle", 8)
        if lead > 0 { try bindText("warningText", 9) }
        try bindText("reachedText", 10)
      }
    }
    guard sqlite3_step(stmt) == SQLITE_DONE else { throw Failure.storage }
    if !remove && sqlite3_changes(db) == 0 { throw Failure.invalidData }
  }

  private func customDays(_ first: Int64, _ last: Int64) throws -> Int {
    // Validate calendar labels, independent of daylight saving and local time-zone changes.
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    func date(_ key: Int64) -> Date? {
      let parts = DateComponents(year: Int(key / 10000), month: Int(key / 100 % 100), day: Int(key % 100))
      guard let date = calendar.date(from: parts), day(date, calendar) == key else { return nil }
      return date
    }
    guard first >= 19000101, first <= last, last <= 99991231, let start = date(first), let end = date(last),
      let days = calendar.dateComponents([.day], from: start, to: end).day else { throw Failure.invalidData }
    return days + 1
  }

  // The report and threshold checks must use the same local calendar boundaries.
  private static let firstDay = """
    CASE l.period WHEN 'day' THEN ?1 WHEN 'week' THEN ?2 WHEN 'month' THEN ?3 ELSE l.start_day END
    """
  private static let usedMs = """
    (SELECT coalesce(sum(milliseconds), 0) FROM app_usage WHERE bundle_id = l.bundle_id
      AND day BETWEEN \(firstDay) AND min(?1, coalesce(l.end_day, ?1)))
    """

  private func bindPeriod(_ stmt: OpaquePointer, now: Date,
                          calendar: Calendar = Calendar(identifier: .gregorian)) throws {
    var calendar = calendar
    calendar.firstWeekday = 2
    guard let monday = calendar.dateInterval(of: .weekOfYear, for: now)?.start else { throw Failure.invalidData }
    let today = day(now, calendar)
    guard sqlite3_bind_int64(stmt, 1, today) == SQLITE_OK,
      sqlite3_bind_int64(stmt, 2, day(monday, calendar)) == SQLITE_OK,
      sqlite3_bind_int64(stmt, 3, today / 100 * 100 + 1) == SQLITE_OK else { throw Failure.storage }
  }

  func limits(now: Date = Date()) throws -> [[String: Any]] {
    // Each subquery seeks by bundle and date, independently of the visible chart.
    let stmt = try prepare("""
      SELECT l.bundle_id, l.period, l.minutes, l.enabled, l.start_day, l.end_day,
        (SELECT name FROM app_usage WHERE bundle_id = l.bundle_id ORDER BY day DESC LIMIT 1) AS name,
        \(Self.usedMs), l.notify_before, link.area_id, link.plan_id
      FROM app_limits l
      LEFT JOIN app_links link ON link.bundle_id = l.bundle_id
      ORDER BY name COLLATE NOCASE, l.bundle_id
      """)
    defer { sqlite3_finalize(stmt) }
    try bindPeriod(stmt, now: now)
    var rows = [[String: Any]]()
    while true {
      let result = sqlite3_step(stmt)
      if result == SQLITE_DONE { return rows }
      guard result == SQLITE_ROW, let id = sqlite3_column_text(stmt, 0), let period = sqlite3_column_text(stmt, 1),
        let name = sqlite3_column_text(stmt, 6) else { throw Failure.storage }
      var row: [String: Any] = [
        "id": String(cString: id), "name": String(cString: name), "period": String(cString: period),
        "minutes": sqlite3_column_int64(stmt, 2), "enabled": sqlite3_column_int(stmt, 3) != 0,
        "usedMs": sqlite3_column_int64(stmt, 7),
      ]
      if sqlite3_column_type(stmt, 4) != SQLITE_NULL {
        row["start"] = sqlite3_column_int64(stmt, 4)
        row["end"] = sqlite3_column_int64(stmt, 5)
      }
      if sqlite3_column_type(stmt, 8) != SQLITE_NULL {
        row["notifyBefore"] = sqlite3_column_int64(stmt, 8)
      }
      if let area = sqlite3_column_text(stmt, 9) {
        row["areaID"] = String(cString: area)
      }
      if sqlite3_column_type(stmt, 10) != SQLITE_NULL {
        row["planID"] = sqlite3_column_int64(stmt, 10)
      }
      rows.append(row)
    }
  }

  func setLink(bundleID: String, areaID: String?, planID: Int64?) throws {
    guard !bundleID.isEmpty, !bundleID.contains("\0"), areaID != "",
      areaID?.contains("\0") != true, (planID ?? 1) > 0 else { throw Failure.invalidData }
    let clear = areaID == nil && planID == nil
    let stmt = try prepare(clear ? "DELETE FROM app_links WHERE bundle_id = ?" : """
      INSERT INTO app_links(bundle_id, area_id, plan_id) VALUES (?, ?, ?)
      ON CONFLICT(bundle_id) DO UPDATE SET area_id = excluded.area_id, plan_id = excluded.plan_id
      """)
    defer { sqlite3_finalize(stmt) }
    guard sqlite3_bind_text(stmt, 1, bundleID, -1, transient) == SQLITE_OK else { throw Failure.storage }
    if let areaID, sqlite3_bind_text(stmt, 2, areaID, -1, transient) != SQLITE_OK { throw Failure.storage }
    if let planID, sqlite3_bind_int64(stmt, 3, planID) != SQLITE_OK { throw Failure.storage }
    guard sqlite3_step(stmt) == SQLITE_DONE else { throw Failure.storage }
  }

  private func linkedTimers(_ timers: [AppUsageTimer], bundleID: String) throws -> [AppUsageTimer] {
    if timers.isEmpty { return [] }
    let stmt = try prepare("SELECT plan_id FROM app_links WHERE bundle_id = ? AND plan_id IS NOT NULL")
    defer { sqlite3_finalize(stmt) }
    guard sqlite3_bind_text(stmt, 1, bundleID, -1, transient) == SQLITE_OK else { throw Failure.storage }
    let result = sqlite3_step(stmt)
    if result == SQLITE_DONE { return [] }
    guard result == SQLITE_ROW else { throw Failure.storage }
    let planID = sqlite3_column_int64(stmt, 0)
    return timers.filter { $0.planID == planID }.sorted { $0.from < $1.from }
  }

  private struct Threshold {
    let firstDay: Int64
    let remaining: Int64
    let lead: Int64
    let title: String
    let warning: String?
    let reached: String

    // Only a new crossing counts. Reopening or editing an already spent limit stays silent.
    func crossed(by elapsed: Int64) -> Alert? {
      guard remaining > 0 else { return nil }
      if elapsed >= remaining { return Alert(title: title, body: reached) }
      guard let warning, remaining > lead, elapsed >= remaining - lead else { return nil }
      return Alert(title: title, body: warning)
    }
  }

  private func threshold(for bundleID: String, at date: Date, calendar: Calendar) throws -> Threshold? {
    let stmt = try prepare("""
      SELECT \(Self.firstDay), l.minutes * 60000 - \(Self.usedMs), l.notify_before * 60000,
             l.alert_title, l.warning_text, l.reached_text
      FROM app_limits l
      WHERE l.bundle_id = ?4 AND l.enabled = 1 AND l.notify_before IS NOT NULL
        AND (l.period <> 'custom' OR ?1 BETWEEN l.start_day AND l.end_day)
      """)
    defer { sqlite3_finalize(stmt) }
    try bindPeriod(stmt, now: date, calendar: calendar)
    guard sqlite3_bind_text(stmt, 4, bundleID, -1, transient) == SQLITE_OK else { throw Failure.storage }
    let result = sqlite3_step(stmt)
    if result == SQLITE_DONE { return nil }
    guard result == SQLITE_ROW, let title = sqlite3_column_text(stmt, 3),
      let reached = sqlite3_column_text(stmt, 5) else { throw Failure.storage }
    return Threshold(
      firstDay: sqlite3_column_int64(stmt, 0), remaining: sqlite3_column_int64(stmt, 1),
      lead: sqlite3_column_int64(stmt, 2), title: String(cString: title),
      warning: sqlite3_column_text(stmt, 4).map { String(cString: $0) }, reached: String(cString: reached))
  }

  @discardableResult
  func add(bundleID: String, name: String, from start: Date, to end: Date,
           timers: [AppUsageTimer] = [], calendar: Calendar = Calendar(identifier: .gregorian)) throws -> Alert? {
    guard start < end else { return nil }
    guard !bundleID.isEmpty, !name.isEmpty, !bundleID.contains("\0"), !name.contains("\0")
    else { throw Failure.invalidData }
    let stmt = try prepare("""
      INSERT INTO app_usage(day, bundle_id, name, milliseconds) VALUES (?, ?, ?, ?)
      ON CONFLICT(day, bundle_id) DO UPDATE SET
        name = excluded.name, milliseconds = milliseconds + excluded.milliseconds
      """)
    defer { sqlite3_finalize(stmt) }
    guard sqlite3_bind_text(stmt, 2, bundleID, -1, transient) == SQLITE_OK,
      sqlite3_bind_text(stmt, 3, name, -1, transient) == SQLITE_OK,
      sqlite3_exec(db, "BEGIN IMMEDIATE", nil, nil, nil) == SQLITE_OK
    else { throw Failure.storage }
    defer {
      if sqlite3_get_autocommit(db) == 0 { sqlite3_exec(db, "ROLLBACK", nil, nil, nil) }
    }
    let active = try linkedTimers(timers, bundleID: bundleID)
    let threshold = try threshold(for: bundleID, at: end, calendar: calendar)
    var elapsed: Int64 = 0
    var task: OpaquePointer?
    defer { sqlite3_finalize(task) }
    if let timer = active.first {
      task = try prepare("""
        INSERT INTO app_task_usage(day, bundle_id, plan_id, milliseconds) VALUES (?, ?, ?, ?)
        ON CONFLICT(day, bundle_id, plan_id) DO UPDATE SET
          milliseconds = milliseconds + excluded.milliseconds
        """)
      guard sqlite3_bind_text(task, 2, bundleID, -1, transient) == SQLITE_OK,
        sqlite3_bind_int64(task, 3, timer.planID) == SQLITE_OK else { throw Failure.storage }
    }
    var cursor = start
    while cursor < end {
      guard let midnight = calendar.dateInterval(of: .day, for: cursor)?.end, midnight > cursor
      else { throw Failure.invalidData }
      let limit = min(end, midnight)
      let from = Int64((cursor.timeIntervalSince1970 * 1000).rounded())
      let to = Int64((limit.timeIntervalSince1970 * 1000).rounded())
      let key = day(cursor, calendar)
      func increment(_ stmt: OpaquePointer, by milliseconds: Int64) throws {
        guard milliseconds > 0 else { return }
        guard sqlite3_bind_int64(stmt, 1, key) == SQLITE_OK,
          sqlite3_bind_int64(stmt, 4, milliseconds) == SQLITE_OK, sqlite3_step(stmt) == SQLITE_DONE,
          sqlite3_reset(stmt) == SQLITE_OK
        else { throw Failure.storage }
      }
      try increment(stmt, by: to - from)
      if let threshold, key >= threshold.firstDay { elapsed += to - from }
      if let task {
        // A task and several of its subtasks may be running simultaneously.
        var coveredUntil = from
        var matched: Int64 = 0
        for timer in active {
          let begin = max(coveredUntil, timer.from)
          let finish = min(to, timer.to)
          guard finish > begin else { continue }
          matched += finish - begin
          coveredUntil = finish
        }
        try increment(task, by: matched)
      }
      cursor = limit
    }
    guard sqlite3_exec(db, "COMMIT", nil, nil, nil) == SQLITE_OK else { throw Failure.storage }
    return threshold?.crossed(by: elapsed)
  }

  func totals(from start: Date, to end: Date) throws -> [[String: Any]] {
    let calendar = Calendar(identifier: .gregorian)
    // Scan in primary-key order so each bundle keeps its latest display name.
    let stmt = try prepare("""
      SELECT u.bundle_id, u.name, u.milliseconds, u.day, l.area_id, l.plan_id, t.milliseconds
      FROM app_usage u
      LEFT JOIN app_links l ON l.bundle_id = u.bundle_id
      LEFT JOIN app_task_usage t ON t.day = u.day AND t.bundle_id = u.bundle_id AND t.plan_id = l.plan_id
      WHERE u.day >= ? AND u.day < ?
      ORDER BY u.day, u.bundle_id
      """)
    defer { sqlite3_finalize(stmt) }
    guard sqlite3_bind_int64(stmt, 1, day(start, calendar)) == SQLITE_OK,
      sqlite3_bind_int64(stmt, 2, day(end, calendar)) == SQLITE_OK
    else { throw Failure.storage }
    struct Usage {
      let areaID: String?
      let planID: Int64?
      var name = ""
      var elapsed: Int64 = 0
      var days = [String: Int64]()
      var taskDays = [String: Int64]()

      mutating func add(name: String, day: Int64, milliseconds: Int64, matched: Int64) throws {
        guard milliseconds > 0, elapsed <= Int64.max - milliseconds,
          matched >= 0, matched <= milliseconds else { throw Failure.invalidData }
        self.name = name
        elapsed += milliseconds
        let key = String(format: "%08lld", day)
        days[key] = milliseconds
        if matched > 0 { taskDays[key] = matched }
      }
    }
    var apps = [String: Usage]()
    while true {
      let result = sqlite3_step(stmt)
      if result == SQLITE_DONE { break }
      guard result == SQLITE_ROW, let id = sqlite3_column_text(stmt, 0),
        let name = sqlite3_column_text(stmt, 1)
      else { throw Failure.storage }
      try apps[String(cString: id), default: Usage(
        areaID: sqlite3_column_text(stmt, 4).map { String(cString: $0) },
        planID: sqlite3_column_type(stmt, 5) == SQLITE_NULL ? nil : sqlite3_column_int64(stmt, 5)
      )].add(
        name: String(cString: name), day: sqlite3_column_int64(stmt, 3),
        milliseconds: sqlite3_column_int64(stmt, 2), matched: sqlite3_column_int64(stmt, 6))
    }
    return apps.sorted {
      if $0.value.elapsed == $1.value.elapsed { return $0.key < $1.key }
      return $0.value.elapsed > $1.value.elapsed
    }.map { id, usage in
      var row: [String: Any] = [
        "bundleID": id, "name": usage.name, "milliseconds": usage.elapsed, "days": usage.days,
      ]
      row["areaID"] = usage.areaID
      if let planID = usage.planID {
        row["planID"] = planID
        row["taskDays"] = usage.taskDays
      }
      return row
    }
  }
}
