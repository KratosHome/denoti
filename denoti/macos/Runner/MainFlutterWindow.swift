import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private let notifications = DenotiNotifications()
  private let protection = DenotiProtection()
  private let voice = DenotiVoice()
  private let appUsage = AppUsageTracker()
  private let markdown = DenotiMarkdownFiles()
  private let webAuth = DenotiWebAuth()
  private var privacy: FlutterMethodChannel?
  private var cover: NSView?
  private var epoch = 0
  private var inactive = false
  private var inactiveDelay = 0
  private var coverTimer: Timer?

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
    appUsage.register(messenger)
    notifications.register(messenger)
    protection.register(messenger)
    DenotiBackupChannel.register(messenger)
    voice.register(messenger)
    markdown.register(messenger, host: self)
    webAuth.register(messenger, host: self)
    privacy = FlutterMethodChannel(name: "app.denoti.journal/privacy", binaryMessenger: messenger)
    privacy?.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      switch call.method {
      case "inactiveDelay":
        let delay = call.arguments as? Int ?? 0
        self.inactiveDelay = [-1, 60, 300].contains(delay) ? delay : 0
        if self.inactive && self.inactiveDelay == 0 { self.showCover() }
      case "ready":
        guard call.arguments as? Int == self.epoch,
              (!self.inactive && NSApp.isActive) || self.inactiveDelay == -1
        else { return result(nil) }
        self.cover?.removeFromSuperview()
        self.cover = nil
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
    let center = NotificationCenter.default
    center.addObserver(self, selector: #selector(conceal(_:)),
                       name: NSApplication.willResignActiveNotification, object: NSApp)
    center.addObserver(self, selector: #selector(resume(_:)),
                       name: NSApplication.didBecomeActiveNotification, object: NSApp)
    center.addObserver(self, selector: #selector(closing(_:)),
                       name: NSWindow.willCloseNotification, object: self)
    super.awakeFromNib()
  }

  @objc private func conceal(_ notification: Notification) {
    guard !inactive else { return }
    inactive = true
    epoch += 1
    if inactiveDelay == 0 {
      showCover()
    } else if inactiveDelay > 0 {
      // Cover the last painted frame even if the Flutter engine is throttled.
      let timer = Timer(timeInterval: TimeInterval(inactiveDelay), repeats: false) {
        [weak self] _ in self?.showCover()
      }
      RunLoop.main.add(timer, forMode: .common)
      coverTimer = timer
    }
    privacy?.invokeMethod("inactive", arguments: epoch)
  }

  private func showCover() {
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
  }

  @objc private func resume(_ notification: Notification) {
    coverTimer?.invalidate()
    coverTimer = nil
    inactive = false
    epoch += 1
    privacy?.invokeMethod("resumed", arguments: epoch)
  }

  @objc private func closing(_ notification: Notification) {
    webAuth.disconnect()
    coverTimer?.invalidate()
    epoch += 1
    if inactiveDelay != -1 { showCover() }
    privacy?.invokeMethod("close", arguments: nil)
  }
}
