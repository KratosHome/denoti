import FlutterMacOS
import Foundation
import UniformTypeIdentifiers

// Shadow the picker and persistence layer. Exercise the unmodified channel
// through the real Flutter codec without touching the app container.
final class NSWindow {
  let isVisible = true
  let attachedSheet: NSWindow? = nil
}
class NSSavePanel {
  enum Response { case OK, cancel }
  var nameFieldStringValue = ""
  var isExtensionHidden = false, allowsOtherFileTypes = false
  var allowedContentTypes: [UTType] = []
  var url: URL? = FileManager.default.temporaryDirectory.appendingPathComponent("sample.denoti")
  func beginSheetModal(for: NSWindow, completionHandler: (Response) -> Void) {
    completionHandler(.OK)
  }
  func cancel(_ sender: Any?) {}
}
final class NSOpenPanel: NSSavePanel {
  var canChooseFiles = true, canChooseDirectories = false
  var canCreateDirectories = false
  var allowsMultipleSelection = false, resolvesAliases = false
  static var choice: URL? = FileManager.default.temporaryDirectory.appendingPathComponent("Journal", isDirectory: true)
  override func beginSheetModal(for window: NSWindow, completionHandler: (Response) -> Void) {
    if canChooseDirectories {
      precondition(!canChooseFiles && !allowsMultipleSelection && canCreateDirectories)
      url = Self.choice
      return completionHandler(url == nil ? .cancel : .OK)
    }
    super.beginSheetModal(for: window, completionHandler: completionHandler)
  }
}
struct Bundle {
  static let main = Bundle()
  let bundleIdentifier: String? = "app.denoti.tests"
}
enum DenotiBackupError: Error {
  case invalidBackup, invalidPassword, incompatible, tooLarge, unavailable, stale
}
struct DenotiBackupVault {
  static var data: Data?
  static var locked = false
  static var reads = 0
  static var beforeRead: (() -> Void)?
  func read() throws -> Data? {
    Self.reads += 1
    Self.beforeRead?()
    guard !Self.locked else { throw DenotiBackupError.unavailable }
    return Self.data
  }
  func save(_ data: Data) throws {
    guard !Self.locked else { throw DenotiBackupError.unavailable }
    Self.data = data
  }
  func clear() throws {
    guard !Self.locked else { throw DenotiBackupError.unavailable }
    Self.data = nil
  }
}
struct DenotiBackup {
  struct Session: Sendable {
    let source: Date
    var keychainData: Data { Data(String(source.timeIntervalSince1970).utf8) }
  }
  func resumeSession(from data: Data) throws -> Session {
    guard let date = Self.modified, Session(source: date).keychainData == data
    else { throw DenotiBackupError.stale }
    return Session(source: date)
  }
  let directory: URL
  static var modified: Date?
  static var automatic: Date?
  static var beforeCommit: (() -> Void)?
  static var writes = 0
  func lastModified() throws -> Date? { Self.modified }
  func lastAutomaticModified() throws -> Date? { Self.automatic }
  func create(password: String) throws -> Date {
    Self.writes += 1
    let date = Date(timeIntervalSince1970: 1_800_000_000 + Double(Self.writes))
    Self.modified = date
    return date
  }
  func verify(password: String) throws -> Date {
    guard password == "test", let modified = Self.modified else { throw DenotiBackupError.invalidBackup }
    return modified
  }
  func createSession(password: String) throws -> (date: Date, session: Session) {
    let date = try create(password: password)
    return (date, Session(source: date))
  }
  func verifySession(password: String) throws -> (date: Date, session: Session) {
    let date = try verify(password: password)
    return (date, Session(source: date))
  }
  func createAutomatic(session: Session, canCommit: () -> Bool) throws -> Date {
    Self.beforeCommit?()
    guard session.source == Self.modified, canCommit() else { throw DenotiBackupError.stale }
    let date = (Self.automatic ?? session.source).addingTimeInterval(600)
    Self.automatic = date
    return date
  }
  func export(expected: Int64) throws -> DenotiBackupExport { fatalError() }
  func exportAutomatic(expected: Int64) throws -> DenotiBackupExport {
    guard let date = Self.automatic, Int64(date.timeIntervalSince1970 * 1000) == expected
    else { throw DenotiBackupError.stale }
    return DenotiBackupExport()
  }
}
struct DenotiBackupExport {
  let name = "test.denoti"
  func write(to: URL) throws {}
}
struct DenotiBackupDestination: Codable, Sendable {
  let id: UUID
  let name: String
  static var unavailable = false
  static var deliveries: [String] = []
  static var beforeCommit: (() -> Void)?
  init(selecting url: URL) throws {
    id = UUID()
    if Self.unavailable { throw DenotiBackupError.unavailable }
    name = url.lastPathComponent
  }
  mutating func save(_ file: DenotiBackupExport, canCommit: () -> Bool) throws {
    Self.beforeCommit?()
    guard !Self.unavailable && canCommit() else { throw DenotiBackupError.unavailable }
    Self.deliveries.append(name)
  }
}
struct DenotiBackupImport {
  static var commits = 0
  let modified = Date()
  init(reading: URL) throws {}
  func preview(password: String) throws -> (entries: Int, attachments: Int) {
    guard password == "test" else { throw DenotiBackupError.invalidBackup }
    return (7, 3)
  }
  func restore(password: String, into: DenotiBackup) throws {
    if password == "abort" { throw DenotiBackupError.unavailable }
    guard password == "test" else { throw DenotiBackupError.invalidPassword }
    Self.commits += 1
  }
}

final class Messenger: NSObject, FlutterBinaryMessenger {
  private var handler: FlutterBinaryMessageHandler?
  func send(onChannel channel: String, message: Data?) {}
  func send(onChannel channel: String, message: Data?, binaryReply callback: FlutterBinaryReply?) {}
  func setMessageHandlerOnChannel(
    _ channel: String, binaryMessageHandler handler: FlutterBinaryMessageHandler?
  ) -> FlutterBinaryMessengerConnection {
    precondition(channel == "app.denoti.journal/backup")
    self.handler = handler
    return 1
  }
  func cleanUpConnection(_ conn: FlutterBinaryMessengerConnection) { handler = nil }
  @MainActor func invoke(_ method: String, _ args: Any?, reply: @escaping (Any?) -> Void) {
    let codec = FlutterStandardMethodCodec.sharedInstance()
    let data = codec.encode(FlutterMethodCall(methodName: method, arguments: args))
    handler!(data) { reply(codec.decodeEnvelope($0!)) }
  }
  @MainActor func call(_ method: String, _ args: Any? = nil) async -> Any? {
    await withCheckedContinuation { c in invoke(method, args) { c.resume(returning: $0) } }
  }
}

@main @MainActor struct ChannelTests {
  static func expect(_ result: Any?, _ code: String) {
    guard let error = result as? FlutterError else { fatalError("Expected error: \(code)") }
    precondition(error.code == code && error.details == nil && error.message == nil)
  }

  static func main() async {
    let suite = "app.denoti.tests.backup.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let messenger = Messenger()
    let channel = DenotiBackupChannel(defaults: defaults)
    let window = NSWindow()
    defer { withExtendedLifetime(window) {} }
    channel.register(messenger, host: window)

    func expectFlag(_ result: Any?, _ expected: Bool) {
      let value = result as! NSNumber
      precondition(CFGetTypeID(value) == CFBooleanGetTypeID() && value.boolValue == expected)
    }
    let read = "getAutomaticBackupRequested", write = "setAutomaticBackupRequested"
    expectFlag(await messenger.call(read), false)
    expect(await messenger.call(read, false), "unavailable")
    for invalid in [nil, 0, 1, 1.0, "true", ["requested": true]] as [Any?] {
      expect(await messenger.call(write, invalid), "unavailable")
    }
    precondition(defaults.persistentDomain(forName: suite)?.isEmpty ?? true)
    expectFlag(await messenger.call(write, true), true)
    let other = Messenger()
    let reopened = DenotiBackupChannel(defaults: UserDefaults(suiteName: suite)!)
    reopened.register(other, host: window)
    expectFlag(await other.call(read), true)
    expect(await other.call(write, 0), "unavailable")
    expectFlag(await messenger.call(read), true)
    expectFlag(await other.call(write, false), false)
    reopened.disconnect()
    expectFlag(await messenger.call(read), false)
    precondition(DenotiBackup.writes == 0 && DenotiBackupImport.commits == 0)

    func create(_ expected: Any) async -> Any? {
      await messenger.call("create", ["password": "test", "expected": expected])
    }
    expect(await messenger.call("create", ["password": "test"]), "unavailable")
    for invalid in [false, "123", 1.5] as [Any] {
      expect(await create(invalid), "unavailable")
    }
    let first = await create(NSNull()) as! Int64
    expect(await create(NSNull()), "stale")
    expect(await create(first - 1), "stale")
    precondition(DenotiBackup.writes == 1)
    let second = await create(first) as! Int64
    precondition(second > first && DenotiBackup.writes == 2)
    DenotiBackup.modified = nil
    expect(await create(second), "stale")
    precondition(DenotiBackup.writes == 2 && DenotiBackup.modified == nil)

    let automatic = "createAutomatic", stamp = "lastAutomaticModified", end = "endAutomaticSession"
    let resume = "resumeAutomaticSession", schedule = "scheduleAutomaticBackup"
    func expectResume(_ expected: Int64?) async {
      let value = await messenger.call(resume)
      if let expected { precondition(value as? Int64 == expected) }
      else { precondition(value == nil) }
    }
    func confirmed(_ value: Any?, saved: Bool = true) -> Int64 {
      let info = value as! [String: Any]
      precondition(info.count == 2 && info["keySaved"] as? Bool == saved)
      return info["modified"] as! Int64
    }
    let enable: [String: Any] = ["password": "test", "automatic": true]
    let createEnabled = enable.merging(["expected": NSNull()]) { _, value in value }
    expect(await messenger.call("create", createEnabled), "stale")
    expect(await messenger.call("verify", enable), "stale")
    expect(await messenger.call(automatic), "stale")
    await expectResume(nil)
    expectFlag(await messenger.call(write, true), true)
    await expectResume(nil)
    precondition(DenotiBackupVault.reads == 0)
    for method in [automatic, stamp, end, resume] {
      expect(await messenger.call(method, ["unexpected": true]), "unavailable")
    }
    for arg in [0, 1, "true", NSNull()] as [Any] {
      var invalid = createEnabled
      invalid["automatic"] = arg
      expect(await messenger.call("create", invalid), "unavailable")
    }
    precondition(DenotiBackup.writes == 2)
    let missing = await messenger.call(stamp)
    precondition(missing == nil)
    expect(await messenger.call(automatic), "stale")
    DenotiBackupVault.locked = true
    let manualDate = confirmed(await messenger.call("create", createEnabled), saved: false)
    expect(await messenger.call(automatic), "stale")
    DenotiBackupVault.locked = false
    let verifiedDate = confirmed(await messenger.call("verify", enable))
    precondition(verifiedDate == manualDate && DenotiBackupVault.data != nil)
    for invalid in [false, 1.5, "123", -1, 0] as [Any] {
      expect(await messenger.call(schedule, invalid), "stale")
    }
    _ = await messenger.call(schedule, manualDate)
    _ = await messenger.call(end)
    expect(await messenger.call(automatic), "stale")
    DenotiBackupVault.locked = true
    expect(await messenger.call(resume), "keychain")
    DenotiBackupVault.locked = false
    await expectResume(manualDate)
    let autoDate = await messenger.call(automatic) as! Int64
    _ = await messenger.call(end)
    await expectResume(0)
    let last = await messenger.call(stamp)
    precondition(last as? Int64 == autoDate && autoDate > manualDate && DenotiBackup.writes == 3)
    expect(await messenger.call("exportAutomatic", ["expected": autoDate - 1]), "stale")
    expect(await messenger.call("exportAutomatic", ["expected": true]), "unavailable")
    let exported = await messenger.call("exportAutomatic", ["expected": autoDate])
    precondition(exported as? String == "sample.denoti")
    _ = await messenger.call(end)
    expect(await messenger.call(automatic), "stale")
    _ = await messenger.call("verify", ["password": "test"])
    expect(await messenger.call(automatic), "stale")
    expect(await messenger.call("verify", ["password": "bad", "automatic": true]), "invalidBackup")
    expect(await messenger.call(automatic), "stale")

    // A lock while deriving the key must prevent a late successful verification from rearming it.
    await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
      messenger.invoke("verify", enable) { result in
        expect(result, "stale")
        c.resume()
      }
      messenger.invoke(end, nil) { precondition($0 == nil) }
    }
    expect(await messenger.call(automatic), "stale")
    func arm() async {
      let result = confirmed(await messenger.call("verify", enable))
      precondition(result == manualDate)
    }
    DenotiBackupVault.beforeRead = {
      DispatchQueue.main.sync { messenger.invoke(end, nil) { precondition($0 == nil) } }
    }
    await expectResume(nil)
    DenotiBackupVault.beforeRead = nil
    expect(await messenger.call(automatic), "stale")
    DenotiBackupVault.data = Data([0])
    await expectResume(nil)
    DenotiBackupVault.data = nil
    await expectResume(nil)
    await arm()
    reopened.register(other, host: window)
    expect(await other.call(automatic), "stale")
    // Turning the setting off in another window must also stop an already staged write.
    DenotiBackup.beforeCommit = {
      DispatchQueue.main.sync {
        other.invoke(write, false) { expectFlag($0, false) }
      }
    }
    expect(await messenger.call(automatic), "stale")
    DenotiBackup.beforeCommit = nil
    expectFlag(await other.call(read), false)
    precondition(DenotiBackupVault.data == nil)
    expectFlag(await other.call(write, true), true)
    await expectResume(nil)
    expect(await messenger.call(automatic), "stale")
    let unchanged = await messenger.call(stamp)
    precondition(unchanged as? Int64 == autoDate)
    reopened.disconnect()
    await arm()
    DenotiBackupVault.locked = true
    expect(await messenger.call(write, false), "keyRemoval")
    expect(await messenger.call(write, true), "keyRemoval")
    await expectResume(nil)
    expect(await messenger.call(automatic), "stale")
    DenotiBackupVault.locked = false
    expectFlag(await messenger.call(read), false)
    precondition(DenotiBackupVault.data == nil)
    expectFlag(await messenger.call(write, true), true)
    await arm()
    _ = await messenger.call(schedule, manualDate)
    channel.disconnect()
    channel.register(messenger, host: window)
    expect(await messenger.call(automatic), "stale")
    await expectResume(manualDate)
    let newer = await messenger.call(automatic) as! Int64
    precondition(newer > autoDate)
    let preferences = defaults.persistentDomain(forName: suite)!
    precondition(preferences.count == 2 && preferences.values.allSatisfy { $0 is Bool })
    let getFolder = "getAutomaticBackupFolder", chooseFolder = "chooseAutomaticBackupFolder"
    let removeFolder = "removeAutomaticBackupFolder", saveFolder = "saveAutomaticBackupToFolder"
    for method in [getFolder, chooseFolder, removeFolder, saveFolder] {
      expect(await messenger.call(method, ["path": "/not-allowed"]), "unavailable")
    }
    @discardableResult
    func expectFolder(_ result: Any?, pending: Bool, name: String = "Journal",
                      saved: Bool = false) -> Int64? {
      let info = result as! [String: Any]
      let savedAt = info["lastSavedAt"] as? Int64
      precondition(info.count == (saved ? 3 : 2) && info["name"] as? String == name)
      precondition((savedAt != nil) == saved)
      expectFlag(info["pending"], pending)
      return savedAt
    }
    let local = await messenger.call(getFolder)
    precondition(local == nil)
    expectFolder(await messenger.call(chooseFolder), pending: false)
    expectFolder(await messenger.call(saveFolder), pending: false)
    precondition(DenotiBackupDestination.deliveries.isEmpty)
    let choice = NSOpenPanel.choice
    NSOpenPanel.choice = nil
    let cancelled = await messenger.call(chooseFolder)
    precondition(cancelled == nil)
    NSOpenPanel.choice = choice
    DenotiBackupDestination.unavailable = true
    expect(await messenger.call(chooseFolder), "unavailable")
    expectFolder(await messenger.call(getFolder), pending: false)
    let localDate = await messenger.call(automatic) as! Int64
    expectFolder(await messenger.call(saveFolder), pending: true)
    let afterFailure = await messenger.call(stamp) as! Int64
    precondition(afterFailure == localDate && DenotiBackupDestination.deliveries.isEmpty)
    channel.disconnect()
    channel.register(messenger, host: window)
    expectFolder(await messenger.call(getFolder), pending: true)
    expect(await messenger.call(saveFolder), "stale")
    await expectResume(0)
    DenotiBackupDestination.unavailable = false
    let started = Int64(Date().timeIntervalSince1970 * 1000)
    let delivered = expectFolder(await messenger.call(saveFolder), pending: false, saved: true)!
    precondition(delivered >= started && delivered <= Int64(Date().timeIntervalSince1970 * 1000))
    let idle = expectFolder(await messenger.call(saveFolder), pending: false, saved: true)
    precondition(idle == delivered)
    precondition(DenotiBackupDestination.deliveries == ["Journal"])
    _ = await messenger.call(automatic)
    DenotiBackupDestination.unavailable = true
    let failed = expectFolder(await messenger.call(saveFolder), pending: true, saved: true)
    precondition(failed == delivered)
    channel.disconnect()
    channel.register(messenger, host: window)
    let remembered = expectFolder(await messenger.call(getFolder), pending: true, saved: true)
    precondition(remembered == delivered)
    await expectResume(0)
    DenotiBackupDestination.unavailable = false
    NSOpenPanel.choice = choice?.appendingPathComponent("Other", isDirectory: true)
    expectFolder(await messenger.call(chooseFolder), pending: false, name: "Other")
    expectFolder(await messenger.call(saveFolder), pending: false, name: "Other")
    precondition(DenotiBackupDestination.deliveries == ["Journal"])
    _ = await messenger.call(automatic)
    // Simulate an unresponsive provider. Detach and write to another folder
    // before allowing the cancelled write to complete.
    let release = DispatchSemaphore(value: 0)
    await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
      DenotiBackupDestination.beforeCommit = {
        DispatchQueue.main.async {
          DenotiBackupDestination.beforeCommit = nil
          Task { @MainActor in
            expectFlag(await messenger.call(removeFolder), true)
            let detached = await messenger.call(getFolder)
            precondition(detached == nil && DenotiBackupDestination.deliveries == ["Journal"])
            NSOpenPanel.choice = choice
            expectFolder(await messenger.call(chooseFolder), pending: false)
            _ = await messenger.call(automatic)
            expectFolder(await messenger.call(saveFolder), pending: false, saved: true)
            release.signal()
          }
        }
        precondition(release.wait(timeout: .now() + 10) == .success)
      }
      messenger.invoke(saveFolder, nil) { _ in done.resume() }
    }
    precondition(DenotiBackupDestination.deliveries == ["Journal", "Journal"])
    expectFolder(await messenger.call(getFolder), pending: false, saved: true)
    expectFlag(await messenger.call(write, false), false)
    let off = await messenger.call(getFolder)
    precondition(off == nil)
    expect(await messenger.call(chooseFolder), "stale")
    expectFlag(await messenger.call(write, true), true)
    await arm()
    expectFolder(await messenger.call(chooseFolder), pending: false)

    func pick() async -> String {
      let reply = await messenger.call("pickImport") as! [String: Any]
      precondition(reply.count == 3 && reply["name"] as? String == "sample.denoti")
      return reply["id"] as! String
    }
    var id = await pick()
    func preview() async {
      let counts = await messenger.call("previewImport", ["id": id, "password": "test"])
      precondition(counts as? [String: Int] == ["entries": 7, "attachments": 3])
    }
    func request(_ password: String = "test") -> [String: Any] {
      ["id": id, "password": password, "confirmed": true]
    }
    expect(await messenger.call("restoreImport", request()), "stale")
    expect(await messenger.call("previewImport", ["id": id, "password": "bad"]), "invalidBackup")
    expect(await messenger.call("restoreImport", request()), "stale")
    await preview()
    for invalid in [false, 1, "true", NSNull()] as [Any] {
      var args = request()
      args["confirmed"] = invalid
      expect(await messenger.call("restoreImport", args), "unavailable")
    }
    var args = request()
    args.removeValue(forKey: "confirmed")
    expect(await messenger.call("restoreImport", args), "unavailable")
    args = request()
    args["path"] = "/ignored"
    expect(await messenger.call("restoreImport", args), "unavailable")
    // A failed recheck invalidates an earlier successful preview.
    expect(await messenger.call("previewImport", ["id": id, "password": "wrong"]), "invalidBackup")
    expect(await messenger.call("restoreImport", request()), "stale")
    await preview()
    let obsolete = request()
    id = await pick()
    await preview()
    expect(await messenger.call("restoreImport", obsolete), "stale")
    _ = await messenger.call("discardImport", ["id": id])
    expect(await messenger.call("restoreImport", request()), "stale")
    id = await pick()
    await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
      messenger.invoke("previewImport", ["id": id, "password": "test"]) { result in
        expect(result, "stale")
        c.resume()
      }
      messenger.invoke("discardImport", ["id": id]) { precondition($0 == nil) }
    }
    expect(await messenger.call("restoreImport", request()), "stale")
    id = await pick()
    await preview()
    expect(await messenger.call("restoreImport", request("bad")), "invalidPassword")
    expect(await messenger.call(automatic), "stale")
    expect(await messenger.call("restoreImport", request("abort")), "restoreFailed")
    precondition(DenotiBackupImport.commits == 0)

    await arm()
    await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
      messenger.invoke("restoreImport", request()) { result in
        precondition(result as? Bool == true)
        c.resume()
      }
      messenger.invoke("restoreImport", request()) { expect($0, "busy") }
      messenger.invoke("discardImport", ["id": id]) { expect($0, "busy") }
    }
    expect(await messenger.call("restoreImport", request()), "stale")
    expect(await messenger.call(automatic), "stale")
    precondition(DenotiBackupImport.commits == 1)
    let reset = await messenger.call(getFolder)
    precondition(reset == nil)
    expectFlag(await messenger.call(read), true)
    await expectResume(nil)
    precondition(DenotiBackupVault.data == nil)
    id = await pick()
    await preview()
    await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
      messenger.invoke("restoreImport", request()) { result in
        precondition(result as? Bool == true)
        c.resume()
      }
      channel.disconnect()
    }
    precondition(DenotiBackupImport.commits == 2)
    print("Backup channel preference, confirmation, retry, discard and commit checks passed")
  }
}
