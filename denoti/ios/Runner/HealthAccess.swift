import Flutter
import HealthKit
import UIKit

final class HealthAccess: NSObject, FlutterStreamHandler {
  private lazy var store = HKHealthStore()
  private var workoutQuery: HKAnchoredObjectQuery?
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
    let workouts = FlutterEventChannel(
      name: "app.denoti.journal/health/workouts", binaryMessenger: messenger)
    workouts.setStreamHandler(access)
    NotificationCenter.default.addObserver(
      access, selector: #selector(stopWorkouts),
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

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    if call.method == "isAvailable" { return result(Self.available) }
    let args = call.arguments as? [String: Any]
    let method = call.method
    if ["readWorkoutChoices", "writeWorkoutChoices", "clearWorkoutChoices"].contains(method) {
      // Local choices must also be removable after HealthKit access is lost.
      Self.choicesQueue.async {
        do {
          let root = try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
          let response = try WorkoutChoiceStore(directory: root).perform(method, args)
          DispatchQueue.main.async { result(response) }
        } catch WorkoutChoiceStore.Failure.invalidArguments {
          DispatchQueue.main.async { result(Self.error("invalidArguments")) }
        } catch {
          DispatchQueue.main.async { result(Self.error("failed")) }
        }
      }
      return
    }
    guard Self.available else { return result(Self.error("unavailable")) }
    switch call.method {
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
      let query = HKSampleQuery(
        sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [order]
      ) { _, samples, error in
        guard let samples, error == nil else {
          DispatchQueue.main.async { result(Self.failure(error)) }
          return
        }
        let rows = samples.compactMap(Self.row)
        DispatchQueue.main.async { result(rows) }
      }
      store.execute(query)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  static func readPredicate(_ args: [String: Any]?) -> NSPredicate? {
    guard let args, let type = args["type"] as? String else { return nil }
    if type == "sleep", args["ids"] == nil { return predicate(args, options: []) }
    guard type == "workouts", let ids = args["ids"] as? [String], !ids.isEmpty,
          let window = predicate(args, options: [.strictStartDate]) else { return nil }
    var uuids = Set<UUID>()
    for id in ids {
      guard let uuid = WorkoutChoiceStore.uuid(id) else { return nil }
      uuids.insert(uuid)
    }
    return NSCompoundPredicate(andPredicateWithSubpredicates: [
      window, HKQuery.predicateForObjects(with: uuids),
    ])
  }

  static func predicate(_ args: [String: Any]?, options: HKQueryOptions) -> NSPredicate? {
    guard let start = args?["startMs"] as? Int64, let end = args?["endMs"] as? Int64,
          start < end, Double(end) - Double(start) <= 26 * 3_600_000 else { return nil }
    return HKQuery.predicateForSamples(
      withStart: Date(timeIntervalSince1970: Double(start) / 1000),
      end: Date(timeIntervalSince1970: Double(end) / 1000), options: options)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    stopWorkouts()
    guard let args = arguments as? [String: Any], let id = args["id"] as? Int64,
          let predicate = Self.predicate(args, options: [.strictStartDate]) else {
      events(Self.error("invalidArguments"))
      return nil
    }
    guard Self.available, UIApplication.shared.applicationState != .background else {
      events(["id": id, "error": "unavailable"])
      return nil
    }
    // HealthKit owns the cursor for this date only. Reopening starts with a fresh day.
    let receive: (HKAnchoredObjectQuery, [HKSample]?, [HKDeletedObject]?, HKQueryAnchor?, Error?) -> Void = {
      [weak self] query, samples, deleted, _, error in
      DispatchQueue.main.async {
        guard let self, self.workoutQuery === query else { return }
        guard error == nil, let samples, let deleted else {
          self.stopWorkouts()
          events(["id": id, "error": Self.failure(error).code])
          return
        }
        events([
          "id": id,
          "added": samples.compactMap(Self.row),
          "deleted": deleted.map { $0.uuid.uuidString },
        ])
      }
    }
    let query = HKAnchoredObjectQuery(
      type: HKObjectType.workoutType(), predicate: predicate, anchor: nil,
      limit: HKObjectQueryNoLimit, resultsHandler: receive)
    query.updateHandler = receive
    workoutQuery = query
    store.execute(query)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    stopWorkouts()
    return nil
  }

  @objc private func stopWorkouts() {
    guard let query = workoutQuery else { return }
    workoutQuery = nil
    store.stop(query)
  }

  deinit {
    stopWorkouts()
  }

  static func row(_ sample: HKSample) -> [String: Any]? {
    let source = sample.sourceRevision.source
    let start = Int64((sample.startDate.timeIntervalSince1970 * 1000).rounded())
    let end = Int64((sample.endDate.timeIntervalSince1970 * 1000).rounded())
    guard end > start else { return nil }
    var row: [String: Any] = [
      "uuid": sample.uuid.uuidString, "source": source.bundleIdentifier,
      "sourceName": source.name, "startMs": start, "endMs": end,
    ]
    if let sleep = sample as? HKCategorySample,
       sleep.categoryType.identifier == HKCategoryTypeIdentifier.sleepAnalysis.rawValue,
       let stage = sleepStage(sleep.value) {
      row["stage"] = stage
    } else if let workout = sample as? HKWorkout {
      let duration = (workout.duration * 1000).rounded()
      guard duration.isFinite, duration > 0, duration <= Double(end - start) + 1 else { return nil }
      // Rounding the two timestamps separately can shorten their span by 1 ms.
      row["activeMs"] = min(Int64(duration), end - start)
      row["kind"] = workoutKind(workout.workoutActivityType)
      if let distance = workout.totalDistance?.doubleValue(for: .meter()),
         distance.isFinite, distance >= 0 {
        row["distanceMeters"] = distance
      }
    } else {
      return nil
    }
    return row
  }

  static func sleepStage(_ raw: Int) -> String? {
    if raw == HKCategoryValueSleepAnalysis.inBed.rawValue { return "inBed" }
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
struct WorkoutChoiceStore {
  enum Failure: Error { case invalidArguments, invalidStorage }

  let directory: URL

  static func uuid(_ value: String) -> UUID? {
    guard value.utf8.count == 36, let id = UUID(uuidString: value),
          id.uuidString.lowercased() == value.lowercased() else { return nil }
    return id
  }

  func perform(_ method: String, _ args: [String: Any]?) throws -> [String: String]? {
    guard let args, let scope = args["scope"] as? String, scope.utf8.count == 64,
          scope.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) })
    else { throw Failure.invalidArguments }
    let root = directory.appendingPathComponent("WorkoutChoices", isDirectory: true)
    let folder = root.appendingPathComponent(scope, isDirectory: true)
    if method == "clearWorkoutChoices" {
      guard args.count == 1 else { throw Failure.invalidArguments }
      if try exists(root, .typeDirectory), try exists(folder, .typeDirectory) {
        try FileManager.default.removeItem(at: folder)
      }
      return nil
    }

    guard let day = args["day"] as? String, day.utf8.count == 10 else { throw Failure.invalidArguments }
    let date = DateFormatter()
    date.locale = Locale(identifier: "en_US_POSIX")
    date.timeZone = TimeZone(secondsFromGMT: 0)
    date.dateFormat = "yyyy-MM-dd"
    guard let parsed = date.date(from: day), date.string(from: parsed) == day
    else { throw Failure.invalidArguments }
    let file = folder.appendingPathComponent(day + ".plist")
    let present = try exists(root, .typeDirectory) && exists(folder, .typeDirectory)
      && exists(file, .typeRegular)
    if method == "readWorkoutChoices", args.count == 2 {
      guard present else { return [:] }
      let stored = try PropertyListDecoder().decode([String: String].self, from: Data(contentsOf: file))
      guard let choices = validated(stored) else { throw Failure.invalidStorage }
      return choices
    }
    guard method == "writeWorkoutChoices", args.count == 3,
          let raw = args["choices"] as? [String: String], let choices = validated(raw)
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
    try data.write(to: file, options: [.atomic, .completeFileProtection])
    try excludeFromBackup(file)
    return nil
  }

  private func validated(_ choices: [String: String]) -> [String: String]? {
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
