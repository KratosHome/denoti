import Darwin
import Foundation
import UniformTypeIdentifiers
#if os(iOS)
import Flutter
import UIKit
#else
import Cocoa
import FlutterMacOS
#endif

private enum MarkdownFailure: String, Error {
  case tooLarge, unsupported, read, write, busy

  var flutter: FlutterError { FlutterError(code: rawValue, message: nil, details: nil) }
}

private enum MarkdownIO {
  static let limit = 2 * 1024 * 1024
  static let types = ["md", "markdown"].compactMap { UTType(filenameExtension: $0) }

  static func valid(_ name: String, csv: Bool = false) -> Bool {
    let filename = name as NSString
    let stem = filename.deletingPathExtension
    return (csv ? ["csv"] : ["md", "markdown"]).contains(filename.pathExtension.lowercased())
      && name.utf8.count <= 255
      && !stem.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "."))).isEmpty
      && !name.contains(where: { $0 == "/" || $0 == "\\" || $0 == ":" })
      && !name.unicodeScalars.contains(where: {
        $0.value < 32 || (127...159).contains($0.value) ||
          (0x202A...0x202E).contains($0.value) || (0x2066...0x2069).contains($0.value)
      })
  }

  static func read(_ source: URL) throws -> Data {
    guard source.isFileURL, valid(source.lastPathComponent) else { throw MarkdownFailure.unsupported }
    let scoped = source.startAccessingSecurityScopedResource()
    defer { if scoped { source.stopAccessingSecurityScopedResource() } }
    if let size = try? source.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > limit {
      throw MarkdownFailure.tooLarge
    }
    #if os(macOS)
    // A local panel selection can be read even when the file coordination
    // service is unavailable. Keep coordinated access for cloud documents.
    if !FileManager.default.isUbiquitousItem(at: source) { return try boundedRead(source) }
    #endif
    var error: NSError?
    var result: Result<Data, Error>?
    NSFileCoordinator().coordinate(readingItemAt: source, options: .withoutChanges, error: &error) { url in
      result = Result { try boundedRead(url) }
    }
    guard error == nil, let result else { throw MarkdownFailure.read }
    return try result.get()
  }

  // Verify the open descriptor rather than trusting a provider's size estimate.
  // An extra byte detects a file that grew while it was being read.
  private static func boundedRead(_ url: URL) throws -> Data {
    let fd = open(url.path, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)
    guard fd >= 0 else { throw errno == ELOOP ? MarkdownFailure.unsupported : MarkdownFailure.read }
    let handle = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    defer { try? handle.close() }
    var info = stat()
    guard fstat(fd, &info) == 0 else { throw MarkdownFailure.read }
    guard (info.st_mode & S_IFMT) == S_IFREG else { throw MarkdownFailure.unsupported }
    guard info.st_size <= limit else { throw MarkdownFailure.tooLarge }
    var data = Data()
    while let chunk = try handle.read(upToCount: min(65536, limit + 1 - data.count)), !chunk.isEmpty {
      guard chunk.count <= limit - data.count else { throw MarkdownFailure.tooLarge }
      data.append(chunk)
    }
    return data
  }

  #if os(iOS)
  // Clean up any interrupted export on the next launch. Files in this private
  // temporary directory are used only by the export picker.
  static let scratch: URL = {
    let root = FileManager.default.temporaryDirectory
      .appendingPathComponent("denoti-markdown", isDirectory: true)
    try? FileManager.default.removeItem(at: root)
    return root
  }()

  static func stage(_ data: Data, name: String) throws -> URL {
    let folder = scratch.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let url = folder.appendingPathComponent(name, isDirectory: false)
    do {
      try FileManager.default.createDirectory(
        at: folder, withIntermediateDirectories: true,
        attributes: [.protectionKey: FileProtectionType.complete])
      try data.write(to: url, options: [.atomic, .completeFileProtection])
      return url
    } catch {
      try? FileManager.default.removeItem(at: folder)
      throw error
    }
  }
  #else
  static func write(_ data: Data, to destination: URL, csv: Bool) throws {
    guard destination.isFileURL, valid(destination.lastPathComponent, csv: csv) else {
      throw MarkdownFailure.unsupported
    }
    let scoped = destination.startAccessingSecurityScopedResource()
    defer { if scoped { destination.stopAccessingSecurityScopedResource() } }
    let manager = FileManager.default
    if !manager.isUbiquitousItem(at: destination) &&
        !manager.isUbiquitousItem(at: destination.deletingLastPathComponent()) {
      return try atomicWrite(data, to: destination)
    }
    var error: NSError?
    var result: Result<Void, Error>?
    NSFileCoordinator().coordinate(writingItemAt: destination, options: .forReplacing, error: &error) { url in
      result = Result { try atomicWrite(data, to: url) }
    }
    guard error == nil, let result else { throw MarkdownFailure.write }
    try result.get()
  }

  private static func atomicWrite(_ data: Data, to url: URL) throws {
    var info = stat()
    if lstat(url.path, &info) == 0 {
      guard (info.st_mode & S_IFMT) == S_IFREG else { throw MarkdownFailure.unsupported }
    } else if errno != ENOENT {
      throw MarkdownFailure.write
    }
    try data.write(to: url, options: .atomic)
  }
  #endif
}

@MainActor
final class DenotiMarkdownFiles: NSObject {
  #if os(iOS)
  typealias Host = UIViewController
  private weak var picker: UIDocumentPickerViewController?
  private var exportFolder: URL?
  private weak var sharing: UIActivityViewController?
  #else
  typealias Host = NSWindow
  private var sharing: NSSharingServicePicker?
  #endif
  private weak var host: Host?
  private var channel: FlutterMethodChannel?
  private var pending: FlutterResult?
  private var generation = 0

  func register(_ messenger: FlutterBinaryMessenger, host: Host) {
    self.host = host
    #if os(iOS)
    _ = MarkdownIO.scratch
    #endif
    let bridge = FlutterMethodChannel(name: "app.denoti.journal/markdown", binaryMessenger: messenger)
    channel = bridge
    bridge.setMethodCallHandler { [weak self] call, reply in
      guard ["pick", "save", "saveCsv", "shareText"].contains(call.method) else {
        return reply(FlutterMethodNotImplemented)
      }
      guard let self, self.pending == nil else { return reply(MarkdownFailure.busy.flutter) }
      self.pending = reply
      if call.method == "pick" {
        self.pick()
      } else if call.method == "shareText" {
        guard let text = call.arguments as? String, !text.isEmpty else {
          return self.finish(MarkdownFailure.unsupported.flutter)
        }
        self.share(text)
      } else if let args = call.arguments as? [String: Any],
                let name = args["name"] as? String,
                MarkdownIO.valid(name, csv: call.method == "saveCsv"),
                let bytes = args["bytes"] as? FlutterStandardTypedData {
        self.save(bytes.data, name: name)
      } else {
        self.finish(MarkdownFailure.unsupported.flutter)
      }
    }
  }

  private func finish(_ value: Any?) {
    generation += 1
    #if os(iOS)
    sharing?.completionWithItemsHandler = nil
    picker?.delegate = nil
    picker = nil
    if let folder = exportFolder {
      try? FileManager.default.removeItem(at: folder)
      exportFolder = nil
    }
    #else
    sharing?.delegate = nil
    #endif
    sharing = nil
    let reply = pending
    pending = nil
    reply?(value)
  }

  private func read(_ url: URL) {
    let token = generation
    Task {
      let result = await Task.detached(priority: .userInitiated) {
        try MarkdownIO.read(url)
      }.result
      guard token == generation else { return }
      switch result {
      case .success(let data):
        finish(["name": url.lastPathComponent, "bytes": FlutterStandardTypedData(bytes: data)])
      case .failure(let error):
        finish(((error as? MarkdownFailure) ?? .read).flutter)
      }
    }
  }

  #if os(iOS)
  func disconnect() {
    sharing?.dismiss(animated: false)
    picker?.dismiss(animated: false)
    finish(nil)
    channel?.setMethodCallHandler(nil)
    channel = nil
    host = nil
  }

  private func share(_ text: String) {
    guard let host, host.presentedViewController == nil,
          let view = host.viewIfLoaded, view.window?.windowScene?.activationState == .foregroundActive
    else { return finish(MarkdownFailure.busy.flutter) }
    let sheet = UIActivityViewController(activityItems: [text], applicationActivities: nil)
    if let popover = sheet.popoverPresentationController {
      popover.sourceView = view
      popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
      popover.permittedArrowDirections = []
    }
    sheet.completionWithItemsHandler = { [weak self, weak sheet] _, _, _, error in
      guard let self, let sheet, self.sharing === sheet else { return }
      if error != nil { self.finish(MarkdownFailure.write.flutter) }
      else { self.finish(nil) }
    }
    sharing = sheet
    host.present(sheet, animated: true)
  }

  private func present(_ controller: UIDocumentPickerViewController) {
    guard let host, host.presentedViewController == nil,
          host.viewIfLoaded?.window?.windowScene?.activationState == .foregroundActive else {
      return finish(MarkdownFailure.busy.flutter)
    }
    controller.delegate = self
    controller.allowsMultipleSelection = false
    controller.presentationController?.delegate = self
    picker = controller
    host.present(controller, animated: true)
  }

  private func pick() {
    present(UIDocumentPickerViewController(forOpeningContentTypes: MarkdownIO.types, asCopy: false))
  }

  private func save(_ data: Data, name: String) {
    let token = generation
    Task {
      do {
        let url = try await Task.detached(priority: .userInitiated) {
          try MarkdownIO.stage(data, name: name)
        }.value
        let folder = url.deletingLastPathComponent()
        guard token == generation else {
          try? FileManager.default.removeItem(at: folder)
          return
        }
        exportFolder = folder
        present(UIDocumentPickerViewController(forExporting: [url], asCopy: true))
      } catch {
        if token == generation { finish(MarkdownFailure.write.flutter) }
      }
    }
  }
  #else
  private func share(_ text: String) {
    guard let host, let view = host.contentView, host.attachedSheet == nil, NSApp.isActive else {
      return finish(MarkdownFailure.busy.flutter)
    }
    let picker = NSSharingServicePicker(items: [text])
    sharing = picker
    picker.delegate = self
    let origin = NSRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
    picker.show(relativeTo: origin, of: view, preferredEdge: .minY)
  }

  private func pick() {
    guard let host, host.attachedSheet == nil else { return finish(MarkdownFailure.busy.flutter) }
    let panel = NSOpenPanel()
    panel.allowedContentTypes = MarkdownIO.types
    panel.allowsMultipleSelection = false
    panel.canChooseDirectories = false
    panel.canChooseFiles = true
    panel.beginSheetModal(for: host) { response in
      guard response == .OK, let url = panel.url else { return self.finish(nil) }
      self.read(url)
    }
  }

  private func save(_ data: Data, name: String) {
    guard let host, host.attachedSheet == nil else { return finish(MarkdownFailure.busy.flutter) }
    let panel = NSSavePanel()
    let csv = (name as NSString).pathExtension.lowercased() == "csv"
    panel.nameFieldStringValue = name
    panel.allowedContentTypes = csv ? [.commaSeparatedText] : MarkdownIO.types
    panel.allowsOtherFileTypes = false
    panel.isExtensionHidden = false
    panel.beginSheetModal(for: host) { response in
      guard response == .OK, let url = panel.url else { return self.finish(nil) }
      Task {
        do {
          try await Task.detached(priority: .userInitiated) {
            try MarkdownIO.write(data, to: url, csv: csv)
          }.value
          self.finish(url.lastPathComponent)
        } catch {
          self.finish(((error as? MarkdownFailure) ?? .write).flutter)
        }
      }
    }
  }
  #endif
}

#if os(iOS)
extension DenotiMarkdownFiles: UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate {
  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard controller === picker else { return }
    picker = nil
    guard let url = urls.first else { return finish(nil) }
    if exportFolder == nil {
      read(url)
    } else {
      finish(url.lastPathComponent)
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    if controller === picker { finish(nil) }
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    if presentationController.presentedViewController === picker { finish(nil) }
  }
}
#else
extension DenotiMarkdownFiles: @preconcurrency NSSharingServicePickerDelegate {
  func sharingServicePicker(_ picker: NSSharingServicePicker, didChoose service: NSSharingService?) {
    if picker === sharing { finish(nil) }
  }
}
#endif
