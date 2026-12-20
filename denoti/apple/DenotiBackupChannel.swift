import Foundation
#if os(iOS)
import Flutter
#else
import FlutterMacOS
#endif

enum DenotiBackupChannel {
  // All windows share one archive. Keep SQLite, password derivation and
  // verification off the platform thread and serialize replacements.
  private static let queue = DispatchQueue(label: "app.denoti.journal.backup", qos: .userInitiated)

  @MainActor
  static func register(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "app.denoti.journal/backup", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let method = call.method
      guard ["lastModified", "create", "verify"].contains(method) else {
        return result(FlutterMethodNotImplemented)
      }
      let arguments = call.arguments as? [String: Any]
      queue.async {
        do {
          let value = try perform(method, arguments: arguments)
          DispatchQueue.main.async { result(value) }
        } catch {
          let code: String
          switch error {
          case DenotiBackupError.tooLarge: code = "tooLarge"
          case DenotiBackupError.invalidBackup: code = "invalidBackup"
          case DenotiBackupError.invalidPassword: code = "invalidPassword"
          default: code = "unavailable"
          }
          DispatchQueue.main.async { result(FlutterError(code: code, message: nil, details: nil)) }
        }
      }
    }
  }

  // Match path_provider_foundation. Never accept a database or archive path
  // from the method channel.
  private static func perform(_ method: String, arguments: [String: Any]?) throws -> Int64? {
    guard var directory = FileManager.default.urls(
      for: .applicationSupportDirectory, in: .userDomainMask
    ).first else { throw DenotiBackupError.unavailable }
    #if os(macOS)
    guard let id = Bundle.main.bundleIdentifier else { throw DenotiBackupError.unavailable }
    directory.appendPathComponent(id, isDirectory: true)
    #endif
    let archive = DenotiBackup(directory: directory)
    func milliseconds(_ date: Date) -> Int64 { Int64(date.timeIntervalSince1970 * 1000) }
    if method == "lastModified" { return try archive.lastModified().map(milliseconds) }
    guard let password = arguments?["password"] as? String else {
      throw DenotiBackupError.invalidPassword
    }
    if method == "verify" { return try milliseconds(archive.verify(password: password)) }
    // Do not overwrite a copy created or changed since the page was opened.
    let existing = try archive.lastModified().map(milliseconds)
    guard let expected = arguments?["expected"],
          (existing == nil && expected is NSNull) ||
            (existing != nil && expected as? Int64 == existing)
    else { throw DenotiBackupError.unavailable }
    return try milliseconds(archive.create(password: password))
  }
}
