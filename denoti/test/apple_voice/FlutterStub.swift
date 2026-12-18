import Foundation

public typealias FlutterResult = (Any?) -> Void
public typealias FlutterBinaryMessenger = Int
public let FlutterMethodNotImplemented = false

public struct FlutterMethodCall {
  public let method: String
  public let arguments: Any?
  public init(method: String, arguments: Any?) {
    self.method = method
    self.arguments = arguments
  }
}

public struct FlutterStandardTypedData {
  public let data: Data
  public init(bytes: Data) { data = bytes }
}

public struct FlutterError {
  public let code: String
  public init(code: String, message: String?, details: Any?) { self.code = code }
}

@MainActor public final class FlutterMethodChannel {
  public typealias Handler = (FlutterMethodCall, @escaping FlutterResult) -> Void
  public static var handler: Handler?
  public init(name: String, binaryMessenger: FlutterBinaryMessenger) {
    precondition(name == "app.denoti.journal/voice")
  }
  public func setMethodCallHandler(_ handler: @escaping Handler) { Self.handler = handler }
  public func invokeMethod(_ method: String, arguments: Any?) {}
}
