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
      ) WITHOUT ROWID
      """
    guard sqlite3_exec(connection, schema, nil, nil, nil) == SQLITE_OK else {
      sqlite3_close(connection)
      throw Failure.storage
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

  func add(bundleID: String, name: String, from start: Date, to end: Date,
           timers: [AppUsageTimer] = []) throws {
    guard start < end else { return }
    guard !bundleID.isEmpty, !name.isEmpty, !bundleID.contains("\0"), !name.contains("\0")
    else { throw Failure.invalidData }
    let calendar = Calendar(identifier: .gregorian)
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
