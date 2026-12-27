#if os(iOS) && canImport(AlarmKit) && !targetEnvironment(macCatalyst)
import ActivityKit
import AlarmKit
import AppIntents
import Foundation
import SwiftUI

@available(iOS 26.0, *)
private struct DenotiAlarmMetadata: AlarmMetadata {}

// A secondary action can start Denoti in the background. Only an opaque, locally
// registered occurrence ID is accepted; the intent cannot create arbitrary alarms.
@available(iOS 26.0, *)
struct DenotiSnoozeIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Snooze Denoti alarm"
  static var isDiscoverable: Bool { false }

  @Parameter(title: "Alarm ID") var alarmID: String

  init() {}
  init(id: UUID) { alarmID = id.uuidString }

  func perform() async throws -> some IntentResult {
    guard let uuid = UUID(uuidString: alarmID),
          await DenotiSystemAlarms.shared.snoozeFromSystem(uuid) else {
      throw SignalError.unavailable
    }
    return .result()
  }
}

private enum SignalError: Error {
  case invalid, unavailable
}

@available(iOS 26.0, *)
struct DenotiAlarmSignal: Codable, Hashable {
  let owner: Int
  let title, sound, stopLabel, snoozeLabel: String
  // Keep the actual AlarmKit filename in the schedule key. Older registries
  // decode it as nil and a recovered or updated sound triggers a new schedule.
  private(set) var soundFile: String?
  let hour, minute: Int
  var weekdays: [Int]
  var fireDate: Date?
  var canSnooze: Bool
  var deferred = false
  var handledAt: Date?

  // A weekly UUID survives each firing. Its last action is not a schedule edit.
  var scheduleKey: Self {
    var key = self
    key.handledAt = nil
    return key
  }

  init(
    _ row: [String: Any], stop: String, snooze: String,
    resolveSound: (String) -> URL? = SoundFiles.alarmURL
  ) throws {
    guard let id = row["id"] as? Int, id > 0,
          let body = row["body"] as? String, !body.isEmpty,
          let date = row["date"] as? [Int], date.count == 5 else {
      throw SignalError.invalid
    }
    let calendar = Calendar(identifier: .gregorian)
    let components = DateComponents(
      calendar: calendar, year: date[0], month: date[1], day: date[2],
      hour: date[3], minute: date[4], second: 0
    )
    let days = row["weekdays"] as? [Int] ?? []
    guard components.isValidDate, let time = components.date,
          days.allSatisfy({ (1...7).contains($0) }) else { throw SignalError.invalid }
    owner = id
    title = body
    sound = row["sound"] as? String ?? "system"
    soundFile = resolveSound(sound)?.lastPathComponent
    canSnooze = row["snooze"] as? Bool ?? false
    stopLabel = stop
    snoozeLabel = snooze
    hour = date[3]
    minute = date[4]
    weekdays = Set(days).sorted()
    // A relative alarm follows local wall time. Its next date changes on each
    // occurrence and must not count as an edit of the weekly schedule.
    fireDate = days.isEmpty ? time : nil
  }

  var schedule: Alarm.Schedule {
    if let fireDate { return .fixed(fireDate) }
    let names: [Locale.Weekday] = [
      .monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday,
    ]
    return .relative(.init(
      time: .init(hour: hour, minute: minute),
      repeats: .weekly(weekdays.map { names[$0 - 1] })
    ))
  }

  static let actionWindow: TimeInterval = 3600

  func acceptsSnooze(
    at now: Date, alerting: Bool, calendar: Calendar = Calendar(identifier: .gregorian)
  ) -> Bool {
    guard canSnooze, !deferred else { return false }
    if let handledAt, fireDate != nil || abs(now.timeIntervalSince(handledAt)) <= Self.actionWindow {
      return false
    }
    if alerting { return true }
    // A custom intent can arrive after iOS dismissed the alert. Reject stale
    // tokens and future alarms even if the registry has not yet been pruned.
    let recent: Date
    if let fireDate {
      recent = fireDate
    } else {
      let match = DateComponents(hour: hour, minute: minute, second: 0)
      guard let fired = calendar.nextDate(
        after: now.addingTimeInterval(1), matching: match, matchingPolicy: .strict,
        direction: .backward
      ), weekdays.contains((calendar.component(.weekday, from: fired) + 5) % 7 + 1)
      else { return false }
      recent = fired
    }
    return (0...Self.actionWindow).contains(now.timeIntervalSince(recent))
  }

  func delayed(at now: Date) -> Self {
    var copy = self
    copy.soundFile = SoundFiles.alarmURL(sound)?.lastPathComponent
    copy.fireDate = now.addingTimeInterval(10 * 60)
    copy.weekdays = []
    copy.canSnooze = false
    copy.deferred = true
    return copy
  }

  private var alertSound: AlertConfiguration.AlertSound {
    guard let soundFile else { return .default }
    return .named(soundFile)
  }

  fileprivate func matchesWhileRinging(_ requested: Self) -> Bool {
    var key = scheduleKey
    key.soundFile = requested.soundFile
    return key == requested
  }

  fileprivate func configuration(id: UUID) -> AlarmManager.AlarmConfiguration<DenotiAlarmMetadata> {
    let secondary = canSnooze ? AlarmButton(
      text: "\(snoozeLabel)", textColor: .white, systemImageName: "zzz"
    ) : nil
    let alert: AlarmPresentation.Alert
    if #available(iOS 26.1, *) {
      alert = .init(
        title: "\(title)", secondaryButton: secondary,
        secondaryButtonBehavior: canSnooze ? .custom : nil
      )
    } else {
      alert = .init(
        title: "\(title)",
        stopButton: .init(text: "\(stopLabel)", textColor: .white, systemImageName: "stop.fill"),
        secondaryButton: secondary, secondaryButtonBehavior: canSnooze ? .custom : nil
      )
    }
    let attributes = AlarmAttributes<DenotiAlarmMetadata>(
      presentation: AlarmPresentation(alert: alert),
      tintColor: Color(red: 0.76, green: 0.69, blue: 1)
    )
    return .alarm(
      schedule: schedule, attributes: attributes,
      secondaryIntent: canSnooze ? DenotiSnoozeIntent(id: id) : nil, sound: alertSound
    )
  }
}

@available(iOS 26.0, *)
@MainActor final class DenotiSystemAlarms {
  static let shared = DenotiSystemAlarms()
  private let manager = AlarmManager.shared
  private var observer: Task<Void, Never>?
  private var tail: Task<Void, Never>?
  private var failure: String?

  // AlarmKit exposes the UUID and schedule but not the configured sound, title
  // or the owning SQLite row. Retain this mapping across cold intent launches.
  private typealias Registry = [UUID: DenotiAlarmSignal]
  private var cache: Registry?

  private func registryURL() throws -> URL {
    let root = try FileManager.default.url(
      for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true
    )
    return root.appendingPathComponent("denoti-system-alarms.plist")
  }

  private func read() throws -> Registry {
    if let cache { return cache }
    do {
      let data = try Data(contentsOf: registryURL())
      let value = try PropertyListDecoder().decode(Registry.self, from: data)
      cache = value
      return value
    } catch CocoaError.fileReadNoSuchFile {
      return [:]
    }
  }

  private func save(_ records: Registry) throws {
    if records == cache || (records.isEmpty && cache == nil) { return }
    var url = try registryURL()
    let data = try PropertyListEncoder().encode(records)
    try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    var flags = URLResourceValues()
    flags.isExcludedFromBackup = true
    try? url.setResourceValues(flags)
    cache = records
  }

  func startObserving(_ changed: @escaping @MainActor () -> Void) {
    observer?.cancel()
    observer = Task {
      for await _ in manager.alarmUpdates {
        guard !Task.isCancelled else { break }
        changed()
      }
    }
  }

  // AppIntents can run while Flutter is awaiting an AlarmManager write.
  private func serialized<T>(_ operation: @escaping @MainActor () async -> T) async -> T {
    let previous = tail
    let next = Task {
      await previous?.value
      return await operation()
    }
    tail = Task { _ = await next.value }
    return await next.value
  }

  // Revocation can remove alarms before cancellation, or prevent reading the
  // list altogether. Release a handover only after verifying the remaining IDs.
  nonisolated static func cancelWhileRevoked(
    known: Set<UUID>, keeping: Set<UUID>,
    current: () throws -> Set<UUID>, cancel: (UUID) throws -> Void
  ) -> Bool {
    let candidates = (try? current()) ?? known
    for id in candidates.subtracting(keeping) { try? cancel(id) }
    guard let remaining = try? current() else { return false }
    return remaining.isSubset(of: keeping)
  }

  func sync(_ args: [String: Any]) async -> [String: Any] {
    await serialized { [self] in
      failure = nil
      var cancellationsConfirmed = false
      do {
        if args["requestPermission"] as? Bool == true && manager.authorizationState == .notDetermined {
          _ = try await manager.requestAuthorization()
        }
        if manager.authorizationState == .authorized {
          try await reconcile(args)
        } else if let ids = args["activeIds"] as? [Int] {
          // A user can edit or turn off an alarm while access is revoked.
          // Discard its old action token even if iOS already removed the alarm.
          let keep = Set(ids).subtracting(args["cancelIds"] as? [Int] ?? [])
          let records = try read()
          let retained = records.filter { keep.contains($0.value.owner) }
          let cleared = Self.cancelWhileRevoked(
            known: Set(records.keys), keeping: Set(retained.keys),
            current: { Set(try manager.alarms.map(\.id)) },
            cancel: { try manager.cancel(id: $0) }
          )
          try save(retained)
          cancellationsConfirmed = cleared
        }
      } catch AlarmManager.AlarmError.maximumLimitReached {
        failure = "limit"
      } catch {
        failure = "error"
      }
      var result = snapshot()
      if cancellationsConfirmed { result["cancellationsConfirmed"] = true }
      return result
    }
  }

  private func reconcile(_ args: [String: Any]) async throws {
    guard let rows = args["alarms"] as? [[String: Any]],
          let active = args["activeIds"] as? [Int] else { throw SignalError.invalid }
    let now = Date()
    let enabled = Set(active)
    let reset = Set(args["cancelIds"] as? [Int] ?? [])
    // Validate each file once per sync, including absent or damaged files.
    var files = [String: URL?]()
    func resolveSound(_ id: String) -> URL? {
      if let cached = files[id] { return cached }
      let url = SoundFiles.alarmURL(id)
      files.updateValue(url, forKey: id)
      return url
    }
    let next = try rows.map {
      try DenotiAlarmSignal(
        $0, stop: args["stopLabel"] as? String ?? "Stop",
        snooze: args["snoozeLabel"] as? String ?? "Snooze",
        resolveSound: resolveSound
      )
    }.filter { enabled.contains($0.owner) && ($0.fireDate.map { $0 > now } ?? true) }
    var missing = Set(next)
    let old = try read()
    let current = try manager.alarms
    var retained = Registry()
    for alarm in current {
      let id = alarm.id
      if let record = old[id], enabled.contains(record.owner), !reset.contains(record.owner) {
        // A sound-file migration must not dismiss a ringing weekly alarm.
        // Keep its original key so the next non-ringing sync can migrate it.
        if alarm.state == .alerting, let match = missing.first(where: record.matchesWhileRinging) {
          missing.remove(match)
          retained[id] = record
          continue
        }
        let requested = missing.remove(record.scheduleKey) != nil
        // A firing one-off no longer appears in the future slot list. A
        // weekly alarm, however, would keep repeating if superseded here.
        let currentOneOff = alarm.state == .alerting && record.fireDate != nil
        if requested || record.deferred || currentOneOff {
          retained[id] = record
          continue
        }
      }
      try manager.cancel(id: id)
    }
    // The OS may dismiss a fixed alert immediately before its custom intent
    // starts the app. Keep the just-fired ID through that cold-start sync.
    for (id, entry) in old where retained[id] == nil && entry.canSnooze {
      if enabled.contains(entry.owner), !reset.contains(entry.owner),
         entry.handledAt == nil, let fire = entry.fireDate,
         (0...DenotiAlarmSignal.actionWindow).contains(now.timeIntervalSince(fire)) {
        retained[id] = entry
      }
    }
    var additions = [(UUID, DenotiAlarmSignal)]()
    for record in next where missing.remove(record) != nil {
      let id = UUID()
      retained[id] = record
      additions.append((id, record))
    }
    try save(retained)
    for (id, entry) in additions {
      _ = try await manager.schedule(id: id, configuration: entry.configuration(id: id))
    }
  }

  func snapshot() -> [String: Any] {
    var status: String
    var soundFallback = false
    var ringing = Set<Int>()
    var snoozedRinging = Set<Int>()
    var snoozed = [String: Int]()
    switch manager.authorizationState {
    case .notDetermined: status = failure ?? "unset"
    case .denied: status = "denied"
    case .authorized:
      status = failure ?? "ok"
      do {
        let records = try read()
        for alarm in try manager.alarms {
          guard let entry = records[alarm.id] else { continue }
          if entry.sound != "system" && entry.soundFile == nil { soundFallback = true }
          if alarm.state == .alerting {
            ringing.insert(entry.owner)
            if entry.deferred { snoozedRinging.insert(entry.owner) }
          } else if entry.deferred, let date = entry.fireDate, date > Date() {
            snoozed[String(entry.owner)] = Int(date.timeIntervalSince1970 * 1000)
          }
        }
      } catch { status = "error" }
    @unknown default: status = "error"
    }
    return [
      "mode": "alarm", "status": status, "ringing": ringing.sorted(),
      "soundFallback": soundFallback,
      "snoozed": snoozed, "snoozedRinging": snoozedRinging.sorted(),
    ]
  }

  func control(_ action: String, id: Int) async -> Bool {
    await serialized { [self] in
      do {
        var records = try read()
        let alarms = try manager.alarms.filter { records[$0.id]?.owner == id }
        if let current = alarms.first(where: { $0.state == .alerting }) {
          if action == "snooze" { return try await deferOnce(current.id) }
          guard action == "stop" else { return false }
          try manager.stop(id: current.id)
          if records[current.id]?.canSnooze == true {
            records[current.id]?.handledAt = Date()
            try save(records)
          }
          return true
        }
        if action == "stop", let delayed = alarms.first(where: { records[$0.id]?.deferred == true }) {
          try manager.cancel(id: delayed.id)
          return true
        }
      } catch { return false }
      return false
    }
  }

  fileprivate func snoozeFromSystem(_ id: UUID) async -> Bool {
    await serialized { [self] in (try? await deferOnce(id)) ?? false }
  }

  private func deferOnce(_ id: UUID) async throws -> Bool {
    var records = try read()
    guard let original = records[id], original.canSnooze,
          manager.authorizationState == .authorized else { return false }
    let alarms = try manager.alarms
    if alarms.contains(where: {
      records[$0.id]?.owner == original.owner && records[$0.id]?.deferred == true
    }) { return true }

    // A separate fixed alert leaves the weekly series intact. There is no
    // countdown Live Activity and the deferred alert has no secondary action.
    let now = Date()
    let alerting = alarms.contains { $0.id == id && $0.state == .alerting }
    guard original.acceptsSnooze(at: now, alerting: alerting) else { return false }
    let delayed = original.delayed(at: now)
    let token = UUID()
    records[id]?.handledAt = now
    records[token] = delayed
    try save(records)
    do {
      _ = try await manager.schedule(id: token, configuration: delayed.configuration(id: token))
    } catch {
      records[id] = original
      records[token] = nil
      try save(records)
      throw error
    }
    if try manager.alarms.contains(where: { $0.id == id && $0.state == .alerting }) {
      try manager.stop(id: id)
    }
    return true
  }
}
#endif
