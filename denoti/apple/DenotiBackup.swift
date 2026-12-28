import CommonCrypto
import CryptoKit
import Darwin
import Foundation
import SQLite3
import Security

enum DenotiBackupError: Error {
  case invalidPassword, tooLarge, invalidBackup, incompatible, unavailable, stale
}

/// A single device-local recovery point. Call on the backup channel's serial queue.
struct DenotiBackup {
  let directory: URL

  private var folder: URL { directory.appendingPathComponent("Backups", isDirectory: true) }
  private var archive: URL { folder.appendingPathComponent("Journal.denoti") }

  // V1: authenticated magic + version + 16-byte salt, then CryptoKit nonce, ciphertext and tag.
  private static let signature = Data("Denoti\u{1}".utf8)
  private static let headerSize = signature.count + 16

  func lastModified() throws -> Date? {
    do {
      return try modificationDate(of: archive)
    } catch CocoaError.fileReadNoSuchFile, CocoaError.fileNoSuchFile {
      return nil
    } catch {
      throw DenotiBackupError.unavailable
    }
  }

  func create(password: String) throws -> Date {
    try Self.validate(password)
    do {
      var destination = folder
      try FileManager.default.createDirectory(
        at: destination, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
      let attributes = try FileManager.default.attributesOfItem(atPath: destination.path)
      guard attributes[.type] as? FileAttributeType == .typeDirectory
      else { throw DenotiBackupError.unavailable }
      var options = URLResourceValues()
      options.isExcludedFromBackup = true
      try destination.setResourceValues(options)

      // Reclaim the one reserved staging file after a crash, never the verified copy.
      let pending = folder.appendingPathComponent(".Journal.denoti.pending")
      guard unlink(pending.path) == 0 || errno == ENOENT else { throw DenotiBackupError.unavailable }
      defer { _ = unlink(pending.path) }
      let expected = try seal(password: password, to: pending)
      let date = try verify(pending, password: password, expected: expected)
      // The old archive remains in place until the staged file has passed a full test restore.
      guard rename(pending.path, archive.path) == 0 else { throw DenotiBackupError.unavailable }
      return date
    } catch DenotiBackupError.tooLarge {
      throw DenotiBackupError.tooLarge
    } catch {
      throw DenotiBackupError.unavailable
    }
  }

  func verify(password: String) throws -> Date {
    try Self.validate(password)
    return try verify(archive, password: password, expected: nil)
  }

  // Freeze the encrypted bytes before the picker opens. A replacement in
  // another window must not change the contents of a pending export.
  func export(expected: Int64) throws -> DenotiBackupExport {
    guard let date = try lastModified(), Int64(date.timeIntervalSince1970 * 1000) == expected
    else { throw DenotiBackupError.stale }
    let (data, modified) = try encrypted(archive)
    guard modified == date, try lastModified() == date else { throw DenotiBackupError.stale }

    let format = DateFormatter()
    format.locale = Locale(identifier: "en_US_POSIX")
    format.dateFormat = "yyyy-MM-dd-HHmmss"
    let suffix = UUID().uuidString.prefix(8).lowercased()
    return DenotiBackupExport(
      name: "Denoti-\(format.string(from: date))-\(suffix).denoti", data: data, folder: folder)
  }

  private func modificationDate(of file: URL) throws -> Date {
    let parent = try FileManager.default.attributesOfItem(atPath: folder.path)
    let attributes = try FileManager.default.attributesOfItem(atPath: file.path)
    guard parent[.type] as? FileAttributeType == .typeDirectory,
      attributes[.type] as? FileAttributeType == .typeRegular,
      let date = attributes[.modificationDate] as? Date
    else { throw DenotiBackupError.unavailable }
    return date
  }

  fileprivate static func validate(_ password: String) throws {
    guard password.utf8.count <= 1024,
      password.trimmingCharacters(in: .whitespacesAndNewlines).count >= 12
    else { throw DenotiBackupError.invalidPassword }
  }

  private static func key(_ password: String, salt: Data) throws -> SymmetricKey {
    let normalized = password.precomposedStringWithCanonicalMapping
    var derived = Data(count: 32)
    defer { derived.resetBytes(in: 0..<derived.count) }
    let status = derived.withUnsafeMutableBytes { output in
      salt.withUnsafeBytes { bytes in
        normalized.withCString { text in
          CCKeyDerivationPBKDF(
            CCPBKDFAlgorithm(kCCPBKDF2), text, normalized.utf8.count,
            bytes.bindMemory(to: UInt8.self).baseAddress, bytes.count,
            CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), 600_000,
            output.bindMemory(to: UInt8.self).baseAddress, output.count)
        }
      }
    }
    guard status == kCCSuccess else { throw DenotiBackupError.unavailable }
    return SymmetricKey(data: derived)
  }

  private func seal(password: String, to file: URL) throws -> SHA256.Digest {
    let image = try JournalImage.snapshot(directory.appendingPathComponent("denoti.sqlite"))
    var salt = Data(count: 16)
    let status = salt.withUnsafeMutableBytes {
      SecRandomCopyBytes(kSecRandomDefault, $0.count, $0.baseAddress!)
    }
    guard status == errSecSuccess else { throw DenotiBackupError.unavailable }
    let header = Self.signature + salt
    let box = try AES.GCM.seal(image, using: Self.key(password, salt: salt), authenticating: header)
    guard let combined = box.combined else { throw DenotiBackupError.unavailable }
    var options: Data.WritingOptions = [.withoutOverwriting]
    #if os(iOS)
    options.insert(.completeFileProtection)
    #endif
    try header.write(to: file, options: options)
    try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
    let output = try FileHandle(forWritingTo: file)
    defer { try? output.close() }
    try output.seekToEnd()
    try output.write(contentsOf: combined)
    try output.synchronize()
    return SHA256.hash(data: image)
  }

  private func encrypted(_ file: URL) throws -> (Data, Date) {
    do {
      let date = try modificationDate(of: file)
      let parent = open(folder.path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
      guard parent >= 0 else { throw DenotiBackupError.unavailable }
      defer { close(parent) }
      let fd = openat(parent, file.lastPathComponent, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)
      return (try Self.readEncrypted(fd).bytes, date)
    } catch let error as DenotiBackupError {
      throw error
    } catch {
      throw DenotiBackupError.unavailable
    }
  }

  // Own the descriptor. A file provider may grant access only to this file, not its parent.
  fileprivate static func readEncrypted(_ fd: Int32) throws -> (bytes: Data, modified: Date) {
    guard fd >= 0 else { throw DenotiBackupError.unavailable }
    let input = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    defer { try? input.close() }
    var info = stat()
    guard fstat(fd, &info) == 0, info.st_mode & S_IFMT == S_IFREG
    else { throw DenotiBackupError.unavailable }
    let imageSize = Int(info.st_size) - headerSize - 12 - 16
    guard imageSize <= JournalImage.maxBytes else { throw DenotiBackupError.tooLarge }
    let bytes: Data
    do {
      bytes = try input.read(upToCount: Int(info.st_size) + 1) ?? Data()
    } catch {
      throw DenotiBackupError.unavailable
    }
    guard bytes.count == info.st_size, bytes.count >= signature.count,
      bytes.starts(with: signature.dropLast())
    else { throw DenotiBackupError.invalidBackup }
    guard bytes.starts(with: signature) else { throw DenotiBackupError.incompatible }
    // V1 contains a whole SQLite image of one or more 512-byte (or larger) pages.
    guard imageSize > 0, imageSize.isMultiple(of: 512) else { throw DenotiBackupError.invalidBackup }
    let stamp = info.st_mtimespec
    let modified = Date(timeIntervalSince1970: Double(stamp.tv_sec) + Double(stamp.tv_nsec) / 1e9)
    // The platform channel sends milliseconds to Dart's DateTime.
    guard abs(modified.timeIntervalSince1970) <= 8_640_000_000_000
    else { throw DenotiBackupError.unavailable }
    return (bytes, modified)
  }

  private func verify(_ file: URL, password: String, expected: SHA256.Digest?) throws -> Date {
    let (bytes, date) = try encrypted(file)
    _ = try Self.inspect(bytes, password: password, expected: expected)
    return date
  }

  fileprivate static func inspect(_ bytes: Data, password: String, expected: SHA256.Digest? = nil)
    throws -> (entries: Int, attachments: Int)
  {
    let header = bytes.prefix(headerSize)
    let secret = try key(password, salt: header.suffix(16))
    do {
      let box = try AES.GCM.SealedBox(combined: bytes.dropFirst(header.count))
      var image = try AES.GCM.open(box, using: secret, authenticating: header)
      defer { image.resetBytes(in: image.indices) }
      if let expected, SHA256.hash(data: image) != expected { throw DenotiBackupError.invalidBackup }
      return try JournalImage.checkRestore(&image)
    } catch DenotiBackupError.incompatible {
      throw DenotiBackupError.incompatible
    } catch {
      throw DenotiBackupError.invalidBackup
    }
  }
}

/// Keep only the encrypted selection after relinquishing access to the provider.
struct DenotiBackupImport {
  private let bytes: Data
  let modified: Date  // V1 does not store a snapshot timestamp.

  init(reading url: URL) throws {
    guard url.isFileURL, !url.hasDirectoryPath, !url.path.utf8.contains(0)
    else { throw DenotiBackupError.unavailable }
    guard url.pathExtension.lowercased() == "denoti" else { throw DenotiBackupError.invalidBackup }
    let fd = open(url.path, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)
    (bytes, modified) = try DenotiBackup.readEncrypted(fd)
  }

  func preview(password: String) throws -> (entries: Int, attachments: Int) {
    try DenotiBackup.validate(password)
    return try DenotiBackup.inspect(bytes, password: password)
  }
}

struct DenotiBackupExport {
  let name: String
  let data: Data
  fileprivate let folder: URL

  // First export in a process also reclaims files left by a terminated picker.
  private static let scratch: URL = {
    let root = FileManager.default.temporaryDirectory
      .appendingPathComponent("denoti-backup-export", isDirectory: true)
    try? FileManager.default.removeItem(at: root)
    return root
  }()

  /// The iOS document picker exports a copy. Its delegate removes this
  /// private directory on completion, cancellation or scene disconnect.
  func stage() throws -> URL {
    let files = FileManager.default
    let directory = Self.scratch.appendingPathComponent(UUID().uuidString, isDirectory: true)
    var attributes: [FileAttributeKey: Any] = [.posixPermissions: 0o700]
    var options: Data.WritingOptions = [.withoutOverwriting]
    #if os(iOS)
    attributes[.protectionKey] = FileProtectionType.complete
    options.insert(.completeFileProtection)
    #endif
    try files.createDirectory(at: Self.scratch, withIntermediateDirectories: true, attributes: attributes)
    try files.createDirectory(at: directory, withIntermediateDirectories: false, attributes: attributes)
    let file = directory.appendingPathComponent(name, isDirectory: false)
    do {
      try data.write(to: file, options: options)
      try files.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
      return file
    } catch {
      try? files.removeItem(at: directory)
      throw error
    }
  }

  #if os(macOS)
  func write(to destination: URL) throws {
    guard destination.isFileURL else { throw DenotiBackupError.unavailable }
    let scoped = destination.startAccessingSecurityScopedResource()
    defer { if scoped { destination.stopAccessingSecurityScopedResource() } }
    let files = FileManager.default
    if !files.isUbiquitousItem(at: destination) &&
        !files.isUbiquitousItem(at: destination.deletingLastPathComponent()) {
      return try atomicWrite(to: destination)
    }
    var error: NSError?
    var result: Result<Void, Error>?
    NSFileCoordinator().coordinate(writingItemAt: destination, options: .forReplacing, error: &error) {
      url in result = Result { try atomicWrite(to: url) }
    }
    guard error == nil, let result else { throw DenotiBackupError.unavailable }
    try result.get()
  }

  private func atomicWrite(to url: URL) throws {
    guard url.isFileURL, url.pathExtension.lowercased() == "denoti", !url.hasDirectoryPath,
      url.deletingLastPathComponent().resolvingSymlinksInPath() != folder.resolvingSymlinksInPath()
    else { throw DenotiBackupError.unavailable }
    var info = stat()
    if lstat(url.path, &info) == 0 {
      guard info.st_mode & S_IFMT == S_IFREG, info.st_nlink == 1
      else { throw DenotiBackupError.unavailable }
    } else if errno != ENOENT {
      throw DenotiBackupError.unavailable
    }
    try data.write(to: url, options: .atomic)
  }
  #endif
}

private enum JournalImage {
  // The SQLite image and CryptoKit buffers coexist briefly on the device.
  static let maxBytes = 64 * 1024 * 1024

  private static func open(_ path: String = ":memory:") throws -> OpaquePointer {
    var handle: OpaquePointer?
    let flags = path == ":memory:" ? SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE : SQLITE_OPEN_READONLY
    guard sqlite3_open_v2(path, &handle, flags | SQLITE_OPEN_PRIVATECACHE, nil) == SQLITE_OK,
      let db = handle
    else {
      sqlite3_close(handle)
      throw DenotiBackupError.unavailable
    }
    sqlite3_busy_timeout(db, 1500)
    return db
  }

  // Read a single scalar (or an empty result); never treat an SQLite error as no rows.
  private static func value(_ db: OpaquePointer, _ sql: String) throws -> String? {
    var statement: OpaquePointer?
    guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK
    else { throw DenotiBackupError.unavailable }
    defer { sqlite3_finalize(statement) }
    switch sqlite3_step(statement) {
    case SQLITE_DONE: return nil
    case SQLITE_ROW:
      guard let text = sqlite3_column_text(statement, 0) else { throw DenotiBackupError.unavailable }
      return String(cString: text)
    default: throw DenotiBackupError.unavailable
    }
  }

  static func snapshot(_ source: URL) throws -> Data {
    let db = try open(source.path)
    defer { sqlite3_close(db) }
    // Keep the size check and backup on the same committed snapshot, including WAL pages.
    guard sqlite3_exec(db, "BEGIN", nil, nil, nil) == SQLITE_OK,
      try value(db, "PRAGMA user_version") == "16",
      let pages = try value(db, "PRAGMA page_count").flatMap(Int.init),
      let pageSize = try value(db, "PRAGMA page_size").flatMap(Int.init),
      pages > 0, (512...65536).contains(pageSize)
    else { throw DenotiBackupError.unavailable }
    guard pages <= maxBytes / pageSize else { throw DenotiBackupError.tooLarge }

    let copy = try open()
    defer { sqlite3_close(copy) }
    guard sqlite3_exec(copy, "PRAGMA page_size=\(pageSize)", nil, nil, nil) == SQLITE_OK,
      let transfer = sqlite3_backup_init(copy, "main", db, "main")
    else { throw DenotiBackupError.unavailable }
    let result = sqlite3_backup_step(transfer, -1)
    guard sqlite3_backup_finish(transfer) == SQLITE_OK, result == SQLITE_DONE
    else { throw DenotiBackupError.unavailable }

    var size: Int64 = 0
    guard let bytes = sqlite3_serialize(copy, "main", &size, 0)
    else { throw DenotiBackupError.unavailable }
    guard size == pages * pageSize else {
      sqlite3_free(bytes)
      throw DenotiBackupError.unavailable
    }
    // sqlite3_deserialize requires rollback mode. All committed WAL pages are already in the image.
    if bytes[18] == 2 && bytes[19] == 2 {
      bytes[18] = 1
      bytes[19] = 1
    }
    return Data(bytesNoCopy: bytes, count: Int(size), deallocator: .custom { p, _ in sqlite3_free(p) })
  }

  static func checkRestore(_ image: inout Data) throws -> (entries: Int, attachments: Int) {
    guard image.count >= 100, image.starts(with: "SQLite format 3\0".utf8),
      image[18] == 1, image[19] == 1
    else { throw DenotiBackupError.invalidBackup }
    return try image.withUnsafeMutableBytes { (bytes: UnsafeMutableRawBufferPointer) in
      let db = try open()
      defer { sqlite3_close(db) }
      let size = Int64(bytes.count)
      let flags = UInt32(SQLITE_DESERIALIZE_READONLY)
      sqlite3_limit(db, SQLITE_LIMIT_ATTACHED, 0)
      sqlite3_limit(db, SQLITE_LIMIT_LENGTH, Int32(maxBytes))
      guard sqlite3_deserialize(db, "main", bytes.bindMemory(to: UInt8.self).baseAddress, size, size, flags)
        == SQLITE_OK,
        sqlite3_exec(db, "PRAGMA temp_store=MEMORY; PRAGMA trusted_schema=OFF; PRAGMA query_only=ON;",
          nil, nil, nil) == SQLITE_OK,
        let pages = try value(db, "PRAGMA page_count").flatMap(Int.init),
        let pageSize = try value(db, "PRAGMA page_size").flatMap(Int.init),
        pages * pageSize == bytes.count
      else { throw DenotiBackupError.invalidBackup }

      // V16 uses ordinary tables only. Exclude virtual tables before checking their contents.
      guard try value(db, "PRAGMA user_version") == "16",
        try value(db, "SELECT 1 FROM sqlite_master WHERE type='table' AND rootpage=0 LIMIT 1") == nil,
        try value(db, """
          SELECT count(*) FROM sqlite_master WHERE type = 'table' AND name IN (
            'entries', 'preferences', 'areas', 'area_entries', 'tracker_settings', 'tracking',
            'periods', 'plans', 'plan_schedules', 'plan_days', 'notification_sounds', 'sound_settings',
            'reminders', 'alarms', 'day_drafts', 'attachments', 'attachment_bytes', 'journal_reminder',
            'goals', 'goal_versions', 'goal_rewards', 'notes', 'note_days', 'note_areas', 'note_tasks',
            'plan_subtasks', 'work_timers')
          """) == "27",
        try value(db, """
          SELECT count(*) FROM pragma_table_info('entries') WHERE name IN ('day','mood','note')
          """) == "3",
        try value(db, """
          SELECT count(*) FROM pragma_table_info('attachments')
          WHERE name IN ('id','kind','duration_ms','saved_day','draft_day')
          """) == "5"
      else { throw DenotiBackupError.incompatible }

      guard try value(db, "PRAGMA integrity_check(1)") == "ok",
        try value(db, "PRAGMA foreign_key_check") == nil,
        try value(db, "SELECT id FROM preferences WHERE id=1 AND protection_required IN (0,1)") == "1",
        try value(db, """
          SELECT 1 FROM attachments LEFT JOIN attachment_bytes USING (id)
          WHERE typeof(payload) <> 'blob' OR length(payload)=0
             OR (saved_day IS NULL AND draft_day IS NULL) LIMIT 1
          """) == nil,
        let entries = try value(db, "SELECT count(*) FROM entries").flatMap(Int.init),
        let attachments = try value(db, "SELECT count(*) FROM attachments").flatMap(Int.init),
        try value(db, "SELECT count(*) FROM attachment_bytes") == String(attachments)
      else { throw DenotiBackupError.invalidBackup }
      return (entries, attachments)
    }
  }
}
