import CommonCrypto
import Foundation
import LocalAuthentication
import Security
#if os(iOS)
import Flutter
#else
import FlutterMacOS
#endif

private enum AccessFailure: String, Error {
  case invalid, cancelled, unavailable, throttled, weak, denied
}

private struct VaultFailure: Error {}

/// The Keychain holds one versioned record, never the journal or the user's password.
private struct JournalCredential: Codable, Equatable {
  let version: Int
  let salt: Data
  let verifier: Data
  var enrollment: Data?
  var delay = 0
  var failures = 0
  var retryAt = Date.distantPast

  var retryAfter: Int {
    Int(min(300, max(0, retryAt.timeIntervalSinceNow.rounded(.up))))
  }

  mutating func failedAttempt() {
    failures = min(9, failures + 1)
    if failures >= 5 {
      retryAt = Date().addingTimeInterval(min(300, 30 * pow(2, Double(failures - 5))))
    }
  }

  mutating func clearFailures() {
    failures = 0
    retryAt = .distantPast
  }
}

// Ad-hoc Mac builds use the login Keychain. Never switch stores on a read error.
#if os(macOS)
private let protectedKeychain: Bool = {
  guard let task = SecTaskCreateFromSelf(nil) else { return false }
  return SecTaskCopyValueForEntitlement(
    task, "com.apple.application-identifier" as CFString, nil) != nil
}()
#else
private let protectedKeychain = true
#endif

// Sync credentials and local journal protection have separate lifetimes.
private enum DeviceVault {
  private static let queue = DispatchQueue(label: "app.denoti.journal.device_vault")
  private static let limit = 64 * 1024

  @MainActor
  static func register(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "app.denoti.journal/device_vault", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let method = call.method
      guard ["read", "write", "clear"].contains(method) else {
        return result(FlutterMethodNotImplemented)
      }
      let value = call.arguments as? String
      queue.async {
        do {
          let response = try perform(method, value)
          DispatchQueue.main.async { result(response) }
        } catch {
          DispatchQueue.main.async { result(FlutterError(code: "unavailable", message: nil, details: nil)) }
        }
      }
    }
  }

  private static func perform(_ method: String, _ value: String?) throws -> String? {
    var query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: (Bundle.main.bundleIdentifier ?? "app.denoti.journal") + ".device-vault",
      kSecAttrAccount as String: "sync-v1",
      kSecAttrSynchronizable as String: false,
    ]
    #if os(macOS)
    query[kSecUseDataProtectionKeychain as String] = protectedKeychain
    #endif
    switch method {
    case "read":
      query[kSecReturnData as String] = true
      query[kSecMatchLimit as String] = kSecMatchLimitOne
      var output: CFTypeRef?
      let status = SecItemCopyMatching(query as CFDictionary, &output)
      if status == errSecItemNotFound { return nil }
      guard status == errSecSuccess, let data = output as? Data, data.count <= limit,
        let text = String(data: data, encoding: .utf8)
      else { throw VaultFailure() }
      return text
    case "write":
      guard let value, value.utf8.count <= limit else { throw VaultFailure() }
      let data = [kSecValueData as String: Data(value.utf8)]
      let status = SecItemUpdate(query as CFDictionary, data as CFDictionary)
      if status == errSecItemNotFound {
        query.merge(data) { _, next in next }
        if protectedKeychain {
          query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        }
        guard SecItemAdd(query as CFDictionary, nil) == errSecSuccess else { throw VaultFailure() }
      } else if status != errSecSuccess {
        throw VaultFailure()
      }
    case "clear":
      let status = SecItemDelete(query as CFDictionary)
      guard status == errSecSuccess || status == errSecItemNotFound else { throw VaultFailure() }
    default: throw VaultFailure()
    }
    return nil
  }
}

// SecItem operations and password derivation must never block Flutter's platform thread.
private actor JournalVault {
  private let service = (Bundle.main.bundleIdentifier ?? "app.denoti.journal") + ".protection"

  private var query: [String: Any] {
    var attributes: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: "journal",
    ]
    #if os(macOS)
    attributes[kSecUseDataProtectionKeychain as String] = protectedKeychain
    #endif
    return attributes
  }

  func read() throws -> JournalCredential? {
    var lookup = query
    lookup[kSecReturnData as String] = true
    lookup[kSecMatchLimit as String] = kSecMatchLimitOne
    var output: CFTypeRef?
    let status = SecItemCopyMatching(lookup as CFDictionary, &output)
    if status == errSecItemNotFound { return nil }
    guard status == errSecSuccess, let data = output as? Data else { throw VaultFailure() }
    let record = try PropertyListDecoder().decode(JournalCredential.self, from: data)
    guard record.version == 1, record.salt.count == 16, record.verifier.count == 32,
      [0, 60, 300].contains(record.delay), (0...9).contains(record.failures),
      record.retryAt.timeIntervalSince1970.isFinite, record.enrollment?.isEmpty != true
    else { throw VaultFailure() }
    return record
  }

  func save(_ next: JournalCredential?, replacing previous: JournalCredential?) throws {
    guard next != previous else { return }
    let status: OSStatus
    if let next {
      var values = [kSecValueData as String: try PropertyListEncoder().encode(next) as Any]
      if previous == nil {
        values.merge(query) { _, value in value }
        if protectedKeychain {
          values[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        }
        status = SecItemAdd(values as CFDictionary, nil)
      } else {
        status = SecItemUpdate(query as CFDictionary, values as CFDictionary)
      }
    } else {
      status = SecItemDelete(query as CFDictionary)
    }
    guard status == errSecSuccess else { throw VaultFailure() }
  }

  func create(_ password: String) throws -> JournalCredential {
    guard password.count >= 8 else { throw AccessFailure.weak }
    var salt = Data(count: 16)
    let status = salt.withUnsafeMutableBytes { buffer in
      SecRandomCopyBytes(kSecRandomDefault, buffer.count, buffer.baseAddress!)
    }
    guard status == errSecSuccess else { throw VaultFailure() }
    return JournalCredential(version: 1, salt: salt, verifier: try derive(password, salt))
  }

  func matches(_ password: String, _ record: JournalCredential) throws -> Bool {
    let derived = try derive(password, record.salt)
    return derived.withUnsafeBytes { actual in
      record.verifier.withUnsafeBytes { expected in
        timingsafe_bcmp(actual.baseAddress!, expected.baseAddress!, actual.count) == 0
      }
    }
  }

  private func derive(_ password: String, _ salt: Data) throws -> Data {
    let normalized = password.precomposedStringWithCanonicalMapping
    var verifier = Data(count: 32)
    let status = verifier.withUnsafeMutableBytes { destination in
      salt.withUnsafeBytes { bytes in
        normalized.withCString { chars in
          CCKeyDerivationPBKDF(
            CCPBKDFAlgorithm(kCCPBKDF2), chars, normalized.utf8.count,
            bytes.bindMemory(to: UInt8.self).baseAddress, bytes.count,
            CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), 600_000,
            destination.bindMemory(to: UInt8.self).baseAddress, destination.count)
        }
      }
    }
    guard status == kCCSuccess else { throw VaultFailure() }
    return verifier
  }
}

@MainActor
final class DenotiProtection {
  private let vault = JournalVault()
  private var authenticatedSalt: Data?
  private var evaluation: LAContext?
  private var pending: Task<Void, Never>?
  private var generation = 0

  func register(_ messenger: FlutterBinaryMessenger) {
    DeviceVault.register(messenger)
    let channel = FlutterMethodChannel(
      name: "app.denoti.journal/protection", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(FlutterMethodNotImplemented) }
      self.enqueue(call.method, call.arguments as? [String: Any] ?? [:], result)
    }
  }

  // Serialize read/modify/write. Lock invalidates the current request immediately, even
  // while a system prompt or an expensive password check is still in flight.
  private func enqueue(_ method: String, _ args: [String: Any], _ result: @escaping FlutterResult) {
    if method == "lock" {
      generation &+= 1
      authenticatedSalt = nil
      evaluation?.invalidate()
    }
    let previous = pending
    let ticket = generation
    pending = Task {
      await previous?.value
      do {
        let original = try await vault.read()
        if authenticatedSalt != original?.salt { authenticatedSalt = nil }
        var record = original
        var failure: AccessFailure?
        if method != "status" && method != "lock" {
          do {
            guard generation == ticket else { throw AccessFailure.cancelled }
            record = try await update(method, args, original, ticket)
            guard generation == ticket else { throw AccessFailure.cancelled }
            try await vault.save(record, replacing: original)
            if generation == ticket {
              authenticatedSalt = record?.salt
            } else {
              failure = .cancelled
            }
          } catch let error as AccessFailure {
            record = original
            if error == .invalid {
              record?.failedAttempt()
              try await vault.save(record, replacing: original)
            }
            failure = generation == ticket ? error : .cancelled
          }
        }
        result(snapshot(record, failure))
      } catch {
        authenticatedSalt = nil
        result(FlutterError(code: "protection_unavailable", message: nil, details: nil))
      }
    }
  }

  private func update(
    _ method: String, _ args: [String: Any], _ original: JournalCredential?, _ ticket: Int
  ) async throws -> JournalCredential? {
    let password = args["password"] as? String ?? ""
    let reason = args["reason"] as? String ?? ""
    if method == "create" {
      guard original == nil else { throw AccessFailure.denied }
      return try await vault.create(password)
    }
    if method == "recover" {
      guard password.count >= 8 else { throw AccessFailure.weak }
      _ = try await authenticate(.deviceOwnerAuthentication, reason, ticket)
      var replacement = try await vault.create(password)
      // A restored journal may have its protection flag but no device-only Keychain item.
      replacement.delay = original?.delay ?? 0
      return replacement
    }

    guard var record = original else { throw AccessFailure.denied }
    if method != "unlock" && method != "biometric" {
      guard authenticatedSalt == record.salt else { throw AccessFailure.denied }
    }
    if method == "setDelay" {
      guard let value = args["seconds"] as? Int, [0, 60, 300].contains(value)
      else { throw AccessFailure.denied }
      record.delay = value
      return record
    }
    guard ["unlock", "biometric", "change", "disable", "setBiometric"].contains(method)
    else { throw AccessFailure.denied }
    let current = method == "unlock" ? password : args["current"] as? String
    let enable = args["value"] as? Bool
    if method == "setBiometric" && (enable == nil || (enable == true && current == nil)) {
      throw AccessFailure.denied
    }
    if let current, method != "biometric" {
      guard record.retryAfter == 0 else { throw AccessFailure.throttled }
      guard try await vault.matches(current, record) else { throw AccessFailure.invalid }
    } else {
      guard let expected = record.enrollment else { throw AccessFailure.unavailable }
      let context = try await authenticate(.deviceOwnerAuthenticationWithBiometrics, reason, ticket)
      guard enrollment(context) == expected else { throw AccessFailure.unavailable }
    }
    guard generation == ticket else { throw AccessFailure.cancelled }
    record.clearFailures()
    switch method {
    case "change":
      var replacement = try await vault.create(password)
      replacement.delay = record.delay
      replacement.enrollment = record.enrollment
      return replacement
    case "disable":
      return nil
    case "setBiometric":
      if enable == true {
        let context = try await authenticate(.deviceOwnerAuthenticationWithBiometrics, reason, ticket)
        guard let hash = enrollment(context), !hash.isEmpty else { throw AccessFailure.unavailable }
        record.enrollment = hash
      } else {
        record.enrollment = nil
      }
    default:
      break
    }
    return record
  }

  private func authenticate(_ policy: LAPolicy, _ reason: String, _ ticket: Int) async throws -> LAContext {
    let context = LAContext()
    guard !reason.isEmpty, context.canEvaluatePolicy(policy, error: nil)
    else { throw AccessFailure.unavailable }
    if policy == .deviceOwnerAuthenticationWithBiometrics { context.localizedFallbackTitle = "" }
    evaluation = context
    defer { evaluation = nil }
    do {
      guard try await context.evaluatePolicy(policy, localizedReason: reason), generation == ticket
      else { throw AccessFailure.cancelled }
      return context
    } catch let error as LAError {
      switch error.code {
      case .userCancel, .systemCancel, .appCancel, .userFallback:
        throw AccessFailure.cancelled
      case .authenticationFailed:
        throw AccessFailure.denied
      default:
        throw AccessFailure.unavailable
      }
    } catch {
      throw AccessFailure.cancelled
    }
  }

  private func enrollment(_ context: LAContext) -> Data? {
    if #available(iOS 18, macOS 15, *) { return context.domainState.biometry.stateHash }
    return context.evaluatedPolicyDomainState
  }

  private func snapshot(_ record: JournalCredential?, _ error: AccessFailure?) -> [String: Any] {
    let context = LAContext()
    var kind = "none"
    if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) {
      switch context.biometryType {
      case .faceID: kind = "face"
      case .touchID: kind = "touch"
      default: break
      }
    }
    var values: [String: Any] = [
      "enabled": record != nil, "kind": kind, "delay": record?.delay ?? 0,
      "biometric": kind != "none" && record?.enrollment != nil && record?.enrollment == enrollment(context),
      "retryAfter": record?.retryAfter ?? 0, "accepted": error == nil,
    ]
    if let error { values["error"] = error.rawValue }
    return values
  }
}
