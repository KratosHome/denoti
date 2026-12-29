import AudioToolbox
import AVFoundation
import UniformTypeIdentifiers
import UserNotifications
#if os(iOS)
import Flutter
import UIKit
#else
import Cocoa
import FlutterMacOS
#endif

@MainActor
private final class CalendarChanges: NSObject {
  private let channel: FlutterMethodChannel

  init(_ messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "app.denoti.journal/calendar", binaryMessenger: messenger)
    super.init()
    for name in [Notification.Name.NSSystemClockDidChange, .NSSystemTimeZoneDidChange] {
      NotificationCenter.default.addObserver(
        self, selector: #selector(changed), name: name, object: nil)
    }
  }

  @objc private nonisolated func changed() {
    Task { @MainActor [weak self] in
      self?.channel.invokeMethod("changed", arguments: nil)
    }
  }
}

/// Both runners retain one instance. Cycle notifications use their own identifier
/// so replacing the planner's queue cannot cancel a private cycle reminder.
@MainActor
final class DenotiNotifications: NSObject, UNUserNotificationCenterDelegate {
  private let center = UNUserNotificationCenter.current()
  private var calendarChanges: CalendarChanges?
  private var lastUpdate: Task<Void, Never>?
  private var alarmChannel: FlutterMethodChannel?
  private var navigationChannel: FlutterMethodChannel?
  private static var pendingTap: String?
  private static var lastTap: (id: String, date: Date)?
  private var player: AVAudioPlayer?
  private var pickerResult: FlutterResult?

  func register(_ messenger: FlutterBinaryMessenger) {
    center.delegate = self
    calendarChanges = CalendarChanges(messenger)
    connectAlarms(messenger)
    let navigation = FlutterMethodChannel(
      name: "app.denoti.journal/navigation", binaryMessenger: messenger)
    navigationChannel = navigation
    navigation.setMethodCallHandler { call, result in
      guard call.method == "takePending" else { return result(FlutterMethodNotImplemented) }
      let tap = Self.pendingTap
      Self.pendingTap = nil
      result(tap)
    }
    let alerts = FlutterMethodChannel(name: "app.denoti.journal/alerts", binaryMessenger: messenger)
    alerts.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
    let cycle = FlutterMethodChannel(name: "app.denoti.journal/reminder", binaryMessenger: messenger)
    cycle.setMethodCallHandler { [weak self] call, result in
      guard call.method == "sync", let args = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.schedule(args, cycle: true, result: result)
    }
  }

  private func connectAlarms(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "app.denoti.journal/alarms", binaryMessenger: messenger)
    alarmChannel = channel
    NotificationCenter.default.removeObserver(
      self, name: .NSSystemTimeZoneDidChange, object: nil)
    NotificationCenter.default.addObserver(
      self, selector: #selector(timeZoneChanged), name: .NSSystemTimeZoneDidChange, object: nil)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(FlutterMethodNotImplemented) }
      let args = call.arguments as? [String: Any] ?? [:]
      if call.method == "settings" {
        #if os(iOS) && canImport(AlarmKit) && !targetEnvironment(macCatalyst)
        if #available(iOS 26.0, *), let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url, options: [:]) { result($0) }
          return
        }
        #endif
        self.openSettings(result)
        return
      }
      self.enqueue {
        let id = args["id"] as? Int ?? 0
        let action = args["action"] as? String ?? ""
        #if os(iOS) && canImport(AlarmKit) && !targetEnvironment(macCatalyst)
        if #available(iOS 26.0, *) {
          let system = DenotiSystemAlarms.shared
          switch call.method {
          case "sync": result(await system.sync(args))
          case "snapshot": result(system.snapshot())
          case "control": result(await system.control(action, id: id))
          default: result(FlutterMethodNotImplemented)
          }
          return
        }
        #endif
        let local = DenotiAlarmReminders.shared
        switch call.method {
        case "sync": result(await local.sync(args))
        case "snapshot": result(await local.snapshot())
        case "control": result(await local.control(action, id: id))
        default: result(FlutterMethodNotImplemented)
        }
      }
    }
    #if os(iOS) && canImport(AlarmKit) && !targetEnvironment(macCatalyst)
    if #available(iOS 26.0, *) {
      DenotiSystemAlarms.shared.startObserving { [weak self] in
        self?.alarmChannel?.invokeMethod("changed", arguments: nil)
      }
      // Remove any old notification-based schedules left after upgrading iOS.
      enqueue { await DenotiAlarmReminders.shared.clear() }
      return
    }
    #endif
    enqueue { await DenotiAlarmReminders.shared.startup() }
  }

  @objc private nonisolated func timeZoneChanged() {
    Task { @MainActor [weak self] in
      self?.alarmChannel?.invokeMethod("timeZoneChanged", arguments: nil)
    }
  }

  private func enqueue(_ work: @escaping @MainActor () async -> Void) {
    let previous = lastUpdate
    lastUpdate = Task {
      await previous?.value
      await work()
    }
  }

  /// Both the scene connection and the notification delegate may report a cold launch.
  /// Keep only the latest destination in memory until the diary is accessible.
  static func captureTap(_ response: UNNotificationResponse) {
    let notification = response.notification
    let id = notification.request.identifier
    guard response.actionIdentifier == UNNotificationDefaultActionIdentifier,
          lastTap?.id != id || lastTap?.date != notification.date,
          let destination = Alert.destination(for: notification.request) else { return }
    pendingTap = destination
    lastTap = (id, notification.date)
    let recipient = UNUserNotificationCenter.current().delegate as? DenotiNotifications
    recipient?.navigationChannel?.invokeMethod("pending", arguments: nil)
  }

  nonisolated func userNotificationCenter(
    _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    guard response.notification.request.identifier.hasPrefix("denoti.alarm.") else {
      Task { @MainActor in
        Self.captureTap(response)
        completionHandler()
      }
      return
    }
    Task { @MainActor in
      enqueue {
        await DenotiAlarmReminders.shared.handle(response)
        self.alarmChannel?.invokeMethod("changed", arguments: nil)
        completionHandler()
      }
    }
  }

  nonisolated func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if notification.request.identifier.hasPrefix("denoti.alarm.") {
      Task { @MainActor in
        DenotiAlarmReminders.shared.presented(notification)
        alarmChannel?.invokeMethod("changed", arguments: nil)
      }
    }
    let sound = notification.request.content.sound
    completionHandler(sound == nil ? [.banner, .list] : [.banner, .list, .sound])
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    let sound = args["sound"] as? String ?? ""
    do {
      switch call.method {
      case "sync":
        schedule(args, cycle: false, result: result)
      case "status":
        Task { result(await permission()) }
      case "requestPermission":
        Task { result(await permission(ask: true)) }
      case "settings":
        openSettings(result)
      case "installSounds":
        try SoundFiles.install(args)
        result(true)
      case "importSound":
        pickSound(result)
      case "preview":
        player?.stop()
        player = nil
        if sound == "system" {
          #if os(iOS)
          AudioServicesPlayAlertSound(1005)
          #else
          NSSound.beep()
          #endif
          return result(1000)
        }
        if sound != "silent" {
          let url: URL
          if args["alarm"] as? Bool == true {
            guard let alarm = SoundFiles.alarmURL(sound) else { throw SoundError.invalid }
            url = alarm
          } else {
            url = try SoundFiles.location(sound)
          }
          let preview = try AVAudioPlayer(contentsOf: url)
          guard preview.play() else { throw SoundError.invalid }
          player = preview
        }
        result(Int(((player?.duration ?? 0) * 1000).rounded(.up)))
      case "stopPreview":
        player?.stop()
        player = nil
        result(true)
      case "deleteSound":
        player?.stop()
        player = nil
        try SoundFiles.remove(sound)
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    } catch {
      result(SoundError.invalid.flutterError)
    }
  }

  private func permission(ask: Bool = false) async -> String {
    let settings = await center.notificationSettings()
    if ask && settings.authorizationStatus == .notDetermined {
      do {
        let granted = try await center.requestAuthorization(options: [.alert, .sound])
        return granted ? "ok" : "denied"
      } catch {
        return "error"
      }
    }
    switch settings.authorizationStatus {
    case .authorized, .provisional: return "ok"
    case .notDetermined: return "unset"
    default: return "denied"
    }
  }

  private func openSettings(_ result: @escaping FlutterResult) {
    #if os(iOS)
    let address: String
    if #available(iOS 16, *) {
      address = UIApplication.openNotificationSettingsURLString
    } else {
      address = UIApplication.openSettingsURLString
    }
    guard let url = URL(string: address) else { return result(false) }
    UIApplication.shared.open(url, options: [:]) { result($0) }
    #else
    let pane: String
    if #available(macOS 13, *) {
      pane = "com.apple.Notifications-Settings.extension"
    } else {
      pane = "com.apple.preference.notifications"
    }
    let url = URL(string: "x-apple.systempreferences:\(pane)?id=\(Bundle.main.bundleIdentifier ?? "")")
    result(url.map { NSWorkspace.shared.open($0) } ?? false)
    #endif
  }

  private func schedule(_ args: [String: Any], cycle: Bool, result: @escaping FlutterResult) {
    let ask = args["requestPermission"] as? Bool == true
    let previous = lastUpdate
    lastUpdate = Task {
      await previous?.value
      do {
        let incoming = try Alert.parse(args, cycle: cycle)
        let status = await permission(ask: ask)
        if status != "error" {
          try await reconcile(status == "ok" ? incoming : [], cycle: cycle)
        }
        if cycle {
          result(status == "ok" || (incoming.isEmpty && !ask))
        } else {
          result(status)
        }
      } catch {
        if cycle { result(false) } else { result("error") }
      }
    }
  }

  private func reconcile(_ requested: [Alert], cycle: Bool) async throws {
    let pending = await center.pendingNotificationRequests()
    let delivered = await center.deliveredNotifications()
    let changes = requested.filter { $0.trigger.nextTriggerDate() != nil }
    let wanted = Set(changes.map(\.id))
    func expired(_ id: String) -> Bool {
      (cycle ? id == Alert.cycleID : Alert.isPlanner(id)) && !wanted.contains(id)
    }
    let obsolete = pending.map(\.identifier).filter(expired)
    if !obsolete.isEmpty {
      center.removePendingNotificationRequests(withIdentifiers: obsolete)
    }
    let old = delivered.map(\.request.identifier).filter(expired)
    if !old.isEmpty {
      center.removeDeliveredNotifications(withIdentifiers: old)
    }
    // Adding an existing identifier replaces it atomically. Avoid re-registering
    // identical notifications on every foreground transition.
    let scheduled = Dictionary(uniqueKeysWithValues: pending.map { ($0.identifier, $0) })
    var failed = false
    for alert in changes where !alert.matches(scheduled[alert.id]) {
      do {
        try await center.add(alert.request)
      } catch {
        center.removePendingNotificationRequests(withIdentifiers: [alert.id])
        failed = true
      }
    }
    // Removal has no completion handler. Report a stale planner request
    // so the app retries the full replacement, including an empty queue.
    if !cycle && !obsolete.isEmpty {
      let remaining = await center.pendingNotificationRequests()
      if remaining.contains(where: { expired($0.identifier) }) {
        failed = true
      }
    }
    if failed { throw AlertError.scheduling }
  }

  private func pickSound(_ result: @escaping FlutterResult) {
    guard pickerResult == nil else { return result(SoundError.invalid.flutterError) }
    player?.stop()
    player = nil
    #if os(iOS)
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    guard let presenter = scenes.first(where: { $0.activationState == .foregroundActive })?
      .windows.first(where: { $0.isKeyWindow })?.rootViewController,
      presenter.presentedViewController == nil else {
      return result(SoundError.invalid.flutterError)
    }
    let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.audio], asCopy: false)
    picker.delegate = self
    picker.allowsMultipleSelection = false
    picker.isModalInPresentation = true
    pickerResult = result
    presenter.present(picker, animated: true)
    #else
    guard let window = NSApp.keyWindow ?? NSApp.mainWindow, window.attachedSheet == nil else {
      return result(SoundError.invalid.flutterError)
    }
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.audio]
    panel.canChooseDirectories = false
    panel.allowsMultipleSelection = false
    pickerResult = result
    panel.beginSheetModal(for: window) { [weak self] response in
      self?.importSelection(response == .OK ? panel.url : nil)
    }
    #endif
  }

  private func importSelection(_ url: URL?) {
    guard let result = pickerResult else { return }
    pickerResult = nil
    guard let url else { return result(nil) }
    Task {
      do {
        let info = try await Task.detached(priority: .userInitiated) {
          try SoundFiles.importAudio(url)
        }.value
        result(info)
      } catch {
        result(((error as? SoundError) ?? .invalid).flutterError)
      }
    }
  }
}

#if os(iOS)
extension DenotiNotifications: UIDocumentPickerDelegate {
  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    importSelection(urls.first)
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    importSelection(nil)
  }
}
#endif

private enum AlertError: Error {
  case invalid, scheduling
}

private struct Alert {
  static let cycleID = "app.denoti.journal.reminder"
  private static let journalPrefix = "denoti.journal."
  private static let goalPrefix = "denoti.goal."
  private static let timerPrefix = "denoti.timer."
  let id: String
  let components: DateComponents
  let body: String
  let sound: String

  static func isPlanner(_ id: String) -> Bool {
    id.hasPrefix("denoti.plan.") || id.hasPrefix("denoti.reminder.")
      || id.hasPrefix(journalPrefix) || id.hasPrefix(goalPrefix) || id.hasPrefix(timerPrefix)
  }

  // One identifier per local minute, independent of which presets selected it.
  private static func journalSlot(_ id: String) -> DateComponents? {
    let parts = id.dropFirst(journalPrefix.count).split(separator: ".", omittingEmptySubsequences: false)
    guard parts.count == 2, parts[0].count == 8, let key = Int(parts[0]), key >= 19000101,
          let minute = Int(parts[1]), (0..<1440).contains(minute), String(minute) == parts[1]
    else { return nil }
    let slot = DateComponents(
      calendar: Calendar(identifier: .gregorian),
      year: key / 10000, month: key / 100 % 100, day: key % 100,
      hour: minute / 60, minute: minute % 60, second: 0
    )
    return slot.isValidDate ? slot : nil
  }

  static func destination(for request: UNNotificationRequest) -> String? {
    if request.identifier.hasPrefix("denoti.app-limit."),
       request.trigger == nil || request.trigger is UNTimeIntervalNotificationTrigger {
      return "apps"
    }
    guard request.trigger is UNCalendarNotificationTrigger else { return nil }
    return destination(for: request.identifier)
  }

  static func destination(for id: String) -> String? {
    if id == cycleID { return "day" }
    if id.hasPrefix(journalPrefix) {
      guard journalSlot(id) != nil else { return nil }
      return "journal:\(id.dropFirst(journalPrefix.count).prefix(8))"
    }
    guard isPlanner(id) else { return nil }
    let parts = id.split(separator: ".", omittingEmptySubsequences: false)
    guard parts.count >= 4,
          parts[3].count == 8, let key = Int(parts[3]), key >= 19000101,
          DateComponents(calendar: Calendar(identifier: .gregorian),
                         year: key / 10000, month: key / 100 % 100, day: key % 100).isValidDate
    else { return nil }
    if parts[1] == "timer", parts[2] == "area" {
      guard parts.count == 5, !parts[4].isEmpty,
            parts[4].allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") })
      else { return nil }
      return "journal:\(key)"
    }
    guard let item = Int(parts[2]), item > 0, String(item) == parts[2] else { return nil }
    switch parts[1] {
    case "goal" where parts.count == 4:
      return "goal:\(item)"
    case "plan" where parts.count == 4:
      // An advance alert can fire the previous evening. Keep the occurrence date.
      return "task:\(key):\(item)"
    case "timer":
      // Open the parent task for both its own and its subtasks' timers.
      if parts.count != 4 {
        guard parts.count == 5, let child = Int(parts[4]), child > 0, String(child) == parts[4]
        else { return nil }
      }
      return "task:\(key):\(item)"
    case "reminder" where parts.count == 5:
      guard let minute = Int(parts[4]), (0..<1440).contains(minute), String(minute) == parts[4]
      else { return nil }
      return "reminder:\(item)"
    default:
      return nil
    }
  }

  static func parse(_ args: [String: Any], cycle: Bool) throws -> [Alert] {
    let items: [[String: Any]]
    if cycle {
      if args["date"] == nil || args["date"] is NSNull { return [] }
      items = [args]
    } else {
      guard let list = args["alerts"] as? [[String: Any]], list.count <= 60 else {
        throw AlertError.invalid
      }
      items = list
    }
    var ids: Set<String> = []
    return try items.map { data in
      guard let id = cycle ? cycleID : data["id"] as? String,
            cycle || isPlanner(id), ids.insert(id).inserted,
            let body = data["body"] as? String, !body.isEmpty else {
        throw AlertError.invalid
      }
      let sound = data["sound"] as? String ?? "system"
      if id.hasPrefix(timerPrefix) {
        guard destination(for: id) != nil, let deadline = data["deadline"] as? Int,
              deadline > 0, deadline <= 253_402_300_799 else { throw AlertError.invalid }
        // Pin the countdown to its absolute deadline, including repeated DST hours.
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0)!
        let components = utc.dateComponents(
          [.calendar, .timeZone, .year, .month, .day, .hour, .minute, .second],
          from: Date(timeIntervalSince1970: TimeInterval(deadline))
        )
        return Alert(id: id, components: components, body: body, sound: sound)
      }
      guard let date = data["date"] as? [Int], date.count == 5 else { throw AlertError.invalid }
      // Deliberately leave the time zone unspecified to follow local wall time.
      let components = DateComponents(
        calendar: Calendar(identifier: .gregorian),
        year: date[0], month: date[1], day: date[2], hour: date[3], minute: date[4], second: 0
      )
      guard components.isValidDate,
            !id.hasPrefix(journalPrefix) || journalSlot(id) == components
      else { throw AlertError.invalid }
      if id.hasPrefix(goalPrefix) {
        let key = date[0] * 10000 + date[1] * 100 + date[2]
        guard destination(for: id) != nil, id.hasSuffix(".\(key)") else { throw AlertError.invalid }
      }
      return Alert(id: id, components: components, body: body, sound: sound)
    }
  }

  var trigger: UNCalendarNotificationTrigger {
    UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
  }

  var request: UNNotificationRequest {
    let content = UNMutableNotificationContent()
    content.title = "Denoti"
    content.body = body
    content.sound = SoundFiles.notificationSound(sound)
    content.userInfo = ["denotiSound": sound]
    return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
  }

  func matches(_ existing: UNNotificationRequest?) -> Bool {
    guard let existing, let old = existing.trigger as? UNCalendarNotificationTrigger else {
      return false
    }
    let previous = old.dateComponents
    return existing.content.body == body && existing.content.userInfo["denotiSound"] as? String == sound
      && previous.year == components.year && previous.month == components.month
      && previous.day == components.day && previous.hour == components.hour
      && previous.minute == components.minute && previous.second == components.second
      && previous.timeZone == components.timeZone
  }
}

private enum SoundError: String, Error {
  case invalid, tooLong

  var flutterError: FlutterError {
    FlutterError(code: rawValue, message: nil, details: nil)
  }
}

enum SoundFiles {
  private static let builtins: Set<String> = ["dew", "orbit", "chime", "tide"]

  // AlarmKit resolves a filename, not a Flutter asset key. The versioned name
  // also invalidates requests scheduled with a previous edition of a melody.
  static func alarmURL(_ id: String) -> URL? {
    guard id != "system", id != "silent" else { return nil }
    let url: URL?
    if builtins.contains(id) {
      url = Bundle.main.url(forResource: "denoti_alarm_\(id)_v1", withExtension: "wav")
    } else {
      url = try? location(id)
    }
    guard let url, FileManager.default.isReadableFile(atPath: url.path),
          let audio = try? AVAudioFile(forReading: url),
          audio.length > 0, Double(audio.length) < audio.fileFormat.sampleRate * 30
    else { return nil }
    return url
  }

  private static func customID(_ uuid: UUID) -> String {
    "custom_\(uuid.uuidString.lowercased()).wav"
  }

  static func location(_ id: String) throws -> URL {
    let name: String
    if builtins.contains(id) {
      name = id + ".wav"
    } else {
      // Only accept identifiers minted here, never a path provided by Dart.
      let text = String(id.dropFirst("custom_".count).dropLast(".wav".count))
      guard let uuid = UUID(uuidString: text), customID(uuid) == id else {
        throw SoundError.invalid
      }
      name = id
    }
    let manager = FileManager.default
    let library = try manager.url(for: .libraryDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
    let sounds = library.appendingPathComponent("Sounds", isDirectory: true)
    try manager.createDirectory(at: sounds, withIntermediateDirectories: true)
    return sounds.appendingPathComponent(name)
  }

  static func notificationSound(_ id: String) -> UNNotificationSound? {
    if id == "silent" { return nil }
    guard let url = try? location(id), FileManager.default.fileExists(atPath: url.path) else {
      return .default
    }
    return UNNotificationSound(named: UNNotificationSoundName(rawValue: url.lastPathComponent))
  }

  static func install(_ sounds: [String: Any]) throws {
    for (id, value) in sounds {
      guard builtins.contains(id), let bytes = (value as? FlutterStandardTypedData)?.data,
            bytes.count > 44, bytes.starts(with: "RIFF".utf8),
            bytes[8..<12].elementsEqual("WAVE".utf8) else { throw SoundError.invalid }
      let url = try location(id)
      if (try? Data(contentsOf: url)) != bytes { try bytes.write(to: url, options: .atomic) }
    }
  }

  static func remove(_ id: String) throws {
    guard !builtins.contains(id) else { throw SoundError.invalid }
    let url = try location(id)
    if FileManager.default.fileExists(atPath: url.path) {
      try FileManager.default.removeItem(at: url)
    }
  }

  static func importAudio(_ source: URL) throws -> [String: String] {
    let scoped = source.startAccessingSecurityScopedResource()
    defer { if scoped { source.stopAccessingSecurityScopedResource() } }
    let id = customID(UUID())
    let destination = try location(id)
    var coordinationError: NSError?
    var outcome: Result<Void, Error>?
    NSFileCoordinator().coordinate(
      readingItemAt: source, options: .withoutChanges, error: &coordinationError
    ) { url in
      outcome = Result { try transcode(url, to: destination) }
    }
    do {
      guard coordinationError == nil, let outcome else { throw SoundError.invalid }
      try outcome.get()
    } catch {
      try? FileManager.default.removeItem(at: destination)
      throw error
    }
    let label = source.deletingPathExtension().lastPathComponent
      .components(separatedBy: .controlCharacters).joined()
      .trimmingCharacters(in: .whitespacesAndNewlines)
    return ["id": id, "label": String((label.isEmpty ? source.lastPathComponent : label).prefix(60))]
  }

  // Decode in bounded buffers, checking actual output duration as well as
  // the container's estimate. Apple notification sounds must be under 30 s.
  static func transcode(_ source: URL, to destination: URL) throws {
    let input = try AVAudioFile(forReading: source)
    let format = input.processingFormat
    let sampleRate = 44_100.0
    guard input.length > 0, (1...8).contains(format.channelCount),
          (8_000...192_000).contains(format.sampleRate) else { throw SoundError.invalid }
    if Double(input.length) / format.sampleRate >= 30 { throw SoundError.tooLong }
    guard let target = AVAudioFormat(
      commonFormat: .pcmFormatInt16, sampleRate: sampleRate, channels: 1, interleaved: true
    ), let converter = AVAudioConverter(from: format, to: target),
       let incoming = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 4096),
       let outgoing = AVAudioPCMBuffer(pcmFormat: target, frameCapacity: 4096) else {
      throw SoundError.invalid
    }
    converter.downmix = true
    let output = try AVAudioFile(
      forWriting: destination, settings: target.settings, commonFormat: .pcmFormatInt16, interleaved: true
    )
    var frames = 0
    while true {
      var conversionError: NSError?
      var readError: Error?
      let status = converter.convert(to: outgoing, error: &conversionError) { size, state in
        guard input.framePosition < input.length else {
          state.pointee = .endOfStream
          return nil
        }
        do {
          try input.read(into: incoming, frameCount: min(size, incoming.frameCapacity))
          if incoming.frameLength > 0 {
            state.pointee = .haveData
            return incoming
          }
        } catch let error as NSError {
          // Some compressed formats estimate length and return eofErr on the final read.
          if error.domain != NSOSStatusErrorDomain || error.code != Int(kAudioFileEndOfFileError) {
            readError = error
          }
        }
        state.pointee = .endOfStream
        return nil
      }
      guard conversionError == nil, readError == nil, status != .error else {
        throw SoundError.invalid
      }
      if outgoing.frameLength > 0 {
        frames += Int(outgoing.frameLength)
        if frames >= Int(sampleRate * 30) { throw SoundError.tooLong }
        try output.write(from: outgoing)
      }
      if status == .endOfStream { break }
      if outgoing.frameLength == 0 { throw SoundError.invalid }
    }
    if frames == 0 { throw SoundError.invalid }
  }
}
