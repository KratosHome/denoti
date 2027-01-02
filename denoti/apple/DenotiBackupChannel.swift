import Foundation
import UniformTypeIdentifiers
#if os(iOS)
import Flutter
import UIKit
#else
import Cocoa
import FlutterMacOS
#endif

// Only the final publish competes with cancellation. The database snapshot,
// encryption and test restore never hold the lock needed by the main thread.
private final class AutomaticBackupPermit: @unchecked Sendable {
  private let lock = NSLock()
  private var valid = true

  var isValid: Bool {
    lock.lock()
    defer { lock.unlock() }
    return valid
  }

  func cancel() {
    lock.lock()
    valid = false
    lock.unlock()
  }

  func save(_ session: DenotiBackup.Session, to archive: DenotiBackup) throws -> Date {
    var publishing = false
    defer { if publishing { lock.unlock() } }
    return try archive.createAutomatic(session: session) {
      lock.lock()
      publishing = true
      return valid
    }
  }
}

// The bookmark stays native. A pending delivery identifies a verified local
// file, so changing folders never sends an older snapshot to the new location.
private struct BackupFolder: Codable, Sendable {
  var destination: DenotiBackupDestination
  var pending: Int64?
  var lastSavedAt: Int64?

  var status: [String: Any] {
    var value: [String: Any] = ["name": destination.name, "pending": pending != nil]
    value["lastSavedAt"] = lastSavedAt
    return value
  }
}

@MainActor
final class DenotiBackupChannel: NSObject {
  // All windows share one archive. Keep SQLite, password derivation and
  // verification off the platform thread and serialize replacements.
  private static let queue = DispatchQueue(label: "app.denoti.journal.backup", qos: .userInitiated)
  private static let automaticBackupKey = "app.denoti.journal.automaticBackupRequested"
  // Only non-secret state belongs here. False means deletion needs a retry.
  private static let enrolledKey = "app.denoti.journal.automaticBackupEnrolled"
  private static let deadlineKey = "app.denoti.journal.automaticBackupDeadline"
  private static let folderKey = "app.denoti.journal.automaticBackupFolder"
  // Serialize writes within one selection. A stalled provider must not block
  // the next folder after the user disconnects the old one.
  private struct FolderDelivery {
    let queue = DispatchQueue(label: "app.denoti.journal.backup.folder", qos: .utility)
    let permit = AutomaticBackupPermit()
  }
  private static var delivery = FolderDelivery() {
    willSet { delivery.permit.cancel() }
  }
  private static let windows = NSHashTable<DenotiBackupChannel>.weakObjects()
  private let defaults: UserDefaults
  private var permit = AutomaticBackupPermit()
  private var session: DenotiBackup.Session?
  private var automaticRequested: Bool { defaults.bool(forKey: Self.automaticBackupKey) }
  private var enrolled: Bool? { defaults.object(forKey: Self.enrolledKey) as? Bool }
  private var deadline: Int64 { (defaults.object(forKey: Self.deadlineKey) as? NSNumber)?.int64Value ?? 0 }

  #if os(iOS)
  typealias Host = UIViewController
  private weak var picker: UIDocumentPickerViewController?
  private var exportFolder: URL?
  #else
  typealias Host = NSWindow
  private weak var panel: NSSavePanel?
  #endif
  private weak var host: Host?
  private var channel: FlutterMethodChannel?
  private var pending: FlutterResult?
  private var generation = 0
  private var selection: (id: String, file: DenotiBackupImport, previewed: Bool)?
  private var restoring = false
  private var choosingFolder = false

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    super.init()
  }

  func register(_ messenger: FlutterBinaryMessenger, host: Host) {
    Self.windows.add(self)
    self.host = host
    let bridge = FlutterMethodChannel(
      name: "app.denoti.journal/backup", binaryMessenger: messenger)
    channel = bridge
    bridge.setMethodCallHandler { [weak self] call, reply in
      let method = call.method
      let arguments = call.arguments as? [String: Any]
      guard let self else { return reply(Self.failure(DenotiBackupError.unavailable)) }
      if method == "endAutomaticSession" {
        guard call.arguments == nil else { return reply(Self.failure(DenotiBackupError.unavailable)) }
        self.endAutomaticSession()
        return reply(nil)
      }
      guard !self.restoring else {
        return reply(FlutterError(code: "busy", message: nil, details: nil))
      }
      if method == "getAutomaticBackupRequested" {
        guard call.arguments == nil else { return reply(Self.failure(DenotiBackupError.unavailable)) }
        if self.enrolled == false { return self.clearKey(reply) }
        return reply(self.automaticRequested)
      }
      if method == "setAutomaticBackupRequested" {
        guard let requested = call.arguments as? NSNumber,
              CFGetTypeID(requested) == CFBooleanGetTypeID()
        else { return reply(Self.failure(DenotiBackupError.unavailable)) }
        if requested.boolValue && self.enrolled == false {
          return reply(FlutterError(code: "keyRemoval", message: nil, details: nil))
        }
        self.defaults.set(requested.boolValue, forKey: Self.automaticBackupKey)
        if !requested.boolValue {
          Self.endAllAutomaticSessions()
          self.removeFolder()
          return self.clearKey(reply)
        }
        return reply(self.automaticRequested)
      }
      if method == "resumeAutomaticSession" {
        guard call.arguments == nil else { return reply(Self.failure(DenotiBackupError.unavailable)) }
        return self.resumeAutomaticSession(reply)
      }
      if method == "scheduleAutomaticBackup" {
        guard let number = call.arguments as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID(),
              let deadline = call.arguments as? Int64, deadline > 0,
              self.automaticRequested, self.session != nil
        else { return reply(Self.failure(DenotiBackupError.stale)) }
        self.defaults.set(deadline, forKey: Self.deadlineKey)
        return reply(nil)
      }
      if method == "createAutomatic" {
        guard call.arguments == nil else { return reply(Self.failure(DenotiBackupError.unavailable)) }
        return self.createAutomatic(reply)
      }
      if ["getAutomaticBackupFolder", "chooseAutomaticBackupFolder",
          "removeAutomaticBackupFolder", "saveAutomaticBackupToFolder"].contains(method) {
        guard call.arguments == nil else { return reply(Self.failure(DenotiBackupError.unavailable)) }
        return self.folderRequest(method, reply)
      }
      if method == "discardImport" {
        guard arguments?.count == 1, let id = arguments?["id"] as? String,
              self.selection?.id == id else { return reply(Self.failure(DenotiBackupError.stale)) }
        self.selection = nil
        return reply(nil)
      }
      if ["pickImport", "previewImport", "restoreImport", "export", "exportAutomatic"].contains(method) {
        guard self.pending == nil else {
          return reply(FlutterError(code: "busy", message: nil, details: nil))
        }
        self.pending = reply
        if method == "pickImport", call.arguments == nil {
          self.selection = nil
          self.pickImport()
        } else if method == "previewImport", arguments?.count == 2,
                  let id = arguments?["id"] as? String, let password = arguments?["password"] as? String {
          self.previewImport(id: id, password: password)
        } else if method == "restoreImport", arguments?.count == 3,
                  let id = arguments?["id"] as? String, let password = arguments?["password"] as? String,
                  let confirmed = arguments?["confirmed"] as? NSNumber,
                  CFGetTypeID(confirmed) == CFBooleanGetTypeID(), confirmed.boolValue {
          self.restoreImport(id: id, password: password)
        } else if method == "export" || method == "exportAutomatic", arguments?.count == 1,
                  let number = arguments?["expected"] as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID(),
                  let expected = arguments?["expected"] as? Int64 {
          self.export(expected: expected, automatic: method == "exportAutomatic")
        } else {
          self.finish(Self.failure(DenotiBackupError.unavailable))
        }
        return
      }
      guard ["lastModified", "lastAutomaticModified", "create", "verify"].contains(method) else {
        return reply(FlutterMethodNotImplemented)
      }
      if method == "lastModified" || method == "lastAutomaticModified" {
        guard call.arguments == nil else { return reply(Self.failure(DenotiBackupError.unavailable)) }
      }
      var input = arguments
      let arm: Bool
      if let flag = input?.removeValue(forKey: "automatic") {
        guard let value = flag as? NSNumber, CFGetTypeID(value) == CFBooleanGetTypeID()
        else { return reply(Self.failure(DenotiBackupError.unavailable)) }
        arm = value.boolValue
      } else {
        arm = false
      }
      if arm && !self.automaticRequested { return reply(Self.failure(DenotiBackupError.stale)) }
      let permit = self.permit
      Self.queue.async { [input] in
        do {
          let (stamp, session) = try Self.perform(method, arguments: input, arm: arm)
          // A successful manual operation remains successful if Keychain is locked.
          let saved = session.map { value in
            permit.isValid && (try? DenotiBackupVault().save(value.keychainData)) != nil
          } ?? false
          DispatchQueue.main.async {
            if let session, let stamp {
              guard self.permit === permit, self.automaticRequested
              else { return reply(Self.failure(DenotiBackupError.stale)) }
              self.endAutomaticSession()
              if saved {
                self.defaults.set(true, forKey: Self.enrolledKey)
                self.session = session
              }
              return reply(["modified": stamp, "keySaved": saved] as [String: Any])
            } else if method == "create" {
              Self.endAllAutomaticSessions()
              if self.enrolled != nil { self.clearKey() }
            }
            reply(stamp)
          }
        } catch {
          DispatchQueue.main.async { reply(Self.failure(error)) }
        }
      }
    }
  }

  private func clearKey(_ reply: FlutterResult? = nil) {
    defaults.set(false, forKey: Self.enrolledKey)
    defaults.removeObject(forKey: Self.deadlineKey)
    Self.queue.async {
      let removed = (try? DenotiBackupVault().clear()) != nil
      DispatchQueue.main.async {
        if removed {
          if self.enrolled == false { self.defaults.removeObject(forKey: Self.enrolledKey) }
          reply?(self.automaticRequested)
        } else {
          reply?(FlutterError(code: "keyRemoval", message: nil, details: nil))
        }
      }
    }
  }

  private func resumeAutomaticSession(_ reply: @escaping FlutterResult) {
    guard automaticRequested, enrolled == true else { return reply(nil) }
    let permit = self.permit
    Self.queue.async {
      let restored = Result { () throws -> DenotiBackup.Session? in
        guard permit.isValid, let data = try DenotiBackupVault().read() else { return nil }
        return try Self.archive().resumeSession(from: data)
      }
      DispatchQueue.main.async {
        guard self.permit === permit, self.automaticRequested, self.enrolled == true
        else { return reply(nil) }
        switch restored {
        case .success(let session):
          self.session = session
          reply(session == nil ? nil : self.deadline)
        case .failure(DenotiBackupError.stale):
          self.endAutomaticSession()
          reply(nil)
        case .failure:
          reply(FlutterError(code: "keychain", message: nil, details: nil))
        }
      }
    }
  }

  private func endAutomaticSession() {
    if choosingFolder { cancelFolderPicker() }
    permit.cancel()
    permit = AutomaticBackupPermit()
    session = nil
  }

  private static func endAllAutomaticSessions() {
    for window in windows.allObjects { window.endAutomaticSession() }
  }

  private func createAutomatic(_ reply: @escaping FlutterResult) {
    guard automaticRequested, let session else { return reply(Self.failure(DenotiBackupError.stale)) }
    let permit = self.permit
    let scheduled = deadline
    let destination = Self.delivery.permit
    Self.queue.async {
      do {
        let date = try permit.save(session, to: Self.archive())
        DispatchQueue.main.async {
          if self.permit === permit && self.deadline == scheduled {
            self.defaults.removeObject(forKey: Self.deadlineKey)
          }
          let stamp = Int64(date.timeIntervalSince1970 * 1000)
          if destination === Self.delivery.permit, var folder = try? self.readFolder() {
            folder.pending = stamp
            try? self.storeFolder(folder)
          }
          reply(stamp)
        }
      } catch {
        DispatchQueue.main.async {
          if case DenotiBackupError.stale = error, self.permit === permit { self.endAutomaticSession() }
          reply(Self.failure(error))
        }
      }
    }
  }

  private static func failure(_ error: Error) -> FlutterError {
    let code: String
    switch error {
    case DenotiBackupError.tooLarge: code = "tooLarge"
    case DenotiBackupError.incompatible: code = "incompatible"
    case DenotiBackupError.invalidBackup: code = "invalidBackup"
    case DenotiBackupError.invalidPassword: code = "invalidPassword"
    case DenotiBackupError.stale: code = "stale"
    default: code = "unavailable"
    }
    return FlutterError(code: code, message: nil, details: nil)
  }

  // Match path_provider_foundation. Never accept a database or archive path
  // from the method channel.
  nonisolated private static func archive() throws -> DenotiBackup {
    guard var directory = FileManager.default.urls(
      for: .applicationSupportDirectory, in: .userDomainMask
    ).first else { throw DenotiBackupError.unavailable }
    #if os(macOS)
    guard let id = Bundle.main.bundleIdentifier else { throw DenotiBackupError.unavailable }
    directory.appendPathComponent(id, isDirectory: true)
    #endif
    return DenotiBackup(directory: directory)
  }

  nonisolated private static func perform(_ method: String, arguments: [String: Any]?, arm: Bool)
    throws -> (Int64?, DenotiBackup.Session?)
  {
    let archive = try archive()
    func milliseconds(_ date: Date) -> Int64 { Int64(date.timeIntervalSince1970 * 1000) }
    if method == "lastModified" { return (try archive.lastModified().map(milliseconds), nil) }
    if method == "lastAutomaticModified" { return (try archive.lastAutomaticModified().map(milliseconds), nil) }
    guard let password = arguments?["password"] as? String else {
      throw DenotiBackupError.invalidPassword
    }
    if method == "verify" {
      guard arguments?.count == 1 else { throw DenotiBackupError.unavailable }
      if !arm { return (try milliseconds(archive.verify(password: password)), nil) }
      let verified = try archive.verifySession(password: password)
      return (milliseconds(verified.date), verified.session)
    }
    guard arguments?.count == 2, let expected = arguments?["expected"]
    else { throw DenotiBackupError.unavailable }
    let stamp: Int64?
    if expected is NSNull {
      stamp = nil
    } else {
      guard let number = expected as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID(),
            let value = expected as? Int64 else { throw DenotiBackupError.unavailable }
      stamp = value
    }
    // A different copy requires a fresh user decision before replacement.
    guard try archive.lastModified().map(milliseconds) == stamp else { throw DenotiBackupError.stale }
    if !arm { return (try milliseconds(archive.create(password: password)), nil) }
    let created = try archive.createSession(password: password)
    return (milliseconds(created.date), created.session)
  }

  private func readFolder() throws -> BackupFolder? {
    guard let data = defaults.data(forKey: Self.folderKey) else { return nil }
    return try PropertyListDecoder().decode(BackupFolder.self, from: data)
  }

  private func storeFolder(_ folder: BackupFolder) throws {
    let data = try PropertyListEncoder().encode(folder)
    defaults.set(data, forKey: Self.folderKey)
  }

  private func removeFolder() {
    Self.delivery = FolderDelivery()
    defaults.removeObject(forKey: Self.folderKey)
  }

  private func folderRequest(_ method: String, _ reply: @escaping FlutterResult) {
    do {
      switch method {
      case "getAutomaticBackupFolder":
        reply(try readFolder()?.status)
      case "removeAutomaticBackupFolder":
        if choosingFolder { cancelFolderPicker() }
        removeFolder()
        reply(true)
      case "chooseAutomaticBackupFolder":
        guard automaticRequested else { throw DenotiBackupError.stale }
        guard pending == nil else {
          return reply(FlutterError(code: "busy", message: nil, details: nil))
        }
        pending = reply
        choosingFolder = true
        pickFolder()
      default:
        guard automaticRequested, session != nil else { throw DenotiBackupError.stale }
        let folder = try readFolder()
        guard let stamp = folder?.pending else { return reply(folder?.status) }
        deliver(stamp, reply)
      }
    } catch { reply(Self.failure(error)) }
  }

  // File providers can be slow or offline. They must not hold up local backup
  // creation, Keychain operations or the journal itself.
  private func deliver(_ stamp: Int64, _ reply: @escaping FlutterResult) {
    let permit = self.permit
    let target = Self.delivery.permit
    Self.delivery.queue.async {
      let current = DispatchQueue.main.sync { try? self.readFolder() }
      guard var folder = current, folder.pending == stamp, target.isValid, permit.isValid else {
        return DispatchQueue.main.async { reply(current?.status) }
      }
      do {
        let file = try Self.archive().exportAutomatic(expected: stamp)
        try folder.destination.save(file) { target.isValid && permit.isValid }
        // A retry may deliver an older snapshot hours after local creation.
        let savedAt = Int64(Date().timeIntervalSince1970 * 1000)
        let updated = folder.destination
        DispatchQueue.main.sync {
          do {
            guard target === Self.delivery.permit, var latest = try self.readFolder(),
                  latest.destination.id == updated.id else { return reply(nil) }
            latest.destination = updated
            latest.lastSavedAt = savedAt
            if latest.pending == stamp { latest.pending = nil }
            try self.storeFolder(latest)
            reply(latest.status)
          } catch { reply(Self.failure(error)) }
        }
      } catch {
        DispatchQueue.main.async {
          reply(target.isValid ? current?.status : nil)
        }
      }
    }
  }

  private func pickFolder() {
    #if os(iOS)
    present(UIDocumentPickerViewController(forOpeningContentTypes: [.folder], asCopy: false))
    #else
    guard let host, host.isVisible, host.attachedSheet == nil else {
      return finish(FlutterError(code: "busy", message: nil, details: nil))
    }
    let token = generation
    let panel = NSOpenPanel()
    self.panel = panel
    panel.canChooseFiles = false
    panel.canChooseDirectories = true
    panel.canCreateDirectories = true
    panel.allowsMultipleSelection = false
    panel.resolvesAliases = false
    panel.beginSheetModal(for: host) { response in
      guard self.generation == token else { return }
      guard response == .OK, let url = panel.url else { return self.finish(nil) }
      self.acceptFolder(url)
    }
    #endif
  }

  private func cancelFolderPicker() {
    #if os(iOS)
    picker?.dismiss(animated: false)
    #else
    panel?.cancel(nil)
    #endif
    if choosingFolder { finish(nil) }
  }

  private func acceptFolder(_ url: URL) {
    let token = generation
    let target = Self.delivery.permit
    DispatchQueue.global(qos: .userInitiated).async {
      let selection = Result { try DenotiBackupDestination(selecting: url) }
      DispatchQueue.main.async {
        guard self.generation == token else { return }
        do {
          guard target === Self.delivery.permit, self.automaticRequested else { throw DenotiBackupError.stale }
          let folder = BackupFolder(destination: try selection.get())
          try self.storeFolder(folder)
          Self.delivery = FolderDelivery()
          self.finish(folder.status)
        } catch { self.finish(Self.failure(error)) }
      }
    }
  }

  private func pickImport() {
    guard let type = UTType(filenameExtension: "denoti") else {
      return finish(Self.failure(DenotiBackupError.unavailable))
    }
    #if os(iOS)
    present(UIDocumentPickerViewController(forOpeningContentTypes: [type], asCopy: false))
    #else
    guard let host, host.isVisible, host.attachedSheet == nil else {
      return finish(FlutterError(code: "busy", message: nil, details: nil))
    }
    let token = generation
    let panel = NSOpenPanel()
    self.panel = panel
    panel.allowedContentTypes = [type]
    panel.canChooseFiles = true
    panel.canChooseDirectories = false
    panel.allowsMultipleSelection = false
    panel.resolvesAliases = false
    panel.beginSheetModal(for: host) { response in
      guard self.generation == token else { return }
      guard response == .OK, let url = panel.url else { return self.finish(nil) }
      self.readImport(url)
    }
    #endif
  }

  // Hold file-provider access only long enough to freeze the encrypted bytes.
  nonisolated private static func readSelection(_ url: URL) throws -> DenotiBackupImport {
    guard url.isFileURL, url.pathExtension.lowercased() == "denoti",
          !url.lastPathComponent.unicodeScalars.contains(where: {
            $0.properties.isBidiControl || $0.properties.generalCategory == .control || $0 == "/"
          }) else { throw DenotiBackupError.invalidBackup }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    #if os(macOS)
    if !FileManager.default.isUbiquitousItem(at: url) { return try DenotiBackupImport(reading: url) }
    #endif
    var error: NSError?
    var result: Result<DenotiBackupImport, Error>?
    NSFileCoordinator().coordinate(readingItemAt: url, options: .withoutChanges, error: &error) { file in
      result = Result { try DenotiBackupImport(reading: file) }
    }
    guard error == nil, let result else { throw DenotiBackupError.unavailable }
    return try result.get()
  }

  private func readImport(_ url: URL) {
    let token = generation
    Self.queue.async {
      let result = Result { try Self.readSelection(url) }
      DispatchQueue.main.async {
        guard self.generation == token else { return }
        switch result {
        case .success(let file):
          let id = UUID().uuidString
          self.selection = (id, file, false)
          self.finish(["id": id, "name": url.lastPathComponent,
                       "modified": Int64(file.modified.timeIntervalSince1970 * 1000)])
        case .failure(let error): self.finish(Self.failure(error))
        }
      }
    }
  }

  private func previewImport(id: String, password: String) {
    guard let selection, selection.id == id else { return finish(Self.failure(DenotiBackupError.stale)) }
    self.selection?.previewed = false
    let token = generation
    Self.queue.async {
      let result = Result { try selection.file.preview(password: password) }
      DispatchQueue.main.async {
        guard self.generation == token else { return }
        // The page can discard its selection while verification is running.
        guard self.selection?.id == id else { return self.finish(Self.failure(DenotiBackupError.stale)) }
        switch result {
        case .success(let counts):
          self.selection?.previewed = true
          self.finish(["entries": counts.entries, "attachments": counts.attachments])
        case .failure(let error): self.finish(Self.failure(error))
        }
      }
    }
  }

  private func restoreImport(id: String, password: String) {
    guard let selection, selection.id == id, selection.previewed else {
      return finish(Self.failure(DenotiBackupError.stale))
    }
    Self.endAllAutomaticSessions()
    restoring = true
    Self.queue.async {
      let result = Result { try selection.file.restore(password: password, into: Self.archive()) }
      DispatchQueue.main.async {
        self.restoring = false
        switch result {
        case .success:
          self.removeFolder()
          if self.enrolled != nil { self.clearKey() }
          self.selection = nil
          self.finish(true)
        case .failure(DenotiBackupError.invalidPassword):
          self.finish(Self.failure(DenotiBackupError.invalidPassword))
        case .failure:
          self.finish(FlutterError(code: "restoreFailed", message: nil, details: nil))
        }
      }
    }
  }

  private func export(expected: Int64, automatic: Bool) {
    let token = generation
    Self.queue.async {
      do {
        let archive = try Self.archive()
        let file = try automatic
          ? archive.exportAutomatic(expected: expected)
          : archive.export(expected: expected)
        #if os(iOS)
        let url = try file.stage()
        DispatchQueue.main.async {
          guard self.generation == token else { return Self.removeStage(url.deletingLastPathComponent()) }
          self.exportFolder = url.deletingLastPathComponent()
          self.present(UIDocumentPickerViewController(forExporting: [url], asCopy: true))
        }
        #else
        DispatchQueue.main.async {
          if self.generation == token { self.present(file) }
        }
        #endif
      } catch {
        DispatchQueue.main.async {
          if self.generation == token { self.finish(Self.failure(error)) }
        }
      }
    }
  }

  func disconnect() {
    Self.windows.remove(self)
    endAutomaticSession()
    channel?.setMethodCallHandler(nil)
    channel = nil
    host = nil
    selection = nil
    #if os(iOS)
    picker?.dismiss(animated: false)
    #else
    panel?.cancel(nil)
    #endif
    // A confirmed transaction may already have committed. Its real outcome
    // must reach the caller before the journal and exchange are restarted.
    if !restoring { finish(nil) }
  }

  private func finish(_ value: Any?) {
    generation += 1
    choosingFolder = false
    #if os(iOS)
    picker?.delegate = nil
    picker = nil
    if let exportFolder { Self.removeStage(exportFolder) }
    exportFolder = nil
    #else
    panel = nil
    #endif
    let reply = pending
    pending = nil
    reply?(value)
  }

  #if os(iOS)
  private static func removeStage(_ folder: URL) {
    queue.async { try? FileManager.default.removeItem(at: folder) }
  }

  private func present(_ controller: UIDocumentPickerViewController) {
    guard let host, host.presentedViewController == nil,
          host.viewIfLoaded?.window?.windowScene?.activationState == .foregroundActive else {
      return finish(FlutterError(code: "busy", message: nil, details: nil))
    }
    controller.delegate = self
    controller.allowsMultipleSelection = false
    controller.presentationController?.delegate = self
    picker = controller
    host.present(controller, animated: true)
  }
  #else
  private func present(_ file: DenotiBackupExport) {
    guard let host, host.isVisible, host.attachedSheet == nil,
          let type = UTType(filenameExtension: "denoti") else {
      return finish(FlutterError(code: "busy", message: nil, details: nil))
    }
    let token = generation
    let panel = NSSavePanel()
    self.panel = panel
    panel.nameFieldStringValue = file.name
    panel.allowedContentTypes = [type]
    panel.allowsOtherFileTypes = false
    panel.isExtensionHidden = false
    panel.beginSheetModal(for: host) { response in
      guard self.generation == token else { return }
      guard response == .OK, let url = panel.url else { return self.finish(nil) }
      Self.queue.async {
        let result = Result { try file.write(to: url) }
        DispatchQueue.main.async {
          guard self.generation == token else { return }
          switch result {
          case .success: self.finish(url.lastPathComponent)
          case .failure(let error): self.finish(Self.failure(error))
          }
        }
      }
    }
  }
  #endif
}

#if os(iOS)
extension DenotiBackupChannel: UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate {
  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard controller === picker else { return }
    controller.delegate = nil
    picker = nil
    guard urls.count == 1, let url = urls.first else { return finish(nil) }
    if choosingFolder { return acceptFolder(url) }
    if exportFolder == nil { readImport(url) } else { finish(url.lastPathComponent) }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    if controller === picker { finish(nil) }
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    if presentationController.presentedViewController === picker { finish(nil) }
  }
}
#endif
