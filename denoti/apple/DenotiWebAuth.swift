import AuthenticationServices
import Foundation
#if os(iOS)
import Flutter
import UIKit
#else
import Cocoa
import FlutterMacOS
#endif

enum WebAuthFailure: String, Error {
  case cancelled, invalid, unavailable
  case webSession, webTimeout, callbackAddress, callbackState, callbackFragment
  case callbackFields, callbackCode, providerRejected

  var flutter: FlutterError { FlutterError(code: rawValue, message: nil, details: nil) }
}

enum GoogleWebAuth {
  static let scheme = "app.denoti.journal"

  static func validToken(_ value: String) -> Bool {
    value.utf8.count == 43 && value.utf8.allSatisfy {
      (65...90).contains($0) || (97...122).contains($0) || (48...57).contains($0)
        || $0 == 45 || $0 == 95
    }
  }

  static func authorization(_ raw: String, state: String) -> URL? {
    guard raw.utf8.count <= 4096,
          raw.hasPrefix("https://accounts.google.com/o/oauth2/v2/auth?"),
          let parts = URLComponents(string: raw), parts.fragment == nil,
          let items = parts.queryItems, Set(items.map(\.name)).count == items.count,
          items.first(where: { $0.name == "state" })?.value == state,
          let url = parts.url, url.absoluteString == raw else { return nil }
    return url
  }

  static func callback(_ url: URL?, state: String) -> Result<String, WebAuthFailure> {
    // The server emits one canonical URL. Reject alternate hosts, encodings and extra fields.
    let address = "\(scheme):/auth/callback?"
    guard let raw = url?.absoluteString, raw.hasPrefix(address) else {
      return .failure(.callbackAddress)
    }
    let prefix = address + "state=\(state)&"
    guard raw.hasPrefix(prefix) else { return .failure(.callbackState) }
    // A browser redirect can leave a single empty fragment on the callback.
    var field = raw.dropFirst(prefix.count)
    if field.last == "#" { field = field.dropLast() }
    guard !field.contains("#") else { return .failure(.callbackFragment) }
    if field == "error=access_denied" { return .failure(.cancelled) }
    if field == "error=invalid_login" { return .failure(.providerRejected) }
    guard field.hasPrefix("code="), !field.contains("&") else { return .failure(.callbackFields) }
    let code = String(field.dropFirst("code=".count))
    return validToken(code) ? .success(code) : .failure(.callbackCode)
  }
}

@MainActor
final class DenotiWebAuth {
  private final class Request: NSObject, ASWebAuthenticationPresentationContextProviding {
    let anchor: ASPresentationAnchor
    let state: String
    let reply: FlutterResult
    var session: ASWebAuthenticationSession?

    init(anchor: ASPresentationAnchor, state: String, reply: @escaping FlutterResult) {
      self.anchor = anchor
      self.state = state
      self.reply = reply
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
      anchor
    }
  }

  private var channel: FlutterMethodChannel?
  private var active: Request?

  func register(_ messenger: FlutterBinaryMessenger, host: ASPresentationAnchor) {
    disconnect()
    let bridge = FlutterMethodChannel(name: "app.denoti.journal/web_auth", binaryMessenger: messenger)
    channel = bridge
    bridge.setMethodCallHandler { [weak self, weak host] call, reply in
      guard call.method == "authenticate" || call.method == "cancel" else {
        return reply(FlutterMethodNotImplemented)
      }
      guard let self else { return reply(WebAuthFailure.unavailable.flutter) }
      guard let args = call.arguments as? [String: String],
            let state = args["state"], GoogleWebAuth.validToken(state) else {
        return reply(WebAuthFailure.invalid.flutter)
      }
      if call.method == "cancel" {
        guard args.count == 1 else { return reply(WebAuthFailure.invalid.flutter) }
        if let request = self.active, request.state == state {
          self.complete(request, .failure(.cancelled), cancel: true)
        }
        return reply(nil)
      }
      guard args.count == 2, let raw = args["url"],
            let url = GoogleWebAuth.authorization(raw, state: state) else {
        return reply(WebAuthFailure.invalid.flutter)
      }
      guard let host, self.active == nil else { return reply(WebAuthFailure.unavailable.flutter) }
      self.start(url, request: Request(anchor: host, state: state, reply: reply))
    }
  }

  func disconnect() {
    channel?.setMethodCallHandler(nil)
    channel = nil
    if let active { complete(active, .failure(.cancelled), cancel: true) }
  }

  private func start(_ url: URL, request: Request) {
    let handler: ASWebAuthenticationSession.CompletionHandler = { [weak self, weak request] url, error in
      DispatchQueue.main.async {
        guard let self, let request else { return }
        if let error {
          let cancelled = (error as? ASWebAuthenticationSessionError)?.code == .canceledLogin
          self.complete(request, .failure(cancelled ? .cancelled : .webSession))
        } else {
          self.complete(request, GoogleWebAuth.callback(url, state: request.state))
        }
      }
    }
    let session: ASWebAuthenticationSession
    if #available(iOS 17.4, macOS 14.4, *) {
      session = ASWebAuthenticationSession(
        url: url, callback: .customScheme(GoogleWebAuth.scheme), completionHandler: handler)
    } else {
      session = ASWebAuthenticationSession(
        url: url, callbackURLScheme: GoogleWebAuth.scheme, completionHandler: handler)
    }
    request.session = session
    session.presentationContextProvider = request
    active = request
    guard session.start() else { return complete(request, .failure(.unavailable)) }
    // Expire the sheet with the server flow even if the browser never calls back.
    DispatchQueue.main.asyncAfter(deadline: .now() + 300) { [weak self, weak request] in
      guard let request else { return }
      self?.complete(request, .failure(.webTimeout), cancel: true)
    }
  }

  private func complete(
    _ request: Request, _ outcome: Result<String, WebAuthFailure>, cancel: Bool = false
  ) {
    guard active === request else { return }
    active = nil
    if cancel { request.session?.cancel() }
    switch outcome {
    case .success(let code): request.reply(code)
    case .failure(let error): request.reply(error.flutter)
    }
  }
}
