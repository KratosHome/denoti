import CommonCrypto
import CryptoKit
import Darwin
import Foundation
import SQLite3
import Security

enum DenotiBackupError: Error {
  case invalidPassword, tooLarge, invalidBackup, incompatible, unavailable, stale
}

/// Device-local recovery points. Call on the backup channel's serial queue.
struct DenotiBackup {
  let directory: URL

  private var folder: URL { directory.appendingPathComponent("Backups", isDirectory: true) }
  private var archive: URL { folder.appendingPathComponent("Journal.denoti") }
  private var automatic: URL { folder.appendingPathComponent("Automatic.denoti") }

  // Only a verified manual copy can authorize an automatic backup.
  struct Session: Sendable {
    fileprivate let header: Data
    fileprivate let secret: SymmetricKey
    fileprivate let fingerprint: SHA256.Digest

    // Keychain record v1. Recover the salt from the matching manual file.
    fileprivate static let version: UInt8 = 1
    fileprivate static let keySize = SymmetricKeySize.bits256.bitCount / 8
    var keychainData: Data {
      var data = Data([Self.version])
      data.append(contentsOf: fingerprint)
      secret.withUnsafeBytes { data.append(contentsOf: $0) }
      return data
    }
  }

  // V1: authenticated magic + version + 16-byte salt, then CryptoKit nonce, ciphertext and tag.
  private static let signature = Data("Denoti\u{1}".utf8)
  private static let headerSize = signature.count + 16

  func lastModified() throws -> Date? { try lastModified(archive) }
  func lastAutomaticModified() throws -> Date? { try lastModified(automatic) }

  private func lastModified(_ file: URL) throws -> Date? {
    do {
      return try modificationDate(of: file)
    } catch CocoaError.fileReadNoSuchFile, CocoaError.fileNoSuchFile {
      return nil
    } catch {
      throw DenotiBackupError.unavailable
    }
  }

  func create(password: String) throws -> Date {
    try createSession(password: password).date
  }

  func createSession(password: String) throws -> (date: Date, session: Session) {
    try Self.validate(password)
    return try replace(archive) { pending in
      var salt = Data(count: 16)
      let status = salt.withUnsafeMutableBytes {
        SecRandomCopyBytes(kSecRandomDefault, $0.count, $0.baseAddress!)
      }
      guard status == errSecSuccess else { throw DenotiBackupError.unavailable }
      let expected = try seal(
        header: Self.signature + salt, secret: Self.key(password, salt: salt), to: pending)
      return try verify(pending, password: password, expected: expected)
    }
  }

  func createAutomatic(session: Session, canCommit: () -> Bool) throws -> Date {
    try replace(automatic, canCommit: canCommit) { pending in
      let expected = try seal(header: session.header, secret: session.secret, to: pending)
      let (bytes, date) = try encrypted(pending)
      guard bytes.starts(with: session.header) else { throw DenotiBackupError.invalidBackup }
      _ = try Self.inspect(bytes, secret: session.secret, expected: expected)
      // Check the actual encrypted file, even if a replacement kept the same timestamp.
      guard try lastModified() != nil,
        try SHA256.hash(data: encrypted(archive).0) == session.fingerprint
      else { throw DenotiBackupError.stale }
      return date
    }
  }

  private func replace<T>(_ target: URL, canCommit: () -> Bool = { true }, stage: (URL) throws -> T)
    throws -> T
  {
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

      // Reclaim only this destination's staging file after a crash.
      let pending = folder.appendingPathComponent(".\(target.lastPathComponent).pending")
      guard unlink(pending.path) == 0 || errno == ENOENT else { throw DenotiBackupError.unavailable }
      defer { _ = unlink(pending.path) }
      let verified = try stage(pending)
      guard canCommit() else { throw DenotiBackupError.stale }
      guard rename(pending.path, target.path) == 0 else { throw DenotiBackupError.unavailable }
      return verified
    } catch DenotiBackupError.stale {
      throw DenotiBackupError.stale
    } catch DenotiBackupError.tooLarge {
      throw DenotiBackupError.tooLarge
    } catch {
      throw DenotiBackupError.unavailable
    }
  }

  func verify(password: String) throws -> Date {
    try verifySession(password: password).date
  }

  func verifySession(password: String) throws -> (date: Date, session: Session) {
    try Self.validate(password)
    return try verify(archive, password: password, expected: nil)
  }

  func resumeSession(from data: Data) throws -> Session {
    guard data.count == 1 + SHA256.byteCount + Session.keySize, data.first == Session.version,
      try lastModified() != nil
    else { throw DenotiBackupError.stale }
    do {
      let (bytes, _) = try encrypted(archive)
      let fingerprint = SHA256.hash(data: bytes)
      guard data.dropFirst().starts(with: fingerprint) else { throw DenotiBackupError.stale }
      let secret = SymmetricKey(data: data.suffix(Session.keySize))
      _ = try Self.inspect(bytes, secret: secret, expected: nil)
      return Session(header: bytes.prefix(Self.headerSize), secret: secret, fingerprint: fingerprint)
    } catch DenotiBackupError.unavailable {
      throw DenotiBackupError.unavailable
    } catch {
      throw DenotiBackupError.stale
    }
  }

  func export(expected: Int64) throws -> DenotiBackupExport {
    try export(archive, expected: expected)
  }

  func exportAutomatic(expected: Int64) throws -> DenotiBackupExport {
    try export(automatic, expected: expected)
  }

  // Freeze the encrypted bytes before the picker opens. A replacement in
  // another window must not change the contents of a pending export.
  private func export(_ file: URL, expected: Int64) throws -> DenotiBackupExport {
    guard let date = try lastModified(file), Int64(date.timeIntervalSince1970 * 1000) == expected
    else { throw DenotiBackupError.stale }
    let (data, modified) = try encrypted(file)
    guard modified == date, try lastModified(file) == date else { throw DenotiBackupError.stale }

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

  private func seal(header: Data, secret: SymmetricKey, to file: URL) throws -> SHA256.Digest {
    let image = try JournalImage.snapshot(directory.appendingPathComponent("denoti.sqlite"))
    // CryptoKit generates a fresh random nonce for every snapshot, including within one session.
    let box = try AES.GCM.seal(image, using: secret, authenticating: header)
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

  private func verify(_ file: URL, password: String, expected: SHA256.Digest?) throws
    -> (date: Date, session: Session)
  {
    let (bytes, date) = try encrypted(file)
    let header = bytes.subdata(in: 0..<Self.headerSize)
    let secret = try Self.key(password, salt: header.suffix(16))
    _ = try Self.inspect(bytes, secret: secret, expected: expected)
    return (date, Session(header: header, secret: secret, fingerprint: SHA256.hash(data: bytes)))
  }

  fileprivate static func inspect(_ bytes: Data, password: String, restoringTo destination: URL? = nil)
    throws -> (entries: Int, attachments: Int)
  {
    let secret = try key(password, salt: bytes.prefix(headerSize).suffix(16))
    return try inspect(bytes, secret: secret, expected: nil, restoringTo: destination)
  }

  private static func inspect(
    _ bytes: Data, secret: SymmetricKey, expected: SHA256.Digest?, restoringTo destination: URL? = nil
  ) throws -> (entries: Int, attachments: Int) {
    let header = bytes.prefix(headerSize)
    var image: Data
    do {
      let box = try AES.GCM.SealedBox(combined: bytes.dropFirst(header.count))
      image = try AES.GCM.open(box, using: secret, authenticating: header)
    } catch {
      throw destination == nil ? DenotiBackupError.invalidBackup : DenotiBackupError.invalidPassword
    }
    do {
      defer { image.resetBytes(in: image.indices) }
      if let expected, SHA256.hash(data: image) != expected { throw DenotiBackupError.invalidBackup }
      return try JournalImage.checkRestore(&image, restoringTo: destination)
    } catch DenotiBackupError.unavailable where destination != nil {
      throw DenotiBackupError.unavailable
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

  func restore(password: String, into backup: DenotiBackup) throws {
    try DenotiBackup.validate(password)
    let journal = backup.directory.appendingPathComponent("denoti.sqlite")
    _ = try DenotiBackup.inspect(bytes, password: password, restoringTo: journal)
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

/// Local permission for a directory selected in the system picker.
/// Each selection owns an independent history, even in a shared folder.
struct DenotiBackupDestination: Codable, Sendable {
  let id: UUID
  private(set) var name: String
  private var bookmark: Data
  private var fingerprint: Data?  // Single-file selections saved by 29.5.4.
  private var history: History?

  // Stable names let us replace the oldest file atomically, without scanning
  // the user's folder or relying on timestamps changed by a cloud provider.
  private struct History: Codable, Sendable {
    private static let limit = 7
    private var fingerprints: [Data]
    private var next: Int

    init(legacy: Data?) {
      fingerprints = legacy.map { [$0] } ?? []
      next = fingerprints.count
    }

    mutating func reserve(_ digest: Data) throws -> (index: Int, previous: Data?) {
      guard fingerprints.count <= Self.limit, (0..<Self.limit).contains(next),
            fingerprints.count == Self.limit || next == fingerprints.count
      else { throw DenotiBackupError.unavailable }
      if let index = fingerprints.firstIndex(of: digest) { return (index, digest) }
      let index = next
      next = (index + 1) % Self.limit
      if index == fingerprints.count {
        fingerprints.append(digest)
        return (index, nil)
      }
      let previous = fingerprints[index]
      fingerprints[index] = digest
      return (index, previous)
    }
  }

  #if os(macOS) && !DENOTI_TEST_LOCAL_BOOKMARKS
  private static let creation: URL.BookmarkCreationOptions = .withSecurityScope
  private static let resolution: URL.BookmarkResolutionOptions = [.withSecurityScope, .withoutUI, .withoutMounting]
  #else
  private static let creation: URL.BookmarkCreationOptions = .minimalBookmark
  private static let resolution: URL.BookmarkResolutionOptions = [.withoutUI]
  #endif

  init(selecting url: URL) throws {
    id = UUID()
    (name, bookmark) = try Self.access(url) {
      (try Self.displayName(url), try url.bookmarkData(options: Self.creation))
    }
  }

  private static func access<T>(_ url: URL, _ work: () throws -> T) throws -> T {
    guard url.isFileURL else { throw DenotiBackupError.unavailable }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    #if os(iOS)
    guard scoped else { throw DenotiBackupError.unavailable }
    #endif
    return try work()
  }

  private static func displayName(_ url: URL) throws -> String {
    let values = try url.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey, .isWritableKey])
    let label = url.lastPathComponent
    guard values.isDirectory == true, values.isSymbolicLink != true, values.isWritable == true,
          !label.isEmpty, !label.unicodeScalars.contains(where: {
            $0.properties.isBidiControl || $0.properties.generalCategory == .control || $0 == "/"
          }) else { throw DenotiBackupError.unavailable }
    return label
  }

  mutating func save(_ file: DenotiBackupExport, canCommit: () -> Bool) throws {
    let digest = Data(SHA256.hash(data: file.data))
    var updated = history ?? History(legacy: fingerprint)
    let slot = try updated.reserve(digest)
    let suffix = slot.index == 0 ? "" : "-\(slot.index + 1)"
    let target = "Denoti-Automatic-\(id.uuidString)\(suffix).denoti"
    var stale = false
    let folder = try URL(resolvingBookmarkData: bookmark, options: Self.resolution,
                         relativeTo: nil, bookmarkDataIsStale: &stale)
    try Self.access(folder) {
      name = try Self.displayName(folder)
      if stale { bookmark = try folder.bookmarkData(options: Self.creation) }
      func write(to url: URL) throws {
        try Self.publish(file, in: url, name: target, digest: digest,
                         previous: slot.previous, canCommit: canCommit)
      }
      #if os(macOS) && DENOTI_TEST_LOCAL_BOOKMARKS
      try write(to: folder)
      #else
      var error: NSError?
      var result: Result<Void, Error>?
      // Coordinate the directory because publishing uses a temporary sibling.
      NSFileCoordinator().coordinate(writingItemAt: folder, options: .forMerging, error: &error) { url in
        result = Result { try write(to: url) }
      }
      guard error == nil, let result else { throw DenotiBackupError.unavailable }
      try result.get()
      #endif
    }
    history = updated
    fingerprint = nil
  }

  private static func publish(_ file: DenotiBackupExport, in folder: URL, name: String,
                              digest: Data, previous: Data?, canCommit: () -> Bool) throws {
    guard canCommit(), folder.isFileURL,
          folder.resolvingSymlinksInPath() != file.folder.resolvingSymlinksInPath()
    else { throw DenotiBackupError.unavailable }
    let target = folder.appendingPathComponent(name, isDirectory: false)
    func checkedDigest(_ url: URL) throws -> Data {
      let fd = open(url.path, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)
      return try Data(SHA256.hash(data: DenotiBackup.readEncrypted(fd).bytes))
    }

    // Retrying after a successful rename needs no additional space.
    var info = stat()
    let replacing = lstat(target.path, &info) == 0
    if replacing {
      guard info.st_mode & S_IFMT == S_IFREG, info.st_nlink == 1 else {
        throw DenotiBackupError.unavailable
      }
      let existing = try checkedDigest(target)
      if existing == digest { return }
      guard existing == previous else { throw DenotiBackupError.unavailable }
    } else if errno != ENOENT {
      throw DenotiBackupError.unavailable
    }

    let staged = folder.appendingPathComponent(".Denoti-\(UUID().uuidString).pending")
    try file.data.write(to: staged, options: .withoutOverwriting)
    defer { _ = unlink(staged.path) }
    guard try checkedDigest(staged) == digest else { throw DenotiBackupError.invalidBackup }
    guard canCommit() else { throw DenotiBackupError.unavailable }
    if replacing {
      // The provider may have changed the destination while we were staging.
      var current = stat()
      guard lstat(target.path, &current) == 0, current.st_nlink == 1,
            current.st_dev == info.st_dev, current.st_ino == info.st_ino,
            current.st_ctimespec.tv_sec == info.st_ctimespec.tv_sec,
            current.st_ctimespec.tv_nsec == info.st_ctimespec.tv_nsec,
            rename(staged.path, target.path) == 0
      else { throw DenotiBackupError.unavailable }
    } else {
      guard renamex_np(staged.path, target.path, UInt32(RENAME_EXCL)) == 0
      else { throw DenotiBackupError.unavailable }
    }
  }
}

private enum JournalImage {
  // The SQLite image and CryptoKit buffers coexist briefly on the device.
  static let maxBytes = 64 * 1024 * 1024

  private static func open(_ path: String = ":memory:", writable: Bool = false) throws -> OpaquePointer {
    var handle: OpaquePointer?
    let flags = path == ":memory:" ? SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE :
      (writable ? SQLITE_OPEN_READWRITE | SQLITE_OPEN_NOFOLLOW : SQLITE_OPEN_READONLY)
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

    // Scrub only the in-memory snapshot. Activity sharing is device-local.
    let schema = try tables(copy)
    try execute(copy, "PRAGMA trusted_schema=OFF; PRAGMA secure_delete=ON; PRAGMA temp_store=MEMORY;")
    if schema.contains("local_journal_generation") {
      try execute(copy, "DELETE FROM local_journal_generation")
    }
    for table in ["health_days", "health_workouts", "health_import_settings"] where schema.contains(table) {
      try execute(copy, "DELETE FROM \(table)")
    }
    for table in ["sync_health_packets", "sync_workout_packets"] where schema.contains(table) {
      try execute(copy, """
        DELETE FROM sync_pending WHERE sequence IN (SELECT sequence FROM \(table));
        DELETE FROM \(table);
        """)
    }
    if schema.contains("sync_items") {
      if schema.contains("sync_jobs") {
        try execute(copy, """
          DELETE FROM sync_jobs WHERE EXISTS(
            SELECT 1 FROM sync_items i WHERE i.kind IN ('healthDay','workoutDay')
              AND i.scope=sync_jobs.scope AND i.record_id=sync_jobs.record_id
          );
          """)
      }
      try execute(copy, "DELETE FROM sync_items WHERE kind IN ('healthDay','workoutDay')")
    }
    // Incomplete incoming records are unclassified until all fragments arrive.
    if schema.contains("sync_parts") { try execute(copy, "DELETE FROM sync_parts") }
    if schema.contains("sync_screen_packets") {
      try execute(copy, """
        DELETE FROM sync_pending WHERE sequence IN (SELECT sequence FROM sync_screen_packets);
        DELETE FROM sync_screen_packets;
        """)
    }
    for table in ["sync_screen_local", "sync_screen_routes"] where schema.contains(table) {
      try execute(copy, "DELETE FROM \(table)")
    }
    // secure_delete cannot clear stale bytes from earlier edits, revocations or dropped tables.
    try execute(copy, "VACUUM")
    guard let snapshotPages = try value(copy, "PRAGMA page_count").flatMap(Int.init),
      snapshotPages > 0, snapshotPages <= maxBytes / pageSize
    else { throw DenotiBackupError.unavailable }
    var size: Int64 = 0
    guard let bytes = sqlite3_serialize(copy, "main", &size, 0)
    else { throw DenotiBackupError.unavailable }
    guard size == snapshotPages * pageSize else {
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

  static func checkRestore(_ image: inout Data, restoringTo destination: URL?) throws
    -> (entries: Int, attachments: Int)
  {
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

      // V16 uses ordinary tables only. Exclude views, virtual tables and generated
      // columns before reading values or running integrity checks on the image.
      guard try value(db, "PRAGMA user_version") == "16",
        try value(db, """
          SELECT 1 FROM sqlite_master WHERE type='view' OR (type='table' AND rootpage=0) LIMIT 1
          """) == nil,
        try value(db, """
          SELECT 1 FROM sqlite_master m JOIN pragma_table_xinfo(m.name) c
          WHERE m.type='table' AND c.hidden<>0 LIMIT 1
          """) == nil,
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
        try value(db, "SELECT id FROM tracker_settings WHERE id=1") == "1",
        try value(db, """
          SELECT 1 FROM attachments LEFT JOIN attachment_bytes USING (id)
          WHERE typeof(payload) <> 'blob' OR length(payload)=0
             OR (saved_day IS NULL AND draft_day IS NULL) LIMIT 1
          """) == nil,
        let entries = try value(db, "SELECT count(*) FROM entries").flatMap(Int.init),
        let attachments = try value(db, "SELECT count(*) FROM attachments").flatMap(Int.init),
        try value(db, "SELECT count(*) FROM attachment_bytes") == String(attachments)
      else { throw DenotiBackupError.invalidBackup }
      try checkJSON(db, "SELECT fields FROM areas NOT INDEXED WHERE fields IS NOT NULL", [AreaField].self)
      try checkJSON(db, "SELECT answers FROM area_entries NOT INDEXED", [AreaAnswer].self)
      try checkJSON(db, "SELECT areas FROM day_drafts NOT INDEXED", [String: DraftArea].self)
      if let destination { try replace(from: db, at: destination, entries: entries, attachments: attachments) }
      return (entries, attachments)
    }
  }

  // Dependency order. These are journal records, never SQL or schema objects from a backup.
  // Device preferences, protection, local sounds, consent and routing are not portable.
  private static let journalTables = [
    "entries", "areas", "tracker_settings", "tracking", "periods", "area_entries",
    "day_drafts", "attachments", "attachment_bytes", "plans", "plan_schedules", "plan_days",
    "goals", "goal_versions", "goal_rewards", "notes", "note_days", "note_areas", "note_tasks",
    "plan_subtasks", "work_timers", "journal_reminder", "reminders", "alarms",
  ]
  private static let optionalTables = [
    "plan_colors", "area_closures", "note_folders", "note_filings", "note_folder_order", "note_folder_colors",
  ]

  // V16 stores these three structured values as TEXT. Dart decodes them on
  // startup, so SQLite integrity checks alone cannot guarantee a readable day.
  private struct AreaField: Decodable {
    enum Kind: String, Decodable { case number, text, yesNo }
    let id, name, unit: String
    let kind: Kind
  }

  private struct AreaAnswer: Decodable {
    let field: AreaField
    let value: String
  }

  private struct DraftArea: Decodable {
    enum Scale: String, Decodable { case faces, points, hearts }
    let scale: Scale
    let note, field, unit: String
    let rating, duration, metric: Int?
    let answers: [AreaAnswer]?
  }

  private static func checkJSON<T: Decodable>(_ db: OpaquePointer, _ sql: String, _ type: T.Type) throws {
    let query = try statement(db, sql)
    defer { sqlite3_finalize(query) }
    let decoder = JSONDecoder()
    while true {
      switch sqlite3_step(query) {
      case SQLITE_DONE: return
      case SQLITE_ROW:
        guard sqlite3_column_type(query, 0) == SQLITE_TEXT, let text = sqlite3_column_text(query, 0)
        else { throw DenotiBackupError.invalidBackup }
        let data = Data(bytes: text, count: Int(sqlite3_column_bytes(query, 0)))
        _ = try decoder.decode(type, from: data)
      default: throw DenotiBackupError.invalidBackup
      }
    }
  }

  private static func execute(_ db: OpaquePointer, _ sql: String) throws {
    guard sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK else { throw DenotiBackupError.unavailable }
  }

  private static func statement(_ db: OpaquePointer, _ sql: String) throws -> OpaquePointer {
    var result: OpaquePointer?
    guard sqlite3_prepare_v2(db, sql, -1, &result, nil) == SQLITE_OK, let result
    else { throw DenotiBackupError.unavailable }
    return result
  }

  private static func tables(_ db: OpaquePointer) throws -> Set<String> {
    let query = try statement(db, "SELECT name FROM sqlite_master WHERE type='table'")
    defer { sqlite3_finalize(query) }
    var names = Set<String>()
    while true {
      switch sqlite3_step(query) {
      case SQLITE_DONE: return names
      case SQLITE_ROW:
        guard let name = sqlite3_column_text(query, 0) else { throw DenotiBackupError.incompatible }
        names.insert(String(cString: name))
      default: throw DenotiBackupError.unavailable
      }
    }
  }

  // Keep the untrusted image on its own query-only connection. Only values are bound
  // into the local schema. The incoming database can never define a trigger on it.
  private static func copy(_ table: String, from source: OpaquePointer, to target: OpaquePointer) throws {
    let local = try statement(target, "SELECT * FROM \(table) LIMIT 0")
    defer { sqlite3_finalize(local) }
    let read = try statement(source, "SELECT * FROM \(table) NOT INDEXED")
    defer { sqlite3_finalize(read) }
    let count = sqlite3_column_count(local)
    guard count == sqlite3_column_count(read) else { throw DenotiBackupError.incompatible }
    var parameters = [String]()
    var types = [Int32]()
    var invalid = [String]()
    var pause: Int32?
    for column in 0..<count {
      guard let name = sqlite3_column_name(local, column), let other = sqlite3_column_name(read, column),
        strcmp(name, other) == 0, let type = sqlite3_column_decltype(local, column),
        let incoming = sqlite3_column_decltype(read, column), strcmp(type, incoming) == 0
      else { throw DenotiBackupError.incompatible }
      switch String(cString: type) {
      case "INTEGER": types.append(SQLITE_INTEGER)
      case "TEXT": types.append(SQLITE_TEXT)
      case "BLOB": types.append(SQLITE_BLOB)
      default: throw DenotiBackupError.incompatible
      }
      let field = String(cString: name)
      // Dart parses these directly. SQLite's declared TEXT/INTEGER types alone
      // cannot prevent a bad calendar key or an out-of-range timestamp.
      switch field {
      case "day", "start", "end", "monday", "stop_monday", "occurrence_day", "through_day", "until_day":
        invalid.append("date(\(field), '+0 days') IS NOT \(field)")
      case "updated_at", "started_us", "ends_us":
        invalid.append("\(field) NOT BETWEEN -8640000000000000000 AND 8640000000000000000")
      default: break
      }
      if table == "alarms" && field == "paused" { pause = column }
      if field == "sound" {
        let sound = "(SELECT id FROM notification_sounds WHERE id=?)"
        parameters.append(table == "work_timers" ? "COALESCE(\(sound),'system')" : sound)
      } else {
        parameters.append("?")
      }
    }
    if !invalid.isEmpty {
      let sql = "SELECT 1 FROM \(table) NOT INDEXED WHERE \(invalid.joined(separator: " OR ")) LIMIT 1"
      guard try value(source, sql) == nil else { throw DenotiBackupError.invalidBackup }
    }
    let insert = try statement(target, "INSERT INTO \(table) VALUES(\(parameters.joined(separator: ",")))")
    defer { sqlite3_finalize(insert) }
    while true {
      switch sqlite3_step(read) {
      case SQLITE_DONE: return
      case SQLITE_ROW:
        for column in 0..<count {
          let type = sqlite3_column_type(read, column)
          guard type == SQLITE_NULL || type == types[Int(column)] else { throw DenotiBackupError.invalidBackup }
          let result = column == pause
            ? sqlite3_bind_int(insert, column + 1, 1)
            : sqlite3_bind_value(insert, column + 1, sqlite3_column_value(read, column))
          guard result == SQLITE_OK else { throw DenotiBackupError.unavailable }
        }
        guard sqlite3_step(insert) == SQLITE_DONE, sqlite3_changes(target) == 1,
          sqlite3_reset(insert) == SQLITE_OK else { throw DenotiBackupError.unavailable }
      default: throw DenotiBackupError.invalidBackup
      }
    }
  }

  private static func replace(from source: OpaquePointer, at url: URL, entries: Int, attachments: Int) throws {
    let incoming = try tables(source)

    // Apple container paths can start with /var, a symlink to /private/var.
    // Resolve the trusted parent only. SQLITE_OPEN_NOFOLLOW must still reject a linked journal.
    guard let parent = realpath(url.deletingLastPathComponent().path, nil)
    else { throw DenotiBackupError.unavailable }
    defer { free(parent) }
    let path = String(cString: parent) + "/" + url.lastPathComponent
    var info = stat()
    guard lstat(path, &info) == 0, info.st_mode & S_IFMT == S_IFREG, info.st_nlink == 1
    else { throw DenotiBackupError.unavailable }
    let db = try open(path, writable: true)
    defer { sqlite3_close(db) }
    try execute(db, """
      PRAGMA temp_store=MEMORY; PRAGMA trusted_schema=OFF; PRAGMA foreign_keys=ON;
      PRAGMA synchronous=FULL; BEGIN IMMEDIATE; PRAGMA defer_foreign_keys=ON;
      """)
    // SQLite keeps the pre-restore pages in its rollback journal (or in the WAL snapshot)
    // until the replacement, device policy and foreign keys are all verified and committed.
    defer { if sqlite3_get_autocommit(db) == 0 { sqlite3_exec(db, "ROLLBACK", nil, nil, nil) } }
    guard let mode = try value(db, "PRAGMA journal_mode"),
      ["delete", "truncate", "persist", "wal"].contains(mode),
      try value(db, "PRAGMA foreign_keys") == "1",
      try value(db, "PRAGMA user_version") == "16",
      try value(db, "SELECT id FROM preferences WHERE id=1 AND protection_required IN (0,1)") == "1",
      try value(db, "PRAGMA integrity_check(1)") == "ok"
    else { throw DenotiBackupError.unavailable }

    let local = try tables(db)
    let selected = journalTables + optionalTables.filter { incoming.contains($0) }
    guard Set(selected).isSubset(of: local) else { throw DenotiBackupError.incompatible }
    // Optional sync families vary by version. Retain only local schema and category preferences.
    for name in local where name.hasPrefix("sync_") && name != "sync_category_settings" && name != "sync_schema" {
      guard name.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_") })
      else { throw DenotiBackupError.incompatible }
      try execute(db, "DELETE FROM \(name)")
    }
    if local.contains("alarm_routes") { try execute(db, "DELETE FROM alarm_routes") }
    // Invalidate local sidecars in the same transaction as the journal replacement.
    for table in ["health_days", "health_workouts", "health_import_settings"] where local.contains(table) {
      try execute(db, "DELETE FROM \(table)")
    }
    if local.contains("local_journal_generation") {
      try execute(db, "DELETE FROM local_journal_generation")
    }
    // The destination's own alarm_reset_on_delete trigger journals OS cancellation requests.
    for table in (journalTables + optionalTables).reversed() where local.contains(table) {
      try execute(db, "DELETE FROM \(table)")
    }
    for table in selected { try copy(table, from: source, to: db) }
    try execute(db, """
      CREATE TABLE IF NOT EXISTS journal_restore_policy(id INTEGER PRIMARY KEY CHECK(id=1));
      INSERT OR IGNORE INTO journal_restore_policy(id) VALUES(1);
      """)
    guard try value(db, "SELECT id FROM journal_restore_policy WHERE id=1") == "1",
      try value(db, "SELECT count(*) FROM entries") == String(entries),
      try value(db, "SELECT count(*) FROM attachments") == String(attachments),
      try value(db, "SELECT count(*) FROM attachment_bytes") == String(attachments),
      try value(db, "PRAGMA foreign_key_check") == nil,
      try value(db, "PRAGMA integrity_check(1)") == "ok"
    else { throw DenotiBackupError.unavailable }
    try execute(db, "COMMIT")
  }
}
