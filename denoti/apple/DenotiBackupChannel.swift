import Foundation
#if os(iOS)
import Flutter
import UIKit
#else
import Cocoa
import FlutterMacOS
import UniformTypeIdentifiers
#endif

@MainActor
final class DenotiBackupChannel: NSObject {
  // All windows share one archive. Keep SQLite, password derivation and
  // verification off the platform thread and serialize replacements.
  private static let queue = DispatchQueue(label: "app.denoti.journal.backup", qos: .userInitiated)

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

  func register(_ messenger: FlutterBinaryMessenger, host: Host) {
    self.host = host
    let bridge = FlutterMethodChannel(
      name: "app.denoti.journal/backup", binaryMessenger: messenger)
    channel = bridge
    bridge.setMethodCallHandler { [weak self] call, reply in
      let method = call.method
      let arguments = call.arguments as? [String: Any]
      if method == "export" {
        guard let self, self.pending == nil else {
          return reply(FlutterError(code: "busy", message: nil, details: nil))
        }
        guard arguments?.count == 1, let expected = arguments?["expected"] as? Int64 else {
          return reply(Self.failure(DenotiBackupError.unavailable))
        }
        self.export(expected: expected, reply: reply)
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
    // Do not overwrite a copy created or changed since the page was opened.
    let existing = try archive.lastModified().map(milliseconds)
    guard let expected = arguments?["expected"],
          (existing == nil && expected is NSNull) ||
            (existing != nil && expected as? Int64 == existing)
    else { throw DenotiBackupError.unavailable }
    return try milliseconds(archive.create(password: password))
  }

  private func export(expected: Int64, reply: @escaping FlutterResult) {
    pending = reply
    let token = generation
    Self.queue.async {
      do {
        let file = try Self.archive().export(expected: expected)
        #if os(iOS)
        let url = try file.stage()
        DispatchQueue.main.async {
          guard self.generation == token else { return Self.removeStage(url.deletingLastPathComponent()) }
          self.present(url)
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
    #if os(iOS)
    picker?.dismiss(animated: false)
    #else
    panel?.cancel(nil)
    #endif
    finish(nil)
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

  private func present(_ url: URL) {
    exportFolder = url.deletingLastPathComponent()
    guard let host, host.presentedViewController == nil,
          host.viewIfLoaded?.window?.windowScene?.activationState == .foregroundActive else {
      return finish(FlutterError(code: "busy", message: nil, details: nil))
    }
    let controller = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
    controller.delegate = self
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
    if controller === picker { finish(urls.first?.lastPathComponent) }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    if controller === picker { finish(nil) }
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    if presentationController.presentedViewController === picker { finish(nil) }
  }
}
#endif
