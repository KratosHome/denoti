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
  var allowsMultipleSelection = false, resolvesAliases = false
}
struct Bundle {
  static let main = Bundle()
  let bundleIdentifier: String? = "app.denoti.tests"
}
enum DenotiBackupError: Error {
  case invalidBackup, invalidPassword, incompatible, tooLarge, unavailable, stale
}
struct DenotiBackup {
  let directory: URL
  static var modified: Date?
  static var writes = 0
  func lastModified() throws -> Date? { Self.modified }
  func create(password: String) throws -> Date {
    Self.writes += 1
    let date = Date(timeIntervalSince1970: 1_800_000_000 + Double(Self.writes))
    Self.modified = date
    return date
  }
  func verify(password: String) throws -> Date { fatalError() }
  func export(expected: Int64) throws -> DenotiBackupExport { fatalError() }
}
struct DenotiBackupExport {
  let name = "test.denoti"
  func write(to: URL) throws { fatalError() }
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
    expect(await messenger.call("restoreImport", request("abort")), "restoreFailed")
    precondition(DenotiBackupImport.commits == 0)

    await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
      messenger.invoke("restoreImport", request()) { result in
        precondition(result as? Bool == true)
        c.resume()
      }
      messenger.invoke("restoreImport", request()) { expect($0, "busy") }
      messenger.invoke("discardImport", ["id": id]) { expect($0, "busy") }
    }
    expect(await messenger.call("restoreImport", request()), "stale")
    precondition(DenotiBackupImport.commits == 1)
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
