import Foundation
import SQLite3

/// Local calendar-day totals only. No window titles or activity timeline.
final class AppUsageStore {
  private enum Failure: Error { case storage, invalidData }
  private let db: OpaquePointer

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

  func add(bundleID: String, name: String, from start: Date, to end: Date) throws {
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
    let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
    guard sqlite3_bind_text(stmt, 2, bundleID, -1, transient) == SQLITE_OK,
      sqlite3_bind_text(stmt, 3, name, -1, transient) == SQLITE_OK,
      sqlite3_exec(db, "BEGIN IMMEDIATE", nil, nil, nil) == SQLITE_OK
    else { throw Failure.storage }
    defer {
      if sqlite3_get_autocommit(db) == 0 { sqlite3_exec(db, "ROLLBACK", nil, nil, nil) }
    }
    var cursor = start
    while cursor < end {
      guard let midnight = calendar.dateInterval(of: .day, for: cursor)?.end, midnight > cursor
      else { throw Failure.invalidData }
      let limit = min(end, midnight)
      let ms = Int64((limit.timeIntervalSince1970 * 1000).rounded())
        - Int64((cursor.timeIntervalSince1970 * 1000).rounded())
      if ms > 0 {
        guard sqlite3_bind_int64(stmt, 1, day(cursor, calendar)) == SQLITE_OK,
          sqlite3_bind_int64(stmt, 4, ms) == SQLITE_OK, sqlite3_step(stmt) == SQLITE_DONE,
          sqlite3_reset(stmt) == SQLITE_OK
        else { throw Failure.storage }
      }
      cursor = limit
    }
    guard sqlite3_exec(db, "COMMIT", nil, nil, nil) == SQLITE_OK else { throw Failure.storage }
  }

  func totals(from start: Date, to end: Date) throws -> [[String: Any]] {
    let calendar = Calendar(identifier: .gregorian)
    // Scan in primary-key order so each bundle keeps its latest display name.
    let stmt = try prepare("""
      SELECT bundle_id, name, milliseconds, day
      FROM app_usage WHERE day >= ? AND day < ?
      ORDER BY day, bundle_id
      """)
    defer { sqlite3_finalize(stmt) }
    guard sqlite3_bind_int64(stmt, 1, day(start, calendar)) == SQLITE_OK,
      sqlite3_bind_int64(stmt, 2, day(end, calendar)) == SQLITE_OK
    else { throw Failure.storage }
    struct Usage {
      var name = ""
      var elapsed: Int64 = 0
      var days = [String: Int64]()

      mutating func add(name: String, day: Int64, milliseconds: Int64) throws {
        guard milliseconds > 0, elapsed <= Int64.max - milliseconds else { throw Failure.invalidData }
        self.name = name
        elapsed += milliseconds
        days[String(format: "%08lld", day)] = milliseconds
      }
    }
    var apps = [String: Usage]()
    while true {
      let result = sqlite3_step(stmt)
      if result == SQLITE_DONE { break }
      guard result == SQLITE_ROW, let id = sqlite3_column_text(stmt, 0),
        let name = sqlite3_column_text(stmt, 1)
      else { throw Failure.storage }
      try apps[String(cString: id), default: Usage()].add(
        name: String(cString: name), day: sqlite3_column_int64(stmt, 3),
        milliseconds: sqlite3_column_int64(stmt, 2))
    }
    return apps.sorted {
      if $0.value.elapsed == $1.value.elapsed { return $0.key < $1.key }
      return $0.value.elapsed > $1.value.elapsed
    }.map { id, usage in
      ["bundleID": id, "name": usage.name, "milliseconds": usage.elapsed, "days": usage.days]
    }
  }
}
