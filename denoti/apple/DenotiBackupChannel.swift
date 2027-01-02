import Foundation
import UniformTypeIdentifiers
#if os(iOS)
import Flutter
import UIKit
#else
import Cocoa
import FlutterMacOS
#endif

@MainActor
final class DenotiBackupChannel: NSObject {
  // All windows share one archive. Keep SQLite, password derivation and
  // verification off the platform thread and serialize replacements.
  private static let queue = DispatchQueue(label: "app.denoti.journal.backup", qos: .userInitiated)
  private static let automaticBackupKey = "app.denoti.journal.automaticBackupRequested"
  private let defaults: UserDefaults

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

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    super.init()
  }

  func register(_ messenger: FlutterBinaryMessenger, host: Host) {
    self.host = host
    let bridge = FlutterMethodChannel(
      name: "app.denoti.journal/backup", binaryMessenger: messenger)
    channel = bridge
    bridge.setMethodCallHandler { [weak self] call, reply in
      let method = call.method
      let arguments = call.arguments as? [String: Any]
      guard let self, !self.restoring else {
        return reply(FlutterError(code: "busy", message: nil, details: nil))
      }
      if method == "getAutomaticBackupRequested" {
        guard call.arguments == nil else { return reply(Self.failure(DenotiBackupError.unavailable)) }
        return reply(self.defaults.bool(forKey: Self.automaticBackupKey))
      }
      if method == "setAutomaticBackupRequested" {
        guard let requested = call.arguments as? NSNumber,
              CFGetTypeID(requested) == CFBooleanGetTypeID()
        else { return reply(Self.failure(DenotiBackupError.unavailable)) }
        self.defaults.set(requested.boolValue, forKey: Self.automaticBackupKey)
        return reply(self.defaults.bool(forKey: Self.automaticBackupKey))
      }
      if method == "discardImport" {
        guard arguments?.count == 1, let id = arguments?["id"] as? String,
              self.selection?.id == id else { return reply(Self.failure(DenotiBackupError.stale)) }
        self.selection = nil
        return reply(nil)
      }
      if ["pickImport", "previewImport", "restoreImport", "export"].contains(method) {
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
        } else if method == "export", arguments?.count == 1, let expected = arguments?["expected"] as? Int64 {
          self.export(expected: expected)
        } else {
          self.finish(Self.failure(DenotiBackupError.unavailable))
        }
        return
      }
      guard ["lastModified", "create", "verify"].contains(method) else {
        return reply(FlutterMethodNotImplemented)
      }
      Self.queue.async {
        do {
          let value = try Self.perform(method, arguments: arguments)
          DispatchQueue.main.async { reply(value) }
        } catch {
          DispatchQueue.main.async { reply(Self.failure(error)) }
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

  nonisolated private static func perform(_ method: String, arguments: [String: Any]?) throws -> Int64? {
    let archive = try archive()
    func milliseconds(_ date: Date) -> Int64 { Int64(date.timeIntervalSince1970 * 1000) }
    if method == "lastModified" { return try archive.lastModified().map(milliseconds) }
    guard let password = arguments?["password"] as? String else {
      throw DenotiBackupError.invalidPassword
    }
    if method == "verify" { return try milliseconds(archive.verify(password: password)) }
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
    return try milliseconds(archive.create(password: password))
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
    restoring = true
    Self.queue.async {
      let result = Result { try selection.file.restore(password: password, into: Self.archive()) }
      DispatchQueue.main.async {
        self.restoring = false
        switch result {
        case .success:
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

  private func export(expected: Int64) {
    let token = generation
    Self.queue.async {
      do {
        let file = try Self.archive().export(expected: expected)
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
