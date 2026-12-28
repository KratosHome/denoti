import CommonCrypto
import CryptoKit
import Foundation
import SQLite3

@main
struct BackupTests {
  private static let passphrase = "Надійна тестова фраза 🐝"

  private static func expectFailure<T>(_ reason: DenotiBackupError, _ operation: () throws -> T)
    throws
  {
    do {
      _ = try operation()
      fatalError("Expected failure")
    } catch let error as DenotiBackupError {
      precondition(error == reason, "Expected \(reason), got \(error)")
    }
  }

  // Read the format independently so a successful verify can't conceal an empty snapshot.
  private static func decrypt(_ archive: Data) throws -> Data {
    let signature = Data("Denoti\u{1}".utf8)
    precondition(archive.starts(with: signature))
    let header = archive.prefix(signature.count + 16)
    var bytes = [UInt8](repeating: 0, count: 32)
    let result = CCKeyDerivationPBKDF(
      CCPBKDFAlgorithm(kCCPBKDF2), passphrase, passphrase.utf8.count,
      Array(header.suffix(16)), 16, CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
      600_000, &bytes, 32)
    precondition(result == kCCSuccess)
    let box = try AES.GCM.SealedBox(combined: archive.dropFirst(header.count))
    return try AES.GCM.open(box, using: SymmetricKey(data: bytes), authenticating: header)
  }

  private static func stamp(_ backup: DenotiBackup) throws -> Int64 {
    guard let date = try backup.lastModified() else { fatalError("Missing backup") }
    return Int64(date.timeIntervalSince1970 * 1000)
  }

  private static func checkExport(_ backup: DenotiBackup, archive: Data, created: Date) throws
    -> DenotiBackupExport
  {
    let files = FileManager.default
    let root = backup.directory
    let source = root.appendingPathComponent("Backups/Journal.denoti")
    let expected = try stamp(backup)
    try expectFailure(.stale) { try backup.export(expected: expected - 1) }
    let first = try backup.export(expected: expected)
    let repeatExport = try backup.export(expected: expected)
    let format = DateFormatter()
    format.locale = Locale(identifier: "en_US_POSIX")
    format.dateFormat = "yyyy-MM-dd-HHmmss"
    precondition(first.name.hasPrefix("Denoti-\(format.string(from: created))-"))
    precondition(first.name.hasSuffix(".denoti") && first.name != repeatExport.name)
    precondition(first.data == archive && repeatExport.data == archive)

    // Files is given an isolated copy until it returns or cancels the picker.
    let staged = try first.stage()
    let other = try first.stage()
    defer { try? files.removeItem(at: other.deletingLastPathComponent()) }
    precondition(staged != other && staged.lastPathComponent == first.name)
    let parent = staged.deletingLastPathComponent()
    let folderPermissions = try files.attributesOfItem(atPath: parent.path)[.posixPermissions] as? Int
    let filePermissions = try files.attributesOfItem(atPath: staged.path)[.posixPermissions] as? Int
    precondition(folderPermissions == 0o700 && filePermissions == 0o600)
    try files.removeItem(at: parent)
    let otherBytes = try Data(contentsOf: other)
    precondition(otherBytes == archive && !files.fileExists(atPath: parent.path))

    let destination = root.appendingPathComponent(first.name)
    try first.write(to: destination)
    try repeatExport.write(to: root.appendingPathComponent(repeatExport.name))
    let exported = try Data(contentsOf: destination)
    let restored = try decrypt(exported)
    precondition(exported == archive && restored.range(of: Data("synthetic voice marker".utf8)) != nil)
    let link = root.appendingPathComponent("linked.denoti")
    try files.createSymbolicLink(at: link, withDestinationURL: source)
    let alias = root.appendingPathComponent("alias")
    try files.createSymbolicLink(at: alias, withDestinationURL: source.deletingLastPathComponent())
    for invalid in [
      source, link, alias.appendingPathComponent("Journal.denoti"),
      root.appendingPathComponent("denoti.sqlite"), root.appendingPathComponent("no-extension"),
      URL(string: "https://example.invalid/Journal.denoti")!,
    ] {
      try expectFailure(.unavailable) { try first.write(to: invalid) }
    }
    let unchanged = try backup.lastModified()
    precondition(unchanged == created)
    return first
  }

  static func main() throws {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try files.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try? files.removeItem(at: root) }

    let journal = root.appendingPathComponent("denoti.sqlite")
    let folder = root.appendingPathComponent("Backups")
    let file = folder.appendingPathComponent("Journal.denoti")
    let backup = DenotiBackup(directory: root)
    let initial = try backup.lastModified()
    precondition(initial == nil)
    try expectFailure(.stale) { try backup.export(expected: 123) }
    try expectFailure(.unavailable) { try backup.create(password: passphrase) }
    precondition(!files.fileExists(atPath: journal.path))

    var db: OpaquePointer?
    precondition(sqlite3_open(journal.path, &db) == SQLITE_OK)
    defer { sqlite3_close(db) }
    func exec(_ sql: String) {
      precondition(sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK)
    }
    exec("""
      PRAGMA page_size=8192;
      PRAGMA journal_mode=WAL;
      PRAGMA user_version=16;
      CREATE TABLE preferences(id INTEGER PRIMARY KEY, protection_required INTEGER);
      INSERT INTO preferences VALUES(1,1);
      CREATE TABLE entries(day TEXT PRIMARY KEY, note TEXT);
      CREATE TABLE attachments(id TEXT PRIMARY KEY, day TEXT REFERENCES entries(day));
      CREATE TABLE attachment_bytes(id TEXT PRIMARY KEY REFERENCES attachments(id), payload BLOB);
      INSERT INTO entries VALUES ('2026-12-20', 'synthetic journal marker');
      INSERT INTO attachments VALUES ('recording', '2026-12-20');
      INSERT INTO attachment_bytes VALUES ('recording', CAST('synthetic voice marker' AS BLOB));
      """)
    for table in [
      "areas", "area_entries", "tracker_settings", "tracking", "periods", "plans",
      "plan_schedules", "plan_days", "notification_sounds", "sound_settings", "reminders",
      "alarms", "day_drafts", "journal_reminder", "goals", "goal_versions", "goal_rewards",
      "notes", "note_days", "note_areas", "note_tasks", "plan_subtasks", "work_timers",
    ] {
      exec("CREATE TABLE \(table)(id INTEGER PRIMARY KEY)")
    }

    try expectFailure(.invalidPassword) { try backup.create(password: "short") }
    try expectFailure(.invalidPassword) { try backup.create(password: "     short     ") }
    try expectFailure(.invalidPassword) {
      try backup.create(password: String(repeating: "я", count: 513))
    }
    exec("BEGIN; INSERT INTO entries VALUES ('2026-12-21', 'pending write')")
    let before = try Data(contentsOf: journal)
    let created = try backup.create(password: passphrase)
    let modified = try backup.lastModified()
    let verified = try backup.verify(password: passphrase.decomposedStringWithCanonicalMapping)
    let after = try Data(contentsOf: journal)
    precondition(created == modified && created == verified && before == after)
    let archive = try Data(contentsOf: file)
    let first = try checkExport(backup, archive: archive, created: created)
    let restored = try decrypt(archive)
    for marker in ["SQLite format 3", "synthetic journal marker", "synthetic voice marker"] {
      precondition(archive.range(of: Data(marker.utf8)) == nil)
      precondition(restored.range(of: Data(marker.utf8)) != nil)
    }
    precondition(archive.range(of: Data(passphrase.utf8)) == nil)
    precondition(restored.range(of: Data("pending write".utf8)) == nil)
    let values = try folder.resourceValues(forKeys: [.isExcludedFromBackupKey])
    // macOS can report false inside temporary directories despite setting the Time Machine marker.
    let marker = getxattr(folder.path, "com.apple.metadata:com_apple_backup_excludeItem", nil, 0, 0, 0)
    precondition(values.isExcludedFromBackup == true || marker > 0)
    exec("ROLLBACK")
    try expectFailure(.invalidBackup) { try backup.verify(password: "unrelated password") }
    for index in [0, 8, archive.count / 2, archive.count - 1] {
      var changed = archive
      changed[index] ^= 1
      try changed.write(to: file)
      try expectFailure(.invalidBackup) { try backup.verify(password: passphrase) }
      if index == 0 {
        try expectFailure(.invalidBackup) { try backup.export(expected: stamp(backup)) }
      }
    }
    try archive.prefix(20).write(to: file)
    try expectFailure(.invalidBackup) { try backup.verify(password: passphrase) }
    try expectFailure(.invalidBackup) { try backup.export(expected: stamp(backup)) }
    try files.removeItem(at: file)
    try files.createSymbolicLink(at: file, withDestinationURL: root.appendingPathComponent(first.name))
    try expectFailure(.unavailable) { try backup.export(expected: Int64(created.timeIntervalSince1970 * 1000)) }
    try files.removeItem(at: file)
    try archive.write(to: file)

    // A broken source must never overwrite a usable copy.
    exec("PRAGMA user_version=17")
    try expectFailure(.unavailable) { try backup.create(password: passphrase) }
    exec("PRAGMA user_version=16; DELETE FROM entries")
    try expectFailure(.unavailable) { try backup.create(password: passphrase) }
    exec("INSERT INTO entries VALUES ('2026-12-20','ok'); DELETE FROM attachment_bytes")
    try expectFailure(.unavailable) { try backup.create(password: passphrase) }
    let preserved = try Data(contentsOf: file)
    precondition(archive == preserved)
    _ = try backup.verify(password: passphrase)

    exec("DELETE FROM attachments; PRAGMA journal_mode=DELETE")
    let pending = folder.appendingPathComponent(".Journal.denoti.pending")
    try Data("interrupted".utf8).write(to: pending)
    _ = try backup.create(password: passphrase)
    let second = try Data(contentsOf: file)
    let contents = try files.contentsOfDirectory(atPath: folder.path)
    precondition(contents == [file.lastPathComponent])
    precondition(second.prefix(23) != archive.prefix(23))
    try expectFailure(.stale) { try backup.export(expected: Int64(created.timeIntervalSince1970 * 1000)) }
    let saved = root.appendingPathComponent(first.name)
    let old = try Data(contentsOf: saved)
    precondition(old == archive)
    try expectFailure(.unavailable) { try first.write(to: file) }
    exec("CREATE TABLE extra(payload BLOB); INSERT INTO extra VALUES (zeroblob(67108864))")
    try expectFailure(.tooLarge) { try backup.create(password: passphrase) }
    let protected = try Data(contentsOf: file)
    precondition(protected == second)
    try files.moveItem(at: journal, to: root.appendingPathComponent("old.sqlite"))
    _ = try backup.verify(password: passphrase)
    let current = try backup.export(expected: stamp(backup))
    precondition(current.data == second)
    try first.write(to: root.appendingPathComponent("delayed.denoti"))
    let delayed = try Data(contentsOf: root.appendingPathComponent("delayed.denoti"))
    precondition(delayed == archive)
    precondition(!files.fileExists(atPath: journal.path))
    let oversized = try FileHandle(forWritingTo: file)
    try oversized.truncate(atOffset: 67_109_000)
    try oversized.close()
    try expectFailure(.tooLarge) { try backup.verify(password: passphrase) }
    try expectFailure(.tooLarge) { try backup.export(expected: stamp(backup)) }
    print("Denoti encrypted backup checks passed")
  }
}
