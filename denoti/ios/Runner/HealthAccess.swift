import Flutter
import HealthKit
import UIKit

final class HealthAccess: NSObject {
  private lazy var store = HKHealthStore()
  private var watches: [WatchScope: (id: Int64, query: HKAnchoredObjectQuery?)] = [:]
  private var foreground = ForegroundReads()
  private static let choicesQueue = DispatchQueue(label: "app.denoti.journal.health.choices")

  private static var available: Bool {
    UIDevice.current.userInterfaceIdiom == .phone && HKHealthStore.isHealthDataAvailable()
  }

  static func register(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "app.denoti.journal/health", binaryMessenger: messenger)
    let access = HealthAccess()
    channel.setMethodCallHandler { call, result in
      access.handle(call, result)
    }
    for scope in WatchScope.allCases {
      let changes = FlutterEventChannel(
        name: "app.denoti.journal/health/\(scope.rawValue)", binaryMessenger: messenger)
      changes.setStreamHandler(ChangeHandler(access, scope))
    }
    NotificationCenter.default.addObserver(
      access, selector: #selector(leaveForeground),
      name: UIApplication.didEnterBackgroundNotification, object: nil)
  }

  private static func error(_ code: String) -> FlutterError {
    FlutterError(code: code, message: nil, details: nil)
  }

  private static func failure(_ error: Error?) -> FlutterError {
    switch (error as? HKError)?.code {
    case .errorUserCanceled: return self.error("cancelled")
    case .errorHealthDataUnavailable, .errorHealthDataRestricted: return self.error("unavailable")
    default: return self.error("failed")
    }
  }

  static func sampleType(_ type: String) -> HKSampleType? {
    switch type {
    case "sleep": return HKObjectType.categoryType(forIdentifier: .sleepAnalysis)
    case "workouts": return HKObjectType.workoutType()
    default: return nil
    }
  }

  @MainActor private func historyStart(for type: HKSampleType) async throws -> Date? {
    #if compiler(>=6.4)
    if #available(iOS 27.0, *) {
      return try await store.earliestAuthorizedSampleDate(for: [type])[type]
    }
    #endif
    return nil
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    if call.method == "isAvailable" { return result(Self.available) }
    let args = call.arguments as? [String: Any]
    let method = call.method
    if let command = HealthChoiceStore.Command(rawValue: method) {
      // Local choices must also be removable after HealthKit access is lost.
      Self.choicesQueue.async {
        do {
          let root = try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
          let store = HealthChoiceStore(directory: root)
          let response: Any?
          if command.isRange {
            response = try store.readRange(command, args)
          } else {
            response = try store.perform(command, args)
          }
          DispatchQueue.main.async { result(response) }
        } catch HealthChoiceStore.Failure.invalidArguments {
          DispatchQueue.main.async { result(Self.error("invalidArguments")) }
        } catch {
          DispatchQueue.main.async { result(Self.error("failed")) }
        }
      }
      return
    }
    guard Self.available else { return result(Self.error("unavailable")) }
    guard UIApplication.shared.applicationState != .background else {
      return result(Self.error("cancelled"))
    }
    switch call.method {
    case "requestedTypes", "historyStart":
      let ticket = foreground.begin()
      Task { @MainActor in
        do {
          let response: Any?
          if method == "requestedTypes" {
            // No prompt needed can mean either granted or declined.
            var requested = [String]()
            for name in ["sleep", "workouts"] {
              guard let type = Self.sampleType(name) else { continue }
              if try await store.statusForAuthorizationRequest(toShare: [], read: [type]) == .unnecessary {
                requested.append(name)
              }
            }
            response = requested
          } else {
            guard let name = args?["type"] as? String, let type = Self.sampleType(name) else {
              return result(Self.error("invalidArguments"))
            }
            response = try await historyStart(for: type).flatMap(Self.milliseconds)
          }
          guard foreground.accepts(ticket), UIApplication.shared.applicationState != .background else {
            return result(Self.error("cancelled"))
          }
          result(response)
        } catch {
          result(Self.failure(error))
        }
      }
    case "requestAccess":
      guard let names = args?["types"] as? [String], !names.isEmpty else {
        return result(Self.error("invalidArguments"))
      }
      var types: Set<HKObjectType> = []
      for name in names {
        guard let type = Self.sampleType(name) else { return result(Self.error("invalidArguments")) }
        types.insert(type)
      }
      // Completion is not evidence that any particular read was approved.
      store.requestAuthorization(toShare: [], read: types) { completed, error in
        DispatchQueue.main.async {
          result(completed ? nil : Self.failure(error))
        }
      }
    case "readSamples":
      guard let name = args?["type"] as? String, let type = Self.sampleType(name),
            let predicate = Self.readPredicate(args) else {
        return result(Self.error("invalidArguments"))
      }
      let order = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)
      let ticket = foreground.begin()
      let query = HKSampleQuery(
        sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [order]
      ) { [weak self] _, samples, error in
        let rows = error == nil ? samples?.compactMap { Self.row($0) } : nil
        DispatchQueue.main.async {
          guard self?.foreground.accepts(ticket) == true,
                UIApplication.shared.applicationState != .background else {
            return result(Self.error("cancelled"))
          }
          guard let rows else { return result(Self.failure(error)) }
          result(rows)
        }
      }
      store.execute(query)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  static func readPredicate(_ args: [String: Any]?) -> NSPredicate? {
    guard let args, let type = args["type"] as? String else { return nil }
    if type == "sleep", args["ids"] == nil {
      // Group complete nights and naps before filtering by local wake date.
      guard args.count == 3 else { return nil }
      return predicate(args, options: [], maxHours: 76)
    }
    guard let selected = idPredicate(args["ids"]) else { return nil }
    if type == "sleep" {
      // A previously chosen session stays on its original day when travelling.
      guard args.count == 2 else { return nil }
      return selected
    }
    guard type == "workouts", args.count == 4,
          let window = predicate(args, options: [.strictStartDate]) else { return nil }
    return NSCompoundPredicate(andPredicateWithSubpredicates: [window, selected])
  }

  private static func idPredicate(_ value: Any?) -> NSPredicate? {
    guard let ids = value as? [String], !ids.isEmpty else { return nil }
    var uuids = Set<UUID>()
    for id in ids {
      guard let uuid = HealthChoiceStore.uuid(id), uuids.insert(uuid).inserted else { return nil }
    }
    return HKQuery.predicateForObjects(with: uuids)
  }

  static func predicate(_ args: [String: Any]?, options: HKQueryOptions, maxHours: Double = 26) -> NSPredicate? {
    guard let start = args?["startMs"] as? Int64, let end = args?["endMs"] as? Int64,
          start < end, Double(end) - Double(start) <= maxHours * 3_600_000 else { return nil }
    return HKQuery.predicateForSamples(
      withStart: Date(timeIntervalSince1970: Double(start) / 1000),
      end: Date(timeIntervalSince1970: Double(end) / 1000), options: options)
  }

  enum WatchScope: String, CaseIterable {
    case workouts, sleep, selectedWorkouts, selectedSleep, statsWorkouts, statsSleep
    case historySleep, historyWorkouts

    var isHistory: Bool { self == .historySleep || self == .historyWorkouts }

    private var sampleName: String {
      switch self {
      case .sleep, .selectedSleep, .statsSleep, .historySleep: return "sleep"
      case .workouts, .selectedWorkouts, .statsWorkouts, .historyWorkouts: return "workouts"
      }
    }

    // A channel for confirmed records must never fall back to reading a whole day.
    func request(_ arguments: Any?) -> (id: Int64, type: HKSampleType, predicate: NSPredicate?)? {
      guard var args = arguments as? [String: Any], let listener = args.removeValue(forKey: "id"),
            let number = listener as? NSNumber, CFGetTypeID(number) == CFNumberGetTypeID(),
            !CFNumberIsFloatType(number),
            let id = listener as? Int64, id > 0,
            let type = HealthAccess.sampleType(sampleName) else { return nil }
      let keys: Set<String>
      switch self {
      case .workouts, .sleep: keys = ["startMs", "endMs"]
      case .selectedWorkouts: keys = ["startMs", "endMs", "ids"]
      case .selectedSleep: keys = ["ids"]
      case .historySleep, .historyWorkouts:
        guard args.isEmpty else { return nil }
        return (id, type, nil)
      case .statsSleep, .statsWorkouts:
        guard args.count == 1,
              let predicate = HealthAccess.idPredicate(args["ids"]) else { return nil }
        return (id, type, predicate)
      }
      guard Set(args.keys) == keys else { return nil }
      args["type"] = sampleName
      let predicate = self == .workouts
        ? HealthAccess.predicate(args, options: [.strictStartDate])
        : HealthAccess.readPredicate(args)
      guard let predicate else { return nil }
      return (id, type, predicate)
    }
  }

  private final class ChangeHandler: NSObject, FlutterStreamHandler {
    let access: HealthAccess
    let scope: WatchScope

    init(_ access: HealthAccess, _ scope: WatchScope) {
      self.access = access
      self.scope = scope
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
      access.listen(scope, arguments, events)
      return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
      // Flutter passes nil on a hot restart, otherwise cancel only the matching subscription.
      if let arguments {
        guard let args = arguments as? [String: Any], let id = args["id"] as? Int64,
              access.watches[scope]?.id == id else { return nil }
      }
      access.stop(scope)
      return nil
    }
  }

  private func listen(_ scope: WatchScope, _ arguments: Any?, _ events: @escaping FlutterEventSink) {
    stop(scope)
    guard let (id, type, predicate) = scope.request(arguments) else {
      events(Self.error("invalidArguments"))
      return
    }
    guard Self.available, UIApplication.shared.applicationState != .background else {
      events(["id": id, "error": "unavailable"])
      return
    }
    if scope.isHistory {
      watches[scope] = (id, nil)
      Task { @MainActor in
        do {
          let first = try await historyStart(for: type)
          guard watches[scope]?.id == id, UIApplication.shared.applicationState != .background else { return }
          let allowed = first.map {
            HKQuery.predicateForSamples(withStart: $0, end: nil, options: [.strictStartDate])
          }
          execute(scope, id, type, allowed, events, paging: true)
        } catch {
          guard watches[scope]?.id == id else { return }
          stop(scope)
          events(["id": id, "error": Self.failure(error).code])
        }
      }
    } else {
      execute(scope, id, type, predicate, events)
    }
  }

  // Initial history can span years of sleep phases. Only the last, unlimited
  // query may install an update handler. Its anchor closes the handoff gap.
  private func execute(
    _ scope: WatchScope, _ id: Int64, _ type: HKSampleType, _ predicate: NSPredicate?,
    _ events: @escaping FlutterEventSink, anchor: HKQueryAnchor? = nil, paging: Bool = false
  ) {
    let pageSize = 1024
    let receive: (HKAnchoredObjectQuery, [HKSample]?, [HKDeletedObject]?, HKQueryAnchor?, Error?) -> Void = {
      [weak self] query, samples, deleted, next, error in
      let added = samples?.compactMap { Self.row($0, history: scope.isHistory) }
      let removed = deleted?.map { $0.uuid.uuidString }
      DispatchQueue.main.async {
        guard let self, self.watches[scope]?.query === query,
              UIApplication.shared.applicationState != .background else { return }
        guard error == nil, let added, let removed, let samples,
              !paging || next != nil || (samples.isEmpty && removed.isEmpty) else {
          self.stop(scope)
          events(["id": id, "error": Self.failure(error).code])
          return
        }
        events(["id": id, "added": added, "deleted": removed, "partial": paging])
        if paging {
          self.execute(scope, id, type, predicate, events, anchor: next,
                       paging: samples.count + removed.count >= pageSize)
        }
      }
    }
    let query = HKAnchoredObjectQuery(
      type: type, predicate: predicate, anchor: anchor,
      limit: paging ? pageSize : HKObjectQueryNoLimit, resultsHandler: receive)
    if !paging { query.updateHandler = receive }
    watches[scope] = (id, query)
    store.execute(query)
  }

  // A one-shot HKSampleQuery completes itself. Never deliver a result from a
  // previous foreground session, even if the app has already resumed.
  struct ForegroundReads {
    private var generation: UInt = 0
    func begin() -> UInt { generation }
    func accepts(_ ticket: UInt) -> Bool { ticket == generation }
    mutating func invalidate() { generation &+= 1 }
  }

  @objc private func leaveForeground() {
    foreground.invalidate()
    stopAll()
  }

  private func stop(_ scope: WatchScope) {
    if let query = watches.removeValue(forKey: scope)?.query { store.stop(query) }
  }

  private func stopAll() {
    for scope in WatchScope.allCases { stop(scope) }
  }

  deinit {
    stopAll()
  }

  static func milliseconds(_ date: Date) -> Int64? {
    // Nearest rounding would put a 23:59:59.9996 start outside its query day.
    Int64(exactly: (date.timeIntervalSince1970 * 1000).rounded(.down))
  }

  static func activeMilliseconds(_ seconds: TimeInterval, span: Int64) -> Int64? {
    // HKWorkout.duration already accounts for pauses. Timestamp conversion can
    // shorten the interval by at most one millisecond.
    guard span > 0, let value = Int64(exactly: (seconds * 1000).rounded()),
          value > 0, value - 1 <= span else { return nil }
    return min(value, span)
  }

  static func row(_ sample: HKSample, history: Bool = false) -> [String: Any]? {
    let source = sample.sourceRevision.source
    guard let start = milliseconds(sample.startDate), let end = milliseconds(sample.endDate),
          start >= -8_640_000_000_000_000, end <= 8_640_000_000_000_000,
          end > start else { return nil }
    var row: [String: Any] = [
      "uuid": sample.uuid.uuidString, "source": source.bundleIdentifier,
      "startMs": start, "endMs": end,
    ]
    if !history { row["sourceName"] = source.name }
    if let sleep = sample as? HKCategorySample,
       sleep.categoryType.identifier == HKCategoryTypeIdentifier.sleepAnalysis.rawValue,
       let stage = sleepStage(sleep.value, history: history) {
      row["stage"] = stage
    } else if let workout = sample as? HKWorkout {
      guard let active = activeMilliseconds(workout.duration, span: end - start) else { return nil }
      row["activeMs"] = active
      row["kind"] = workoutKind(workout.workoutActivityType)
      if !history, let distance = workout.totalDistance?.doubleValue(for: .meter()),
         distance.isFinite, distance >= 0 {
        row["distanceMeters"] = distance
      }
    } else {
      return nil
    }
    return row
  }

  static func sleepStage(_ raw: Int, history: Bool = false) -> String? {
    if raw == HKCategoryValueSleepAnalysis.inBed.rawValue { return history ? nil : "inBed" }
    if raw == HKCategoryValueSleepAnalysis.awake.rawValue { return "awake" }
    if #available(iOS 16.0, *) {
      switch HKCategoryValueSleepAnalysis(rawValue: raw) {
      case .asleepUnspecified: return "asleepUnspecified"
      case .asleepCore: return "asleepCore"
      case .asleepDeep: return "asleepDeep"
      case .asleepREM: return "asleepREM"
      default: return nil
      }
    }
    return raw == HKCategoryValueSleepAnalysis.asleep.rawValue ? "asleepUnspecified" : nil
  }

  static func workoutKind(_ type: HKWorkoutActivityType) -> String {
    switch type {
    case .walking: return "walking"
    case .running: return "running"
    case .cycling: return "cycling"
    case .swimming: return "swimming"
    case .traditionalStrengthTraining, .functionalStrengthTraining: return "strength"
    case .hiking: return "hiking"
    case .yoga: return "yoga"
    case .highIntensityIntervalTraining: return "hiit"
    case .elliptical: return "elliptical"
    case .rowing: return "rowing"
    case .pilates: return "pilates"
    default: return "other"
    }
  }
}

/// Device-only decisions, serialized on HealthAccess.choicesQueue. No samples or totals.
struct HealthChoiceStore {
  enum Failure: Error { case invalidArguments, invalidStorage }

  enum Command: String {
    case readWorkoutChoices, writeWorkoutChoices, clearWorkoutChoices
    case readSleepChoices, writeSleepChoices, clearSleepChoices
    case readWorkoutChoicesRange, readSleepChoicesRange
    case firstSleepChoicesDay, firstWorkoutChoicesDay

    var isRange: Bool {
      self == .readWorkoutChoicesRange || self == .readSleepChoicesRange
    }

    var isSleep: Bool {
      switch self {
      case .readSleepChoices, .writeSleepChoices, .clearSleepChoices, .readSleepChoicesRange,
           .firstSleepChoicesDay:
        return true
      case .readWorkoutChoices, .writeWorkoutChoices, .clearWorkoutChoices, .readWorkoutChoicesRange,
           .firstWorkoutChoicesDay:
        return false
      }
    }
  }

  let directory: URL

  static func uuid(_ value: String) -> UUID? {
    guard value.utf8.count == 36, let id = UUID(uuidString: value),
          id.uuidString.lowercased() == value.lowercased() else { return nil }
    return id
  }

  private static let dayFormatter: DateFormatter = {
    let date = DateFormatter()
    date.locale = Locale(identifier: "en_US_POSIX")
    date.timeZone = TimeZone(secondsFromGMT: 0)
    date.dateFormat = "yyyy-MM-dd"
    return date
  }()

  private static func date(_ day: String) -> Date? {
    guard day.utf8.count == 10, let parsed = dayFormatter.date(from: day),
          dayFormatter.string(from: parsed) == day else { return nil }
    return parsed
  }

  private func paths(_ command: Command, _ args: [String: Any]) throws -> (URL, URL) {
    guard let scope = args["scope"] as? String, scope.utf8.count == 64,
          scope.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) })
    else { throw Failure.invalidArguments }
    let root = directory.appendingPathComponent(
      command.isSleep ? "SleepChoices" : "WorkoutChoices", isDirectory: true)
    return (root, root.appendingPathComponent(scope, isDirectory: true))
  }

  private func read(_ file: URL, sleep: Bool) throws -> [String: String] {
    let stored = try PropertyListDecoder().decode([String: String].self, from: Data(contentsOf: file))
    guard let choices = validated(stored, sleep: sleep) else { throw Failure.invalidStorage }
    return choices
  }

  func readRange(_ command: Command, _ args: [String: Any]?) throws -> [String: [String: String]] {
    guard command.isRange, let args, args.count == 3,
          let first = args["first"] as? String, let start = Self.date(first),
          let last = args["last"] as? String, let end = Self.date(last),
          start <= end, end.timeIntervalSince(start) < 366 * 86_400
    else { throw Failure.invalidArguments }
    let (root, folder) = try paths(command, args)
    guard try exists(root, .typeDirectory), try exists(folder, .typeDirectory) else { return [:] }

    var result = [String: [String: String]]()
    // List once so a sparse year doesn't need a filesystem lookup for every missing day.
    for name in try FileManager.default.contentsOfDirectory(atPath: folder.path) {
      guard name.hasSuffix(".plist") else { continue }
      let day = String(name.dropLast(".plist".count))
      guard first <= day, day <= last, Self.date(day) != nil else { continue }
      let file = folder.appendingPathComponent(name)
      guard try exists(file, .typeRegular) else { continue }
      let accepted = try read(file, sleep: command.isSleep).filter { $0.value != "skipped" }
      if !accepted.isEmpty { result[day] = accepted }
    }
    return result
  }

  func perform(_ command: Command, _ args: [String: Any]?) throws -> [String: String]? {
    guard !command.isRange, let args else { throw Failure.invalidArguments }
    let (root, folder) = try paths(command, args)
    if command == .firstWorkoutChoicesDay || command == .firstSleepChoicesDay {
      guard args.count == 1 else { throw Failure.invalidArguments }
      guard try exists(root, .typeDirectory), try exists(folder, .typeDirectory) else { return [:] }
      // Only a lower bound for the local history reader. No HealthKit query.
      for name in try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted() {
        guard name.hasSuffix(".plist") else { continue }
        let day = String(name.dropLast(".plist".count))
        guard Self.date(day) != nil, try exists(folder.appendingPathComponent(name), .typeRegular)
        else { continue }
        return ["day": day]
      }
      return [:]
    }
    if command == .clearWorkoutChoices || command == .clearSleepChoices {
      guard args.count == 1 else { throw Failure.invalidArguments }
      if try exists(root, .typeDirectory), try exists(folder, .typeDirectory) {
        try FileManager.default.removeItem(at: folder)
      }
      return nil
    }

    guard let day = args["day"] as? String, Self.date(day) != nil
    else { throw Failure.invalidArguments }
    let file = folder.appendingPathComponent(day + ".plist")
    let present = try exists(root, .typeDirectory) && exists(folder, .typeDirectory)
      && exists(file, .typeRegular)
    if command == .readWorkoutChoices || command == .readSleepChoices {
      guard args.count == 2 else { throw Failure.invalidArguments }
      guard present else { return [:] }
      return try read(file, sleep: command.isSleep)
    }
    guard args.count == 3, let raw = args["choices"] as? [String: String],
          let choices = validated(raw, sleep: command.isSleep)
    else { throw Failure.invalidArguments }
    if choices.isEmpty {
      if present { try FileManager.default.removeItem(at: file) }
      return nil
    }
    for url in [root, folder] {
      if try !exists(url, .typeDirectory) {
        try FileManager.default.createDirectory(
          at: url, withIntermediateDirectories: false,
          attributes: [.posixPermissions: 0o700, .protectionKey: FileProtectionType.complete])
      }
      try excludeFromBackup(url)
    }
    let data = try PropertyListEncoder().encode(choices)
    // Do not replace the previous decision if applying protection fails.
    let staging = folder.appendingPathComponent(".choices.pending")
    guard unlink(staging.path) == 0 || errno == ENOENT else { throw Failure.invalidStorage }
    defer { _ = unlink(staging.path) }
    try data.write(to: staging, options: [.withoutOverwriting, .completeFileProtection])
    try excludeFromBackup(staging)
    guard rename(staging.path, file.path) == 0 else { throw Failure.invalidStorage }
    return nil
  }

  private func validated(_ choices: [String: String], sleep: Bool) -> [String: String]? {
    if sleep {
      // Exactly one canonical key for a session, independent of sample order.
      for (key, value) in choices {
        guard !key.isEmpty, value == "night" || value == "nap" || value == "skipped"
        else { return nil }
        var previous = ""
        for part in key.split(separator: ",", omittingEmptySubsequences: false) {
          let text = String(part)
          guard text > previous, Self.uuid(text)?.uuidString.lowercased() == text else { return nil }
          previous = text
        }
      }
      return choices
    }
    var normalized = [String: String]()
    for (key, value) in choices {
      guard let id = Self.uuid(key)?.uuidString.lowercased(), normalized[id] == nil,
            value == "accepted" || value == "skipped" else { return nil }
      normalized[id] = value
    }
    return normalized
  }

  private func exists(_ url: URL, _ type: FileAttributeType) throws -> Bool {
    do {
      let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
      guard attributes[.type] as? FileAttributeType == type else { throw Failure.invalidStorage }
      return true
    } catch CocoaError.fileReadNoSuchFile, CocoaError.fileNoSuchFile {
      return false
    }
  }

  private func excludeFromBackup(_ url: URL) throws {
    var destination = url
    var flags = URLResourceValues()
    flags.isExcludedFromBackup = true
    try destination.setResourceValues(flags)
  }
}
