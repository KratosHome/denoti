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

  private static func testKey(_ header: Data) -> SymmetricKey {
    var bytes = [UInt8](repeating: 0, count: 32)
    let result = CCKeyDerivationPBKDF(
      CCPBKDFAlgorithm(kCCPBKDF2), passphrase, passphrase.utf8.count,
      Array(header.suffix(16)), 16, CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
      600_000, &bytes, 32)
    precondition(result == kCCSuccess)
    return SymmetricKey(data: bytes)
  }

  // Read the format independently so a successful verify can't conceal an empty snapshot.
  private static func decrypt(_ archive: Data) throws -> Data {
    let signature = Data("Denoti\u{1}".utf8)
    precondition(archive.starts(with: signature))
    let header = archive.prefix(signature.count + 16)
    let box = try AES.GCM.SealedBox(combined: archive.dropFirst(header.count))
    return try AES.GCM.open(box, using: testKey(header), authenticating: header)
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

  private typealias EarlierBackups = (
    uncolored: DenotiBackupImport, unranked: DenotiBackupImport, legacy: DenotiBackupImport
  )

  private static func checkImport(_ root: URL, archive: Data, image: Data) throws
    -> EarlierBackups
  {
    let files = FileManager.default
    let url = root.appendingPathComponent("renamed.DENOTI")
    let modified = Date(timeIntervalSince1970: 1_700_000_000)
    try archive.write(to: url)
    try files.setAttributes([.modificationDate: modified], ofItemAtPath: url.path)
    let selection = try DenotiBackupImport(reading: url)
    precondition(selection.modified == modified)
    try expectFailure(.invalidPassword) { try selection.preview(password: "short") }
    try expectFailure(.invalidBackup) { try selection.preview(password: "wrong password") }
    let untouched = try Data(contentsOf: url)
    precondition(untouched == archive)

    // The provider can replace or remove a document after the picker returns.
    try files.removeItem(at: url)
    let preview = try selection.preview(password: passphrase.decomposedStringWithCanonicalMapping)
    precondition(preview.entries == 1 && preview.attachments == 2)
    try expectFailure(.unavailable) { try DenotiBackupImport(reading: url) }
    try expectFailure(.unavailable) {
      try DenotiBackupImport(reading: root.appendingPathComponent("linked.denoti"))
    }
    try expectFailure(.invalidBackup) {
      try DenotiBackupImport(reading: root.appendingPathComponent("denoti.sqlite"))
    }
    try files.createDirectory(at: url, withIntermediateDirectories: false)
    try expectFailure(.unavailable) { try DenotiBackupImport(reading: url) }
    try files.removeItem(at: url)
    try archive.prefix(20).write(to: url)
    try expectFailure(.invalidBackup) { try DenotiBackupImport(reading: url) }
    var changed = archive
    changed[6] = 2
    try changed.write(to: url)
    try expectFailure(.incompatible) { try DenotiBackupImport(reading: url) }
    changed = archive
    changed[changed.count - 1] ^= 1
    try changed.write(to: url)
    try expectFailure(.invalidBackup) {
      try DenotiBackupImport(reading: url).preview(password: passphrase)
    }

    // A valid password and authentication tag do not imply a compatible journal.
    let header = archive.prefix(23)
    let key = testKey(header)
    func checkImage(_ bytes: Data, _ reason: DenotiBackupError) throws {
      let box = try AES.GCM.seal(bytes, using: key, authenticating: header)
      try (header + box.combined!).write(to: url)
      try expectFailure(reason) {
        try DenotiBackupImport(reading: url).preview(password: passphrase)
      }
    }
    var newer = image
    newer[63] = 17  // SQLite user_version, big-endian
    try checkImage(newer, .incompatible)
    try checkImage(Data(count: image.count), .invalidBackup)

    func modifiedImage(_ sql: String) -> Data {
      var data = image
      data.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) in
        var db: OpaquePointer?
        precondition(sqlite3_open(":memory:", &db) == SQLITE_OK)
        defer { sqlite3_close(db) }
        let size = Int64(buffer.count)
        let start = buffer.bindMemory(to: UInt8.self).baseAddress
        precondition(sqlite3_deserialize(db, "main", start, size, size, 0) == SQLITE_OK)
        precondition(sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK)
      }
      return data
    }
    try checkImage(modifiedImage("DELETE FROM attachment_bytes"), .invalidBackup)
    try checkImage(modifiedImage("DELETE FROM tracker_settings"), .invalidBackup)
    try checkImage(modifiedImage("UPDATE areas SET fields='[invalid'"), .invalidBackup)
    try checkImage(modifiedImage("UPDATE area_entries SET answers='[{}]'"), .invalidBackup)
    try checkImage(modifiedImage("UPDATE day_drafts SET areas='[]'"), .invalidBackup)
    try checkImage(modifiedImage("CREATE VIEW unexpected AS SELECT * FROM entries"), .incompatible)
    try checkImage(modifiedImage("ALTER TABLE notes ADD COLUMN unexpected AS (id + 1)"), .incompatible)
    func earlier(_ sql: String) throws -> DenotiBackupImport {
      let box = try AES.GCM.seal(modifiedImage(sql), using: key, authenticating: header)
      try (header + box.combined!).write(to: url)
      return try DenotiBackupImport(reading: url)
    }
    let uncolored = "DROP TABLE note_folder_colors"
    let unranked = uncolored + "; DROP TABLE note_folder_order"
    return try (earlier(uncolored), earlier(unranked),
      earlier(unranked + "; DROP TABLE note_filings; DROP TABLE note_folders; DROP TABLE note_sort"))
  }

  private static func checkReplacement(_ backup: DenotiBackup, _ selection: DenotiBackupImport,
    _ earlier: EarlierBackups,
    _ db: OpaquePointer?, _ exec: (String) -> Void) throws
  {
    func expect(_ condition: String) {
      var query: OpaquePointer?
      precondition(sqlite3_prepare_v2(db, "SELECT (\(condition))", -1, &query, nil) == SQLITE_OK)
      defer { sqlite3_finalize(query) }
      precondition(sqlite3_step(query) == SQLITE_ROW && sqlite3_column_int(query, 0) == 1, condition)
    }

    // A second, newer journal already has its own local consent, protection and unsent work.
    exec("""
      UPDATE entries SET note='local';
      UPDATE preferences SET protection_required=0;
      DELETE FROM sync_screen_packets;
      DELETE FROM sync_pending;
      INSERT INTO sync_pending(sequence) VALUES (2);
      UPDATE sync_category_settings SET enabled=0;
      UPDATE sync_schema SET version=5;
      UPDATE note_sort SET mode='name';
      DELETE FROM note_folder_colors;
      DELETE FROM note_folder_order;
      DELETE FROM note_filings;
      DELETE FROM note_folders;
      DELETE FROM notes;
      INSERT INTO notes VALUES (15);
      DROP TRIGGER archive_only;
      DELETE FROM alarms;
      INSERT INTO alarms VALUES (42, 'system', 0);
      CREATE TABLE alarm_cancellations(alarm_id INTEGER PRIMARY KEY);
      CREATE TRIGGER alarm_reset_on_delete AFTER DELETE ON alarms BEGIN
        INSERT INTO alarm_cancellations VALUES(OLD.id) ON CONFLICT(alarm_id) DO NOTHING;
      END;
      UPDATE alarm_routes SET alarm_id=42;
      DELETE FROM notification_sounds WHERE id='external';
      INSERT INTO notification_sounds VALUES ('local');
      DELETE FROM area_closures;
      CREATE TABLE plan_colors(plan_id INTEGER PRIMARY KEY);
      INSERT INTO plan_colors VALUES(1);
      CREATE TRIGGER reject_restore BEFORE INSERT ON attachment_bytes
        BEGIN SELECT RAISE(ABORT, 'test rollback'); END;
      """)
    try expectFailure(.invalidPassword) { try selection.restore(password: "not the password", into: backup) }
    for mode in ["WAL", "DELETE"] {
      exec("PRAGMA journal_mode=\(mode)")
      try expectFailure(.unavailable) { try selection.restore(password: passphrase, into: backup) }
      expect("(SELECT note FROM entries)='local'")
      expect("(SELECT generation FROM local_journal_generation)='device-only-generation-marker'")
      expect("(SELECT sequence FROM sync_pending)=2")
      expect("(SELECT count(*) FROM sync_screen_local)=1")
      expect("(SELECT count(*) FROM sync_screen_routes)=1")
      expect("(SELECT count(*) FROM sync_consent)=1")
      expect("(SELECT count(*) FROM attachment_bytes)=2")
      expect("(SELECT id FROM notes)=15")
      expect("(SELECT id FROM alarms)=42")
      expect("(SELECT count(*) FROM alarm_cancellations)=0")
      expect("(SELECT count(*) FROM sqlite_master WHERE name='journal_restore_policy')=0")
    }
    exec("DROP TRIGGER reject_restore")
    try selection.restore(password: passphrase, into: backup)
    expect("(SELECT note FROM entries)='synthetic journal marker'")
    expect("(SELECT count(*) FROM local_journal_generation)=0")
    expect("(SELECT count(*) FROM health_days)=0")
    expect("(SELECT count(*) FROM health_workouts)=0")
    expect("(SELECT count(*) FROM health_import_settings)=0")
    expect("(SELECT id FROM notes)=14")
    expect("(SELECT count(*) FROM note_folders)=2")
    expect("(SELECT name FROM note_folders WHERE parent_id='root')='Project'")
    expect("(SELECT position FROM note_folder_order WHERE folder_id='child')=0")
    expect("(SELECT color FROM note_folder_colors WHERE folder_id='child')=3")
    expect("(SELECT count(*) FROM note_folder_colors WHERE folder_id='root' AND color IS NULL)=1")
    expect("(SELECT folder_id FROM note_filings WHERE note_id=14 AND position=2 AND order_key='67a4a05c-70e7-4ea7-8aba-4427c7900cd0')='child'")
    expect("(SELECT count(*) FROM sync_consent)=0")
    expect("(SELECT count(*) FROM sync_pending)=0")
    expect("(SELECT count(*) FROM sync_screen_local)=0")
    expect("(SELECT count(*) FROM sync_screen_routes)=0")
    expect("(SELECT count(*) FROM sync_screen_packets)=0")
    expect("(SELECT enabled FROM sync_category_settings)=0")
    expect("(SELECT version FROM sync_schema)=5")
    expect("(SELECT id FROM journal_restore_policy)=1")
    expect("(SELECT count(*) FROM sqlite_master WHERE name='archive_only')=0")
    expect("(SELECT alarm_id FROM alarm_cancellations)=42")
    expect("(SELECT count(*) FROM alarm_routes)=0")
    expect("(SELECT count(*) FROM alarms WHERE id=10 AND paused=1 AND sound IS NULL)=1")
    expect("(SELECT seq FROM sqlite_sequence WHERE name='alarms')=42")
    expect("(SELECT sound FROM work_timers)='system'")
    expect("(SELECT count(*) FROM notification_sounds WHERE id='local')=1")
    expect("(SELECT count(*) FROM notification_sounds WHERE id='external')=0")
    expect("(SELECT count(*) FROM plan_colors)=0")
    expect("(SELECT area_id FROM area_closures)='sport'")
    expect("(SELECT count(*) FROM attachment_bytes)=2")
    expect("(SELECT CAST(payload AS TEXT) FROM attachment_bytes WHERE id='recording')='synthetic voice marker'")
    expect("(SELECT protection_required FROM preferences)=0")
    expect("(SELECT mode FROM note_sort)='name'")
    // +90 retains folder ranks and has no explicit colors.
    try earlier.uncolored.restore(password: passphrase, into: backup)
    expect("(SELECT count(*) FROM note_folder_colors)=0")
    expect("(SELECT position FROM note_folder_order WHERE folder_id='child')=0")
    // +88 has folders and note positions, but no sibling ranks.
    try earlier.unranked.restore(password: passphrase, into: backup)
    expect("(SELECT count(*) FROM note_folder_order)=0")
    expect("(SELECT name FROM note_folders WHERE parent_id='root')='Project'")
    expect("(SELECT folder_id FROM note_filings WHERE note_id=14 AND position=2)='child'")
    // A v16 archive from before folders cannot leave obsolete memberships
    // or replace this installation's current display preferences.
    try earlier.legacy.restore(password: passphrase, into: backup)
    expect("(SELECT id FROM notes)=14")
    expect("(SELECT count(*) FROM note_folders)=0")
    expect("(SELECT count(*) FROM note_filings)=0")
    expect("(SELECT mode FROM note_sort)='name'")
    exec("UPDATE preferences SET protection_required=1; INSERT INTO sync_consent VALUES(1)")
  }

  private static func checkFolder(_ root: URL, versions: [DenotiBackupExport]) throws {
    let files = FileManager.default
    let folder = root.appendingPathComponent("Additional", isDirectory: true)
    try files.createDirectory(at: folder, withIntermediateDirectories: false)
    let other = folder.appendingPathComponent("Private.denoti")
    try Data("unrelated".utf8).write(to: other)
    try expectFailure(.unavailable) { try DenotiBackupDestination(selecting: other) }
    let choice = try DenotiBackupDestination(selecting: folder)
    precondition(choice.name == "Additional")
    // Recreate the persisted 29.5.4 selection and its single verified file.
    let target = folder.appendingPathComponent("Denoti-Automatic-\(choice.id.uuidString).denoti")
    try versions[0].data.write(to: target)
    let encoder = PropertyListEncoder(), decoder = PropertyListDecoder()
    var legacy = try PropertyListSerialization.propertyList(
      from: encoder.encode(choice), format: nil) as! [String: Any]
    legacy["fingerprint"] = Data(SHA256.hash(data: versions[0].data))
    legacy.removeValue(forKey: "history")
    let persisted = try PropertyListSerialization.data(fromPropertyList: legacy, format: .binary, options: 0)
    var reopened = try decoder.decode(DenotiBackupDestination.self, from: persisted)
    var secondDevice = try DenotiBackupDestination(selecting: folder)
    try secondDevice.save(versions[0]) { true }
    let peer = folder.appendingPathComponent("Denoti-Automatic-\(secondDevice.id.uuidString).denoti")
    func ownFiles() throws -> [URL] {
      try files.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil).filter {
        $0.lastPathComponent != other.lastPathComponent && $0.lastPathComponent != peer.lastPathComponent
      }
    }
    func checkFiles(through index: Int) throws {
      let own = try ownFiles()
      let expected = versions[...index].suffix(7).map(\.data)
      let actual = try own.map { try Data(contentsOf: $0) }
      precondition(own.count == expected.count && Set(actual) == Set(expected),
                   "Backup \(index + 1): expected \(expected.count) versions, found \(own.count)")
      let untouched = try Data(contentsOf: other), shared = try Data(contentsOf: peer)
      precondition(untouched == Data("unrelated".utf8) && shared == versions[0].data)
    }
    try checkFiles(through: 0)
    for (index, version) in versions.enumerated().dropFirst() {
      if index == 7 {
        // Cancel after staging. An unrelated replacement or a link at the
        // oldest path must also prevent rotation without losing any file.
        var checks = 0
        try expectFailure(.unavailable) {
          try reopened.save(version) {
            checks += 1
            return checks == 1
          }
        }
        try checkFiles(through: 6)
        checks = 0
        try expectFailure(.unavailable) {
          try reopened.save(version) {
            checks += 1
            if checks == 2 { try? versions[1].data.write(to: target, options: .atomic) }
            return true
          }
        }
        try expectFailure(.unavailable) { try reopened.save(version) { true } }
        let preserved = try Data(contentsOf: target)
        precondition(preserved == versions[1].data)
        try files.removeItem(at: target)
        try files.createSymbolicLink(at: target, withDestinationURL: other)
        try expectFailure(.unavailable) { try reopened.save(version) { true } }
        try files.removeItem(at: target)
        try versions[0].data.write(to: target)
        try checkFiles(through: 6)
      }
      let before = try encoder.encode(reopened)
      try reopened.save(version) { true }
      // Retry both before and after the updated metadata has been persisted.
      reopened = try decoder.decode(DenotiBackupDestination.self, from: before)
      try reopened.save(version) { true }
      reopened = try decoder.decode(DenotiBackupDestination.self, from: encoder.encode(reopened))
      try reopened.save(version) { true }
      try checkFiles(through: index)
    }
    for url in try ownFiles() {
      let preview = try DenotiBackupImport(reading: url).preview(password: passphrase)
      precondition(preview.entries == 2 && preview.attachments == 2)
    }
  }

  private static func checkAutomatic(_ backup: DenotiBackup, session: DenotiBackup.Session,
    manual: Data, exec: (String) -> Void) throws
  {
    let files = FileManager.default
    let folder = backup.directory.appendingPathComponent("Backups")
    let file = folder.appendingPathComponent("Automatic.denoti")
    let pending = folder.appendingPathComponent(".Automatic.denoti.pending")
    let original = folder.appendingPathComponent("Journal.denoti")
    let missing = try backup.lastAutomaticModified()
    precondition(missing == nil)
    try expectFailure(.stale) { try backup.exportAutomatic(expected: 123) }
    let record = session.keychainData
    precondition(record.count == 65 && record.range(of: Data(passphrase.utf8)) == nil)
    let reopened = DenotiBackup(directory: backup.directory)
    for malformed in [Data(), record.dropLast(), record + Data([0])] {
      try expectFailure(.stale) { try reopened.resumeSession(from: malformed) }
    }
    for index in [0, 1, record.count - 1] {
      var corrupted = record
      corrupted[index] ^= 1
      try expectFailure(.stale) { try reopened.resumeSession(from: corrupted) }
    }
    let resumed = try reopened.resumeSession(from: record)
    precondition(resumed.keychainData == record)
    try Data("interrupted".utf8).write(to: pending)
    let initialDate = try reopened.createAutomatic(session: resumed) { true }
    let initial = try reopened.exportAutomatic(expected: Int64(initialDate.timeIntervalSince1970 * 1000))
    let first = try Data(contentsOf: file)
    precondition(!files.fileExists(atPath: pending.path))
    exec("INSERT INTO entries VALUES ('2026-12-21', 5, 'new automatic marker')")
    let next = try backup.verifySession(password: passphrase)
    let verified = try reopened.resumeSession(from: next.session.keychainData)
    let date = try reopened.createAutomatic(session: verified) { true }
    let modified = try backup.lastAutomaticModified()
    precondition(date == modified)
    let stamp = Int64(date.timeIntervalSince1970 * 1000)
    try expectFailure(.stale) { try backup.exportAutomatic(expected: stamp - 1) }
    let exported = try backup.exportAutomatic(expected: stamp)
    let marker = Data("new automatic marker".utf8)
    let image = try decrypt(exported.data)
    precondition(exported.data.range(of: marker) == nil && image.range(of: marker) != nil)
    precondition(first[23..<35] != exported.data[23..<35])
    let saved = backup.directory.appendingPathComponent(exported.name)
    try exported.write(to: saved)
    let preview = try DenotiBackupImport(reading: saved).preview(password: passphrase)
    precondition(preview.entries == 2 && preview.attachments == 2)
    exec("DELETE FROM entries WHERE day='2026-12-21'")
    try expectFailure(.stale) { try backup.createAutomatic(session: session) { false } }
    exec("PRAGMA user_version=17")
    try expectFailure(.unavailable) { try backup.createAutomatic(session: session) { true } }
    exec("PRAGMA user_version=16")
    let preserved = try Data(contentsOf: original)
    precondition(preserved == manual)
    try first.write(to: original)
    try expectFailure(.stale) { try reopened.resumeSession(from: record) }
    try expectFailure(.stale) { try backup.createAutomatic(session: session) { true } }
    try files.removeItem(at: original)
    try expectFailure(.stale) { try reopened.resumeSession(from: record) }
    try manual.write(to: original)
    let previous = try Data(contentsOf: file)
    precondition(previous == exported.data && !files.fileExists(atPath: pending.path))
    var versions = [initial, exported]
    for index in 3...16 {
      exec("INSERT OR REPLACE INTO entries VALUES ('2026-12-21', 5, 'Version \(index)')")
      let date = try backup.createAutomatic(session: resumed) { true }
      versions.append(try backup.exportAutomatic(expected: Int64(date.timeIntervalSince1970 * 1000)))
    }
    exec("DELETE FROM entries WHERE day='2026-12-21'")
    try checkFolder(backup.directory, versions: versions)
    try files.removeItem(at: file)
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
      CREATE TABLE local_journal_generation(id INTEGER PRIMARY KEY, generation TEXT NOT NULL);
      INSERT INTO local_journal_generation VALUES (1, 'device-only-generation-marker');
      CREATE TABLE preferences(id INTEGER PRIMARY KEY, protection_required INTEGER);
      INSERT INTO preferences VALUES(1,1);
      CREATE TABLE sync_consent(id INTEGER PRIMARY KEY);
      CREATE TABLE sync_pending(sequence INTEGER PRIMARY KEY, ciphertext BLOB);
      INSERT INTO sync_consent VALUES(1);
      INSERT INTO sync_pending VALUES(1, CAST('screen-packet-marker' AS BLOB));
      CREATE TABLE sync_screen_packets(
        sequence INTEGER PRIMARY KEY REFERENCES sync_pending(sequence) ON DELETE CASCADE
      );
      INSERT INTO sync_screen_packets VALUES(1);
      CREATE TABLE health_days(profile TEXT, summary TEXT);
      INSERT INTO health_days VALUES('local','private-health-marker');
      CREATE TABLE health_workouts(profile TEXT, summary TEXT);
      INSERT INTO health_workouts VALUES('local','private-health-workout');
      CREATE TABLE health_import_settings(profile TEXT);
      INSERT INTO health_import_settings VALUES('private-health-settings');
      CREATE TABLE sync_health_packets(sequence INTEGER PRIMARY KEY);
      INSERT INTO sync_pending VALUES(8, CAST('private-health-packet' AS BLOB));
      INSERT INTO sync_health_packets VALUES(8);
      CREATE TABLE sync_workout_packets(sequence INTEGER PRIMARY KEY);
      INSERT INTO sync_pending VALUES(9, CAST('private-health-workout-packet' AS BLOB));
      INSERT INTO sync_workout_packets VALUES(9);
      CREATE TABLE sync_items(scope TEXT, record_id TEXT, kind TEXT, payload TEXT);
      INSERT INTO sync_items VALUES ('x','1','healthDay','private-health-sync');
      CREATE TABLE sync_jobs(scope TEXT, record_id TEXT, payload TEXT);
      INSERT INTO sync_jobs VALUES('x','1','private-health-job');
      INSERT INTO sync_items VALUES ('x','2','workoutDay','private-health-workout-sync');
      INSERT INTO sync_jobs VALUES('x','2','private-health-workout-job');
      CREATE TABLE sync_parts(bytes TEXT);
      INSERT INTO sync_parts VALUES('private-health-part');
      CREATE TABLE sync_screen_local(scope TEXT PRIMARY KEY, days TEXT) WITHOUT ROWID;
      CREATE TABLE sync_screen_routes(scope TEXT, peer TEXT, days TEXT, PRIMARY KEY(scope,peer)) WITHOUT ROWID;
      CREATE TABLE sync_category_settings(enabled INTEGER);
      CREATE TABLE sync_schema(version INTEGER PRIMARY KEY);
      INSERT INTO sync_category_settings VALUES(1);
      INSERT INTO sync_schema VALUES(4);
      CREATE TABLE notification_sounds(id TEXT PRIMARY KEY);
      INSERT INTO notification_sounds VALUES('system'), ('external');
      CREATE TABLE alarms(id INTEGER PRIMARY KEY AUTOINCREMENT, sound TEXT, paused INTEGER);
      INSERT INTO alarms VALUES (10, 'external', 0);
      CREATE TABLE alarm_routes(alarm_id INTEGER PRIMARY KEY);
      INSERT INTO alarm_routes VALUES (10);
      CREATE TRIGGER archive_only AFTER INSERT ON alarms BEGIN SELECT RAISE(ABORT, 'archive'); END;
      CREATE TABLE work_timers(id INTEGER PRIMARY KEY, sound TEXT NOT NULL);
      INSERT INTO work_timers VALUES (1, 'external');
      CREATE TABLE area_closures(day TEXT, area_id TEXT, PRIMARY KEY(day,area_id)) WITHOUT ROWID;
      INSERT INTO area_closures VALUES ('2026-12-20','sport');
      CREATE TABLE entries(day TEXT PRIMARY KEY, mood INTEGER, note TEXT);
      CREATE TABLE areas(id TEXT PRIMARY KEY, fields TEXT);
      INSERT INTO areas VALUES('sport','[{"id":"a","name":"A","unit":"","kind":"number"}]');
      CREATE TABLE area_entries(id TEXT PRIMARY KEY, answers TEXT);
      INSERT INTO area_entries VALUES('sport','[]');
      CREATE TABLE day_drafts(day TEXT PRIMARY KEY, areas TEXT NOT NULL);
      CREATE TABLE attachments(
        id TEXT PRIMARY KEY, kind TEXT, duration_ms INTEGER,
        saved_day TEXT REFERENCES entries(day), draft_day TEXT REFERENCES day_drafts(day)
      );
      CREATE TABLE attachment_bytes(id TEXT PRIMARY KEY REFERENCES attachments(id), payload BLOB);
      INSERT INTO entries VALUES ('2026-12-20', 3, 'synthetic journal marker');
      INSERT INTO day_drafts VALUES ('2026-12-20',
        '{"sport":{"scale":"faces","note":"","walk":0,"field":"","unit":""}}');
      INSERT INTO attachments VALUES ('recording', 'voice', 1234, '2026-12-20', '2026-12-20');
      INSERT INTO attachments VALUES ('drawing', 'ink', 0, NULL, '2026-12-20');
      INSERT INTO attachment_bytes VALUES ('recording', CAST('synthetic voice marker' AS BLOB));
      INSERT INTO attachment_bytes VALUES ('drawing', CAST('synthetic ink marker' AS BLOB));
      """)
    for table in [
      "tracker_settings", "tracking", "periods", "plans",
      "plan_schedules", "plan_days", "sound_settings", "reminders", "journal_reminder",
      "goals", "goal_versions", "goal_rewards", "notes", "note_days", "note_areas",
      "note_tasks", "plan_subtasks",
    ] {
      exec("CREATE TABLE \(table)(id INTEGER PRIMARY KEY)")
    }
    exec("""
      INSERT INTO tracker_settings VALUES(1);
      CREATE TABLE note_sort(scope TEXT PRIMARY KEY, mode TEXT, ids TEXT);
      INSERT INTO note_sort VALUES ('all','oldest','');
      CREATE TABLE note_folders(id TEXT PRIMARY KEY, name TEXT, parent_id TEXT);
      CREATE TABLE note_folder_order(folder_id TEXT PRIMARY KEY REFERENCES note_folders(id) ON DELETE CASCADE, position INTEGER NOT NULL);
      CREATE TABLE note_folder_colors(folder_id TEXT PRIMARY KEY REFERENCES note_folders(id) ON DELETE CASCADE, color INTEGER CHECK(color BETWEEN 0 AND 3));
      CREATE TABLE note_filings(note_id INTEGER PRIMARY KEY REFERENCES notes(id), folder_id TEXT, position INTEGER, order_key TEXT);
      INSERT INTO notes VALUES(14);
      INSERT INTO note_folders VALUES ('root','Work',NULL),('child','Project','root');
      INSERT INTO note_folder_order VALUES ('child',0);
      INSERT INTO note_folder_colors VALUES ('root',NULL),('child',3);
      INSERT INTO note_filings VALUES(14,'child',2,'67a4a05c-70e7-4ea7-8aba-4427c7900cd0');
      PRAGMA secure_delete=OFF;
      INSERT INTO sync_screen_local VALUES('here',
        hex(zeroblob(10000)) || 'retired-screen-marker' || hex(zeroblob(10000)));
      UPDATE sync_screen_local SET days='{"20261220":12345678}';
      INSERT INTO sync_screen_routes VALUES('here','there','{"20261220":76543210}');
      """)

    try expectFailure(.invalidPassword) { try backup.create(password: "short") }
    try expectFailure(.invalidPassword) { try backup.create(password: "     short     ") }
    try expectFailure(.invalidPassword) {
      try backup.create(password: String(repeating: "я", count: 513))
    }
    exec("BEGIN; INSERT INTO entries VALUES ('2026-12-21', 5, 'pending write')")
    var byteCount: Int64 = 0
    let original = sqlite3_serialize(db, "main", &byteCount, 0)!
    let live = Data(bytes: original, count: Int(byteCount))
    sqlite3_free(original)
    let privateMarkers = ["retired-screen-marker", "screen-packet-marker",
      #"{"20261220":12345678}"#, #"{"20261220":76543210}"#]
    for marker in privateMarkers {
      precondition(live.range(of: Data(marker.utf8)) != nil, marker)
    }
    let before = try Data(contentsOf: journal)
    let (created, session) = try backup.createSession(password: passphrase)
    let modified = try backup.lastModified()
    let verified = try backup.verify(password: passphrase.decomposedStringWithCanonicalMapping)
    let after = try Data(contentsOf: journal)
    precondition(created == modified && created == verified && before == after)
    let archive = try Data(contentsOf: file)
    let first = try checkExport(backup, archive: archive, created: created)
    let restored = try decrypt(archive)
    for marker in privateMarkers {
      precondition(restored.range(of: Data(marker.utf8)) == nil, marker)
    }
    let earlier = try checkImport(root, archive: archive, image: restored)
    let unchangedJournal = try Data(contentsOf: journal)
    let unchangedBackup = try Data(contentsOf: file)
    precondition(unchangedJournal == before && unchangedBackup == archive)
    for marker in ["SQLite format 3", "synthetic journal marker", "synthetic voice marker"] {
      precondition(archive.range(of: Data(marker.utf8)) == nil)
      precondition(restored.range(of: Data(marker.utf8)) != nil)
    }
    precondition(archive.range(of: Data(passphrase.utf8)) == nil)
    precondition(restored.range(of: Data("pending write".utf8)) == nil)
    precondition(restored.range(of: Data("device-only-generation-marker".utf8)) == nil)
    precondition(restored.range(of: Data("private-health-".utf8)) == nil)
    let values = try folder.resourceValues(forKeys: [.isExcludedFromBackupKey])
    // macOS can report false inside temporary directories despite setting the Time Machine marker.
    let marker = getxattr(folder.path, "com.apple.metadata:com_apple_backup_excludeItem", nil, 0, 0, 0)
    precondition(values.isExcludedFromBackup == true || marker > 0)
    exec("ROLLBACK")
    try checkAutomatic(backup, session: session, manual: archive, exec: exec)
    let selection = try DenotiBackupImport(reading: root.appendingPathComponent(first.name))
    try checkReplacement(backup, selection, earlier, db, exec)
    let existingCopy = try Data(contentsOf: file)
    precondition(existingCopy == archive)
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
    exec("INSERT INTO entries VALUES ('2026-12-20',3,'ok'); DELETE FROM attachment_bytes")
    try expectFailure(.unavailable) { try backup.create(password: passphrase) }
    let preserved = try Data(contentsOf: file)
    precondition(archive == preserved)
    _ = try backup.verify(password: passphrase)

    // Older and local-only journals have no screen time tables.
    exec("""
      DELETE FROM attachments; PRAGMA journal_mode=DELETE;
      INSERT INTO sync_screen_local VALUES ('here','{"20261220":12345678}');
      DROP TABLE sync_screen_local; DROP TABLE sync_screen_routes; DROP TABLE sync_screen_packets;
      """)
    let pending = folder.appendingPathComponent(".Journal.denoti.pending")
    try Data("interrupted".utf8).write(to: pending)
    _ = try backup.create(password: passphrase)
    let second = try Data(contentsOf: file)
    let legacyImage = try decrypt(second)
    for marker in privateMarkers {
      precondition(legacyImage.range(of: Data(marker.utf8)) == nil, marker)
    }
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
    try expectFailure(.unavailable) { try selection.restore(password: passphrase, into: backup) }
    try files.createSymbolicLink(at: journal, withDestinationURL: root.appendingPathComponent("old.sqlite"))
    try expectFailure(.unavailable) { try selection.restore(password: passphrase, into: backup) }
    try files.removeItem(at: journal)
    _ = try backup.verify(password: passphrase)
    let current = try backup.export(expected: stamp(backup))
    precondition(current.data == second)
    let preview = try DenotiBackupImport(reading: file).preview(password: passphrase)
    precondition(preview.entries == 1 && preview.attachments == 0)
    try first.write(to: root.appendingPathComponent("delayed.denoti"))
    let delayed = try Data(contentsOf: root.appendingPathComponent("delayed.denoti"))
    precondition(delayed == archive)
    precondition(!files.fileExists(atPath: journal.path))
    let oversized = try FileHandle(forWritingTo: file)
    try oversized.truncate(atOffset: 67_109_000)
    try oversized.close()
    try expectFailure(.tooLarge) { try DenotiBackupImport(reading: file) }
    try expectFailure(.tooLarge) { try backup.verify(password: passphrase) }
    try expectFailure(.tooLarge) { try backup.export(expected: stamp(backup)) }
    print("Denoti encrypted backup checks passed")
  }
}
