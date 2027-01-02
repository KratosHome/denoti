import Foundation
import Network
#if os(iOS)
import Flutter
#else
import FlutterMacOS
#endif

final class DenotiNetwork: NSObject, FlutterStreamHandler {
  private var monitor: NWPathMonitor?
  private var lastStatus: Bool?

  static func register(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterEventChannel(
      name: "app.denoti.journal/network", binaryMessenger: messenger)
    channel.setStreamHandler(DenotiNetwork())
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    monitor?.cancel()
    lastStatus = nil
    let next = NWPathMonitor()
    monitor = next
    next.pathUpdateHandler = { [weak self, weak next] path in
      guard let self, let next, self.monitor === next else { return }
      let online = path.status == .satisfied
      guard online != self.lastStatus else { return }
      self.lastStatus = online
      events(online)
    }
    next.start(queue: .main)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    monitor?.cancel()
    monitor = nil
    return nil
  }

  deinit { monitor?.cancel() }
}
