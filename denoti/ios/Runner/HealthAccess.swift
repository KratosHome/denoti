import Flutter
import HealthKit
import UIKit

final class HealthAccess: NSObject, FlutterStreamHandler {
  private lazy var store = HKHealthStore()
  private var workoutQuery: HKAnchoredObjectQuery?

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
    guard Self.available else { return result(Self.error("unavailable")) }
    let args = call.arguments as? [String: Any]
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
      guard args?["type"] as? String == "sleep", let type = Self.sampleType("sleep"),
            let predicate = Self.predicate(args, options: []) else {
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
