import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private let notifications = DenotiNotifications()
  private let protection = DenotiProtection()
  private let voice = DenotiVoice()
  private let markdown = DenotiMarkdownFiles()
  private var privacy: FlutterMethodChannel?
  private var cover: NSView?
  private var ready = false

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    contentMinSize = NSSize(width: 360, height: 510)
    appearance = NSAppearance(named: .darkAqua)
    backgroundColor = NSColor(srgbRed: 12 / 255, green: 16 / 255, blue: 32 / 255, alpha: 1)
    center()

    RegisterGeneratedPlugins(registry: flutterViewController)
    let messenger = flutterViewController.engine.binaryMessenger
    notifications.register(messenger)
    protection.register(messenger)
    voice.register(messenger)
    markdown.register(messenger, host: self)
    privacy = FlutterMethodChannel(name: "app.denoti.journal/privacy", binaryMessenger: messenger)
    privacy?.setMethodCallHandler { [weak self] call, result in
      guard call.method == "ready" else { return result(FlutterMethodNotImplemented) }
      self?.ready = true
      self?.revealIfReady()
      result(nil)
    }
    let center = NotificationCenter.default
    center.addObserver(self, selector: #selector(conceal(_:)),
                       name: NSApplication.willResignActiveNotification, object: NSApp)
    center.addObserver(self, selector: #selector(resume(_:)),
                       name: NSApplication.didBecomeActiveNotification, object: NSApp)
    super.awakeFromNib()
  }

  @objc private func conceal(_ notification: Notification) {
    ready = false
    guard let contentView else { return }
    if cover == nil {
      let view = NSView(frame: contentView.bounds)
      view.autoresizingMask = [.width, .height]
      view.wantsLayer = true
      view.layer?.backgroundColor = backgroundColor.cgColor
      let label = NSTextField(labelWithString: "Denoti")
      label.font = .systemFont(ofSize: 28, weight: .bold)
      label.textColor = .white
      label.sizeToFit()
      label.setFrameOrigin(NSPoint(x: view.bounds.midX - label.frame.width / 2,
                                   y: view.bounds.midY - label.frame.height / 2))
      label.autoresizingMask = [.minXMargin, .maxXMargin, .minYMargin, .maxYMargin]
      view.addSubview(label)
      contentView.addSubview(view)
      cover = view
    }
    privacy?.invokeMethod("inactive", arguments: nil)
  }

  @objc private func resume(_ notification: Notification) {
    privacy?.invokeMethod("resumed", arguments: nil)
    revealIfReady()
  }

  private func revealIfReady() {
    guard ready, NSApp.isActive else { return }
    cover?.removeFromSuperview()
    cover = nil
  }
}
