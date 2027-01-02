import FlutterMacOS
import Foundation
import LocalAuthentication
import Security

// Test doubles in the same Swift module shadow imported APIs. check.sh checks
// unresolved symbols before allowing execution. All credentials are synthetic.
private var nextSalt: UInt8 = 42
func SecRandomCopyBytes(_ random: SecRandomRef?, _ count: Int, _ bytes: UnsafeMutableRawPointer)
  -> Int32
{
  precondition(count == 16)
  memset(bytes, Int32(nextSalt), count)
  nextSalt += 1
  return errSecSuccess
}
private var keychainData: Data?
private var readsFail = false
private var writesFail = false
private var permitted = true
private var available = true
private var bioHash = Data([1, 2, 3])
private var bioType: LABiometryType = .faceID
private var ownerPermitted = true
private var lastPolicy: LAPolicy?
private var onPrompt: (() -> Void)?
private var biocancel = false
private var interactionAllowed = true
private var deviceOperations: [Bool] = []
private var readStatus: OSStatus = errSecSuccess
private var mutationStatus: OSStatus = errSecSuccess
private let protectedBuild = CommandLine.arguments.contains("--protected")
func SecTaskCopyValueForEntitlement(
  _ task: SecTask, _ key: CFString, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?
) -> CFTypeRef? {
  precondition(key as String == "com.apple.application-identifier")
  return protectedBuild ? "test.app" as CFString : nil
}
func SecKeychainGetUserInteractionAllowed(_ allowed: UnsafeMutablePointer<DarwinBoolean>) -> OSStatus {
  allowed.pointee = DarwinBoolean(interactionAllowed)
  return errSecSuccess
}
func SecKeychainSetUserInteractionAllowed(_ allowed: Bool) -> OSStatus {
  interactionAllowed = allowed
  return errSecSuccess
}
private func observe(_ query: CFDictionary) {
  let attributes = query as NSDictionary
  switch attributes[kSecAttrAccount] as? String {
  case "automatic-v1":
    precondition(!Thread.isMainThread)
    let service = (Bundle.main.bundleIdentifier ?? "app.denoti.journal") + ".backup-vault"
    precondition(attributes[kSecAttrService] as? String == service)
    precondition(attributes[kSecAttrSynchronizable] as? Bool == false)
    precondition(attributes[kSecUseDataProtectionKeychain] as? Bool == protectedBuild)
    if protectedBuild {
      let context = attributes[kSecUseAuthenticationContext] as? LAContext
      precondition(context?.interactionNotAllowed == true)
      if attributes[kSecValueData] != nil {
        precondition(attributes[kSecAttrAccessible] as? String == kSecAttrAccessibleWhenUnlockedThisDeviceOnly as String)
      }
    } else {
      precondition(!interactionAllowed && attributes[kSecAttrAccessible] == nil)
    }
  case "sync-v1":
    precondition(!Thread.isMainThread)
    deviceOperations.append(interactionAllowed)
  case "journal":
    precondition(interactionAllowed)
  default: fatalError("Unexpected account")
  }
}
func SecItemCopyMatching(_ query: CFDictionary, _ output: inout CFTypeRef?) -> OSStatus {
  observe(query)
  if readStatus != errSecSuccess { return readStatus }
  if readsFail { return errSecInteractionNotAllowed }
  guard let data = keychainData else { return errSecItemNotFound }
  output = data as CFTypeRef
  return errSecSuccess
}
func SecItemAdd(_ query: CFDictionary, _ unused: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
  observe(query)
  if mutationStatus != errSecSuccess { return mutationStatus }
  guard !writesFail else { return errSecNotAvailable }
  guard keychainData == nil else { return errSecDuplicateItem }
  keychainData = ((query as NSDictionary)[kSecValueData] as! Data)
  return errSecSuccess
}
func SecItemUpdate(_ query: CFDictionary, _ values: CFDictionary) -> OSStatus {
  observe(query)
  if mutationStatus != errSecSuccess { return mutationStatus }
  guard !writesFail else { return errSecNotAvailable }
  guard keychainData != nil else { return errSecItemNotFound }
  keychainData = ((values as NSDictionary)[kSecValueData] as! Data)
  return errSecSuccess
}
func SecItemDelete(_ query: CFDictionary) -> OSStatus {
  observe(query)
  if mutationStatus != errSecSuccess { return mutationStatus }
  guard !writesFail else { return errSecNotAvailable }
  guard keychainData != nil else { return errSecItemNotFound }
  keychainData = nil
  return errSecSuccess
}
final class LAContext {
  static var capabilityChecks = 0
  var interactionNotAllowed = false
  var biometryType: LABiometryType { bioType }
  var evaluatedPolicyDomainState: Data? { bioHash }
  var domainState: LAContext { self }
  var biometry: LAContext { self }
  var stateHash: Data? { bioHash }
  var localizedFallbackTitle: String?
  var invalidated = false
  func invalidate() { invalidated = true }
  func canEvaluatePolicy(_ policy: LAPolicy, error: UnsafeMutableRawPointer?) -> Bool {
    Self.capabilityChecks += 1
    return available
  }
  @MainActor func evaluatePolicy(_ policy: LAPolicy, localizedReason: String) async throws -> Bool {
    lastPolicy = policy
    precondition(!localizedReason.isEmpty)
    if policy == .deviceOwnerAuthenticationWithBiometrics {
      precondition(localizedFallbackTitle == "")
    }
    onPrompt?()
    await Task.yield()
    if biocancel || invalidated { throw LAError(.userCancel) }
    if policy == .deviceOwnerAuthentication { return ownerPermitted }
    return permitted
  }
}
@MainActor
private final class Driver {
  let bridge = DenotiProtection()
  let send: FlutterMethodChannel.Handler
  init() {
    bridge.register(0)
    send = FlutterMethodChannel.handlers["app.denoti.journal/protection"]!
  }
  func call(_ method: String, _ args: [String: Any] = [:], failure: String? = nil) async -> [String:
    Any]
  {
    let response: Any? = await withCheckedContinuation { ticket in
      send(FlutterMethodCall(method: method, arguments: args)) { ticket.resume(returning: $0) }
    }
    if let e = response as? FlutterError {
      precondition(e.code == failure && e.message == nil && e.details == nil)
      return [:]
    }
    let snapshot = response as! [String: Any]
    precondition(
      (snapshot["accepted"] as! Bool) == (failure == nil)
        && snapshot["error"] as? String == failure, "Unexpected protection response")
    return snapshot
  }
}
private func checkBackupVault() throws {
  let vault = DenotiBackupVault()
  let missing = try vault.read()
  precondition(missing == nil)
  let first = Data([0, 255, 128, 11])
  let second = Data([200, 0, 99])
  try vault.save(first)
  let reopened = try DenotiBackupVault().read()
  precondition(reopened == first)
  try vault.save(second)
  let updated = try vault.read()
  precondition(updated == second)
  for error in [errSecInteractionNotAllowed, errSecNotAvailable, errSecAuthFailed] {
    readStatus = error
    do { _ = try vault.read(); fatalError("Expected read failure") } catch {}
    readStatus = errSecSuccess
    mutationStatus = error
    do { try vault.save(first); fatalError("Expected update failure") } catch {}
    do { try vault.clear(); fatalError("Expected deletion failure") } catch {}
    mutationStatus = errSecSuccess
    precondition(keychainData == second && interactionAllowed)
  }
  interactionAllowed = false
  try vault.clear()
  try vault.clear()
  let cleared = try vault.read()
  precondition(cleared == nil && !interactionAllowed)
  interactionAllowed = true
}

@main @MainActor
struct LocalTests {
  static func main() async throws {
    try await Task.detached { try checkBackupVault() }.value
    if protectedBuild {
      print("PASS: noninteractive device-only backup key storage")
      return
    }

    let d = Driver()
    let vault = FlutterMethodChannel.handlers["app.denoti.journal/device_vault"]!
    writesFail = true
    let failed: Any? = await withCheckedContinuation { ticket in
      vault(FlutterMethodCall(method: "write", arguments: "synthetic-private-token")) {
        ticket.resume(returning: $0)
      }
    }
    writesFail = false
    guard let error = failed as? FlutterError else { fatalError("Expected vault error") }
    precondition(error.code == "unavailable" && error.message == nil && error.details == nil)
    precondition(keychainData == nil)
    func invoke(_ method: String, _ value: String? = nil, failure: String? = nil) async -> String? {
      let previous = interactionAllowed
      deviceOperations.removeAll()
      let response: Any? = await withCheckedContinuation { ticket in
        vault(FlutterMethodCall(method: method, arguments: value)) { ticket.resume(returning: $0) }
      }
      precondition(interactionAllowed == previous)
      precondition(!deviceOperations.isEmpty)
      precondition(deviceOperations.allSatisfy { $0 == (previous && method == "readInteractive") })
      if let failure {
        guard let e = response as? FlutterError else { fatalError("Expected vault failure") }
        precondition(e.code == failure && e.message == nil && e.details == nil)
      } else {
        precondition(response == nil || response is String)
      }
      return response as? String
    }
    let missing = await invoke("read")
    precondition(missing == nil)
    _ = await invoke("write", "test-grant")
    for status in [errSecInteractionRequired, errSecInteractionNotAllowed, errSecAuthFailed] {
      readStatus = status
      _ = await invoke("read", failure: "interaction_required")
    }
    for status in [errSecAuthFailed, errSecUserCanceled] {
      readStatus = status
      _ = await invoke("readInteractive", failure: "interaction_required")
      precondition(keychainData == Data("test-grant".utf8))
    }
    readStatus = errSecSuccess
    deviceOperations.removeAll()
    let savedGrant: String? = await withCheckedContinuation { ticket in
      vault(FlutterMethodCall(method: "readInteractive", arguments: nil)) {
        ticket.resume(returning: $0 as? String)
      }
      for method in ["read", "readInteractive"] {
        var rejected = false
        vault(FlutterMethodCall(method: method, arguments: nil)) {
          rejected = ($0 as? FlutterError)?.code == "interaction_required"
        }
        precondition(rejected)
      }
    }
    precondition(savedGrant == "test-grant" && deviceOperations == [true])
    mutationStatus = errSecInteractionNotAllowed
    _ = await invoke("write", "not-stored", failure: "interaction_required")
    _ = await invoke("clear", failure: "interaction_required")
    precondition(keychainData == Data("test-grant".utf8))
    mutationStatus = errSecSuccess
    _ = await invoke("write", "renewed")
    interactionAllowed = false
    let renewed = await invoke("read")
    precondition(renewed == "renewed" && !interactionAllowed)
    interactionAllowed = true
    _ = await invoke("clear")
    precondition(keychainData == nil)
    let password = "test\u{0000}∑abcd"
    let args = ["password": password]
    let wrong = ["password": "incorrect"]
    let reason = ["reason": "test"]
    let checks = LAContext.capabilityChecks
    var s = await d.call("status")
    precondition(s["enabled"] as? Bool == false)
    precondition(s["kind"] as? String == "none" && s["biometric"] as? Bool == false)
    precondition(LAContext.capabilityChecks == checks)
    _ = await d.call("create", ["password": "short"], failure: "weak")
    s = await d.call("create", args)
    precondition(s["enabled"] as? Bool == true)
    precondition(s["kind"] as? String == "face" && LAContext.capabilityChecks == checks + 1)
    guard let saved = keychainData else { fatalError() }
    let rec = try PropertyListSerialization.propertyList(from: saved, format: nil) as! [String: Any]
    precondition(rec["salt"] as? Data == Data(repeating: 42, count: 16))
    precondition(saved.range(of: Data(password.utf8)) == nil)
    // Python hashlib.pbkdf2_hmac('sha256', password.encode(), bytes([42])*16, 600000)
    guard let fixture = Data(base64Encoded: "jtPx+9kFDlPlWwFnbAx9u2jELCB1VjzOwX1Unm82VYg=") else {
      fatalError()
    }
    precondition(rec["verifier"] as? Data == fixture)
    _ = await d.call("create", args, failure: "denied")
    _ = await d.call("setDelay", ["seconds": 120], failure: "denied")

    s = await d.call("setDelay", ["seconds": 300])
    precondition(s["delay"] as? Int == 300)

    _ = await d.call("setBiometric", ["value": true, "reason": "bio"], failure: "denied")
    _ = await d.call(
      "setBiometric", ["value": true, "current": "xxxx", "reason": "bio"], failure: "invalid")
    s = await d.call("setBiometric", ["value": true, "current": password, "reason": "bio"])
    precondition(s["biometric"] as? Bool == true && s["kind"] as? String == "face")
    _ = await d.call("lock")
    _ = await d.call("setDelay", ["seconds": 60], failure: "denied")
    _ = await d.call("disable", ["current": password], failure: "denied")
    _ = await d.call("change", ["current": password, "password": "old-1234"], failure: "denied")
    _ = await d.call("biometric", reason)
    precondition(lastPolicy == .deviceOwnerAuthenticationWithBiometrics)
    _ = await d.call("lock")
    onPrompt = { d.send(FlutterMethodCall(method: "lock", arguments: nil)) { _ in } }
    _ = await d.call("biometric", reason, failure: "cancelled")
    onPrompt = nil
    _ = await d.call("setDelay", ["seconds": 60], failure: "denied")
    bioHash = Data([4])
    s = await d.call("biometric", reason, failure: "unavailable")
    precondition(s["biometric"] as? Bool == false)
    bioHash = Data([1, 2, 3])
    biocancel = true
    _ = await d.call("biometric", reason, failure: "cancelled")
    biocancel = false
    available = false
    _ = await d.call("biometric", reason, failure: "unavailable")
    available = true
    _ = await d.call("unlock", args)

    _ = await d.call("change", ["password": "replacement", "current": "bad"], failure: "invalid")
    _ = await d.call("change", ["password": "replacement", "current": password])
    _ = await d.call("lock")
    _ = await d.call("unlock", args, failure: "invalid")
    _ = await d.call("unlock", ["password": "replacement"])
    _ = await d.call("lock")

    for _ in 0..<5 { _ = await d.call("unlock", wrong, failure: "invalid") }
    s = await d.call("unlock", ["password": "replacement"], failure: "throttled")
    precondition((s["retryAfter"] as! Int) > 0)
    let second = Driver()
    _ = await second.call("unlock", args, failure: "throttled")

    ownerPermitted = false
    _ = await second.call(
      "recover", ["password": "newpassword", "reason": "recover"], failure: "cancelled")
    precondition(lastPolicy == .deviceOwnerAuthentication)
    ownerPermitted = true
    s = await second.call("recover", ["password": "newpassword", "reason": "recover"])
    precondition(
      s["biometric"] as? Bool == false && s["delay"] as? Int == 300 && s["retryAfter"] as? Int == 0)
    _ = await second.call("lock")
    _ = await second.call("biometric", reason, failure: "unavailable")
    _ = await second.call("unlock", ["password": "replacement"], failure: "invalid")
    _ = await second.call("unlock", ["password": "newpassword"])
    _ = await second.call("disable", ["current": "wrong"], failure: "invalid")
    _ = await second.call("disable", ["current": "newpassword"])
    precondition(keychainData == nil)

    ownerPermitted = false
    _ = await second.call(
      "recover", ["password": "restored", "reason": "restore"], failure: "cancelled")
    precondition(keychainData == nil)
    ownerPermitted = true
    s = await second.call("recover", ["password": "restored", "reason": "restore"])
    precondition(s["delay"] as? Int == 0 && s["enabled"] as? Bool == true)
    _ = await second.call("setBiometric", ["value": true, "current": "restored", "reason": "bio"])
    _ = await second.call("change", ["password": "changed-via-bio", "reason": "bio"])
    _ = await second.call("lock")
    _ = await second.call("unlock", ["password": "changed-via-bio"])
    _ = await second.call("setBiometric", ["value": false, "reason": "bio"])
    _ = await second.call("disable", ["reason": "bio"], failure: "unavailable")
    _ = await second.call("disable", ["current": "changed-via-bio"])

    let accent = "e\u{0301}1234567"
    _ = await second.call("create", ["password": accent])
    _ = await second.call("lock")
    _ = await second.call("unlock", ["password": "é1234567"])
    _ = await second.call("disable", ["current": "é1234567"])

    writesFail = true
    _ = await d.call("create", args, failure: "protection_unavailable")
    writesFail = false
    readsFail = true
    _ = await d.call("status", failure: "protection_unavailable")
    readsFail = false
    keychainData = Data([1, 2, 3])
    _ = await d.call("status", failure: "protection_unavailable")

    keychainData = saved
    let stale: Any? = await withCheckedContinuation { ticket in
      d.send(FlutterMethodCall(method: "unlock", arguments: args)) { ticket.resume(returning: $0) }
      d.send(FlutterMethodCall(method: "lock", arguments: nil)) { _ in }
    }
    precondition((stale as? [String: Any])?["error"] as? String == "cancelled")
    _ = await d.call("setDelay", ["seconds": 60], failure: "denied")
    print(
      "PASS: native credentials KDF, settings, biometrics, reset, lock races, persistent throttling, fail closed"
    )
  }
}
