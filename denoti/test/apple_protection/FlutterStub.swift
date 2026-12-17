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
  public init(code: String, message: String?, details: Any?) { self.code = code }
}

@MainActor public final class FlutterMethodChannel {
  public typealias Handler = (FlutterMethodCall, @escaping FlutterResult) -> Void
  public static var handler: Handler?
  public init(name: String, binaryMessenger: FlutterBinaryMessenger) {
    precondition(name == "app.denoti.journal/protection")
  }
  public func setMethodCallHandler(_ handler: @escaping Handler) { Self.handler = handler }
}
