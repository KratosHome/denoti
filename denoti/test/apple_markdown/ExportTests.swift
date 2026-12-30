import Darwin
import FlutterMacOS
import Foundation
import UniformTypeIdentifiers

// Host only the picker callbacks. No UIKit or system dialogs are launched.
@MainActor final class UIViewController {
  struct View {
    struct Window {
      struct Scene {
        enum State { case foregroundActive }
        let activationState = State.foregroundActive
      }
      let windowScene: Scene? = Scene()
    }
    let window: Window? = Window()
    let bounds = CGRect.zero
  }
  let viewIfLoaded: View? = View()
  var presentedViewController: UIDocumentPickerViewController?
  var onPresent: ((UIDocumentPickerViewController) -> Void)?
  func present(_ picker: UIDocumentPickerViewController, animated: Bool) {
    presentedViewController = picker
    onPresent!(picker)
    presentedViewController = nil
  }
  func present(_ sheet: UIActivityViewController, animated: Bool) { fatalError() }
}

@MainActor protocol UIDocumentPickerDelegate: AnyObject {
  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL])
  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController)
}

@MainActor protocol UIAdaptivePresentationControllerDelegate: AnyObject {
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController)
}

@MainActor final class UIPresentationController {
  unowned let presentedViewController: UIDocumentPickerViewController
  weak var delegate: UIAdaptivePresentationControllerDelegate?
  init(_ picker: UIDocumentPickerViewController) { presentedViewController = picker }
}

@MainActor final class UIDocumentPickerViewController {
  let staged: URL
  var allowsMultipleSelection = true
  weak var delegate: UIDocumentPickerDelegate?
  lazy var presentationController: UIPresentationController? = UIPresentationController(self)
  init(forExporting urls: [URL], asCopy: Bool) {
    precondition(asCopy && urls.count == 1)
    staged = urls[0]
  }
  init(forOpeningContentTypes: [UTType], asCopy: Bool) { fatalError() }
  func dismiss(animated: Bool) {}
}

final class UIActivityViewController {
  class Popover {
    var sourceView: UIViewController.View?
    var sourceRect = CGRect.zero
    var permittedArrowDirections: [Int] = []
  }
  let popoverPresentationController: Popover? = nil
  var completionWithItemsHandler: ((Any?, Bool, [Any]?, Error?) -> Void)?
  init(activityItems: [Any], applicationActivities: [Any]?) { fatalError() }
  func dismiss(animated: Bool) {}
}

final class Messenger: NSObject, FlutterBinaryMessenger {
  private var handler: FlutterBinaryMessageHandler?
  func send(onChannel channel: String, message: Data?) {}
  func send(onChannel channel: String, message: Data?, binaryReply callback: FlutterBinaryReply?) {}
  func setMessageHandlerOnChannel(
    _ channel: String, binaryMessageHandler handler: FlutterBinaryMessageHandler?
  ) -> FlutterBinaryMessengerConnection {
    precondition(channel == "app.denoti.journal/markdown")
    self.handler = handler
    return 1
  }
  func cleanUpConnection(_ conn: FlutterBinaryMessengerConnection) { handler = nil }
  @MainActor func save(_ name: String, data: Data) async -> Any? {
    let codec = FlutterStandardMethodCodec.sharedInstance()
    let call = FlutterMethodCall(
      methodName: name.hasSuffix(".csv") ? "saveCsv" : "save",
      arguments: ["name": name, "bytes": FlutterStandardTypedData(bytes: data)])
    return await withCheckedContinuation { reply in
      handler!(codec.encode(call)) { reply.resume(returning: codec.decodeEnvelope($0!)) }
    }
  }
}

@main @MainActor struct ExportTests {
  enum Outcome: CaseIterable { case cancel, dismiss, save }

  static func main() async throws {
    alarm(15) // Fail if a picker callback leaves the method channel pending.
    let fm = FileManager.default
    let temp = fm.temporaryDirectory
    precondition(temp.resolvingSymlinksInPath().path ==
      URL(fileURLWithPath: CommandLine.arguments[1]).resolvingSymlinksInPath().path)
    let scratch = temp.appendingPathComponent("denoti-markdown", isDirectory: true)
    precondition(!fm.fileExists(atPath: scratch.path))
    let stale = scratch.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let data = Data("День,Час\n1,23\n".utf8)
    try fm.createDirectory(at: stale, withIntermediateDirectories: true)
    let unrelated = temp.appendingPathComponent("unrelated.csv")
    try data.write(to: unrelated)
    for name in ["old.csv", "old.md"] { try data.write(to: stale.appendingPathComponent(name)) }

    let host = UIViewController()
    let messenger = Messenger()
    let bridge = DenotiMarkdownFiles()
    bridge.register(messenger, host: host)
    precondition(!fm.fileExists(atPath: stale.path), "Interrupted exports survived registration")
    let other = scratch.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try fm.createDirectory(at: other, withIntermediateDirectories: true)
    let inFlight = other.appendingPathComponent("concurrent.md")
    try data.write(to: inFlight)

    let exports = [("report.csv", data), ("report.md", Data("# Статистика\n".utf8))]
    for (name, contents) in exports {
      let destination = temp.appendingPathComponent("saved-" + name)
      for outcome in Outcome.allCases {
        var staged: URL?
        host.onPresent = { picker in
          let url = picker.staged
          staged = url
          precondition(url.lastPathComponent == name)
          precondition(url.deletingLastPathComponent().deletingLastPathComponent() == scratch)
          let bytes = try! Data(contentsOf: url)
          precondition(bytes == contents)
          switch outcome {
          case .cancel: picker.delegate!.documentPickerWasCancelled(picker)
          case .dismiss:
            let sheet = picker.presentationController!
            sheet.delegate!.presentationControllerDidDismiss(sheet)
          case .save:
            try! fm.copyItem(at: url, to: destination)
            picker.delegate!.documentPicker(picker, didPickDocumentsAt: [destination])
          }
        }
        let result = await messenger.save(name, data: contents)
        guard let staged else { fatalError("Picker not presented: \(String(describing: result))") }
        precondition(!fm.fileExists(atPath: staged.deletingLastPathComponent().path))
        if outcome == .save {
          precondition(result as? String == destination.lastPathComponent)
          let saved = try Data(contentsOf: destination)
          precondition(saved == contents)
        } else {
          precondition(result == nil && !fm.fileExists(atPath: destination.path))
        }
        for retained in [inFlight, unrelated] {
          let bytes = try Data(contentsOf: retained)
          precondition(bytes == data)
        }
      }
    }
    bridge.disconnect()
    print("Markdown and CSV export lifecycle passed")
  }
}
