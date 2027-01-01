import Foundation
import ImageIO
import UniformTypeIdentifiers
#if os(iOS)
import Flutter
import PhotosUI
import UIKit
#else
import Cocoa
import FlutterMacOS
#endif

enum SupportScreenshotImage {
  enum Failure: String, Error { case invalid, tooLarge }

  static let types: [UTType] = [.png, .jpeg, .heic, .heif, .tiff, .webP]

  static func prepare(_ url: URL) throws -> Data {
    guard url.isFileURL else { throw Failure.invalid }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    let file = try url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
    guard file.isRegularFile == true, let size = file.fileSize else { throw Failure.invalid }
    guard size <= 32 * 1024 * 1024 else { throw Failure.tooLarge }
    let options = [kCGImageSourceShouldCache: false] as CFDictionary
    guard let source = CGImageSourceCreateWithURL(url as CFURL, options),
          let type = CGImageSourceGetType(source), types.contains(where: { $0.identifier == type as String }),
          let info = CGImageSourceCopyPropertiesAtIndex(source, 0, options) as? [CFString: Any],
          let width = info[kCGImagePropertyPixelWidth] as? Int, width > 0,
          let height = info[kCGImagePropertyPixelHeight] as? Int, height > 0 else {
      throw Failure.invalid
    }
    guard width <= 64_000_000 / height else { throw Failure.tooLarge }
    guard max(width, height) <= 20 * min(width, height) else { throw Failure.invalid }

    for (side, quality) in [(2560, 0.90), (1920, 0.78), (1280, 0.70)] {
      let bytes = try autoreleasepool { try jpeg(source, maxSide: side, quality: quality) }
      if bytes.count <= 2 * 1024 * 1024 { return bytes }
    }
    throw Failure.tooLarge
  }

  private static func jpeg(_ source: CGImageSource, maxSide: Int, quality: Double) throws -> Data {
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: maxSide,
    ]
    guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
          CGImageSourceGetStatusAtIndex(source, 0) == .statusComplete,
          max(image.width, image.height) <= maxSide,
          max(image.width, image.height) <= 20 * min(image.width, image.height),
          let space = CGColorSpace(name: CGColorSpace.sRGB),
          let canvas = CGContext(data: nil, width: image.width, height: image.height,
                                 bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                 bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
      throw Failure.invalid
    }
    // Encode only visible pixels, without the original metadata or transparent content.
    let bounds = CGRect(x: 0, y: 0, width: image.width, height: image.height)
    canvas.setFillColor(gray: 1, alpha: 1)
    canvas.fill(bounds)
    canvas.draw(image, in: bounds)
    let data = NSMutableData()
    guard let pixels = canvas.makeImage(),
          let out = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil)
    else { throw Failure.invalid }
    let settings = [kCGImageDestinationLossyCompressionQuality: quality]
    CGImageDestinationAddImage(out, pixels, settings as CFDictionary)
    guard CGImageDestinationFinalize(out) else { throw Failure.invalid }
    return data as Data
  }
}

@MainActor
final class DenotiSupportScreenshot: NSObject {
  #if os(iOS)
  typealias Host = UIViewController
  private weak var picker: PHPickerViewController?
  private var loading: Progress?
  #else
  typealias Host = NSWindow
  private var panel: NSOpenPanel?
  #endif
  private weak var host: Host?
  private var channel: FlutterMethodChannel?
  private var pending: FlutterResult?
  private var generation = 0

  func register(_ messenger: FlutterBinaryMessenger, host: Host) {
    if channel != nil { disconnect() }
    self.host = host
    let bridge = FlutterMethodChannel(
      name: "app.denoti.journal/support_screenshot", binaryMessenger: messenger)
    channel = bridge
    bridge.setMethodCallHandler { [weak self] call, reply in
      guard call.method == "pick" else { return reply(FlutterMethodNotImplemented) }
      guard let self, let host = self.host, self.pending == nil else {
        return reply(FlutterError(code: "busy", message: nil, details: nil))
      }
      self.pending = reply
      self.present(on: host)
    }
  }

  func disconnect() {
    #if os(iOS)
    picker?.dismiss(animated: false)
    loading?.cancel()
    #else
    panel?.cancel(nil)
    #endif
    finish(nil)
    channel?.setMethodCallHandler(nil)
    channel = nil
    host = nil
  }

  private func finish(_ value: Any?) {
    generation += 1
    #if os(iOS)
    picker?.delegate = nil
    picker = nil
    loading = nil
    #else
    panel = nil
    #endif
    let reply = pending
    pending = nil
    reply?(value)
  }

  // The item provider's temporary URL is valid only inside its background callback.
  private func reader() -> @Sendable (URL?, Error?) -> Void {
    let token = generation
    return { [weak self] url, error in
      let result = Result {
        guard let url, error == nil else { throw SupportScreenshotImage.Failure.invalid }
        return try SupportScreenshotImage.prepare(url)
      }
      DispatchQueue.main.async {
        guard let self, self.generation == token else { return }
        switch result {
        case .success(let bytes):
          self.finish(FlutterStandardTypedData(bytes: bytes))
        case .failure(let error):
          let issue = error as? SupportScreenshotImage.Failure ?? .invalid
          self.finish(FlutterError(code: issue.rawValue, message: nil, details: nil))
        }
      }
    }
  }

  private func present(on host: Host) {
    #if os(iOS)
    guard host.presentedViewController == nil,
          host.viewIfLoaded?.window?.windowScene?.activationState == .foregroundActive else {
      return finish(FlutterError(code: "busy", message: nil, details: nil))
    }
    var configuration = PHPickerConfiguration()
    configuration.filter = .images
    configuration.selectionLimit = 1
    let controller = PHPickerViewController(configuration: configuration)
    controller.delegate = self
    controller.presentationController?.delegate = self
    picker = controller
    host.present(controller, animated: true)
    #else
    guard host.attachedSheet == nil else {
      return finish(FlutterError(code: "busy", message: nil, details: nil))
    }
    let sheet = NSOpenPanel()
    sheet.allowedContentTypes = SupportScreenshotImage.types
    sheet.allowsMultipleSelection = false
    sheet.canChooseDirectories = false
    panel = sheet
    sheet.beginSheetModal(for: host) { [weak self, weak sheet] response in
      guard let self, let sheet, self.panel === sheet else { return }
      self.panel = nil
      guard response == .OK, let url = sheet.url else { return self.finish(nil) }
      let read = self.reader()
      DispatchQueue.global(qos: .userInitiated).async { read(url, nil) }
    }
    #endif
  }
}

#if os(iOS)
extension DenotiSupportScreenshot: PHPickerViewControllerDelegate, UIAdaptivePresentationControllerDelegate {
  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    guard picker === self.picker else { return }
    self.picker = nil
    picker.dismiss(animated: true)
    guard let provider = results.first?.itemProvider else { return finish(nil) }
    loading = provider.loadFileRepresentation(
      forTypeIdentifier: UTType.image.identifier, completionHandler: reader())
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    if presentationController.presentedViewController === picker { finish(nil) }
  }
}
#endif
