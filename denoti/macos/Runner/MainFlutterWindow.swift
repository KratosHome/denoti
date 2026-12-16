import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private let notifications = DenotiNotifications()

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
    notifications.register(flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}
