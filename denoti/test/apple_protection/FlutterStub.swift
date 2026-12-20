public typealias FlutterResult = (Any?) -> Void
public let FlutterMethodNotImplemented = false
public typealias FlutterBinaryMessenger = Int

public struct FlutterMethodCall {
  public let method: String
  public let arguments: Any?
  public init(method: String, arguments: Any?) {
    self.method = method
    self.arguments = arguments
  }
}

public struct FlutterError {
  public let code: String
  public let message: String?
  public let details: Any?
  public init(code: String, message: String?, details: Any?) {
    self.code = code
    self.message = message
    self.details = details
  }
}

@MainActor public final class FlutterMethodChannel {
  public typealias Handler = (FlutterMethodCall, @escaping FlutterResult) -> Void
  private let name: String
  public private(set) static var handlers: [String: Handler] = [:]
  public init(name: String, binaryMessenger: FlutterBinaryMessenger) {
    precondition(["app.denoti.journal/protection", "app.denoti.journal/device_vault"].contains(name))
    self.name = name
  }
  public func setMethodCallHandler(_ handler: @escaping Handler) { Self.handlers[name] = handler }
}
