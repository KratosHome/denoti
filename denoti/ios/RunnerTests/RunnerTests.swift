import HealthKit
import Testing
import UIKit
@testable import Runner

struct HealthAccessTests {
  @Test func onlySleepAndWorkoutsAreRecognized() {
    #expect(HealthAccess.sampleType("sleep") == HKObjectType.categoryType(forIdentifier: .sleepAnalysis))
    #expect(HealthAccess.sampleType("workouts") == HKObjectType.workoutType())
    #expect(HealthAccess.sampleType("heartRate") == nil)
    #expect(HealthAccess.sampleType("workoutRoute") == nil)
  }

  @Test func sleepStagesIncludeLegacySleepAndExcludeUnknownValues() {
    #expect(HealthAccess.sleepStage(1) == "asleepUnspecified")
    #expect(HealthAccess.sleepStage(HKCategoryValueSleepAnalysis.awake.rawValue) == "awake")
    #expect(HealthAccess.sleepStage(HKCategoryValueSleepAnalysis.inBed.rawValue) == "inBed")
    #expect(HealthAccess.sleepStage(999) == nil)
    if #available(iOS 16.0, *) {
      #expect(HealthAccess.sleepStage(HKCategoryValueSleepAnalysis.asleepCore.rawValue) == "asleepCore")
      #expect(HealthAccess.sleepStage(HKCategoryValueSleepAnalysis.asleepDeep.rawValue) == "asleepDeep")
      #expect(HealthAccess.sleepStage(HKCategoryValueSleepAnalysis.asleepREM.rawValue) == "asleepREM")
    }
  }

  @Test func walkingIsDistinctFromOtherWorkouts() {
    #expect(HealthAccess.workoutKind(.walking) == "walking")
    #expect(HealthAccess.workoutKind(.running) == "running")
    #expect(HealthAccess.workoutKind(.cycling) == "cycling")
    #expect(HealthAccess.workoutKind(.swimming) == "swimming")
    #expect(HealthAccess.workoutKind(.hiking) == "hiking")
    #expect(HealthAccess.workoutKind(.traditionalStrengthTraining) == "strength")
    #expect(HealthAccess.workoutKind(.functionalStrengthTraining) == "strength")
    #expect(HealthAccess.workoutKind(.highIntensityIntervalTraining) == "hiit")
    #expect(HealthAccess.workoutKind(.elliptical) == "elliptical")
    #expect(HealthAccess.workoutKind(.rowing) == "rowing")
    #expect(HealthAccess.workoutKind(.pilates) == "pilates")
    #expect(HealthAccess.workoutKind(.yoga) == "yoga")
    #expect(HealthAccess.workoutKind(.other) == "other")
  }

  @Test func workoutWindowAllowsClockChangesAndRejectsInvalidBounds() {
    func predicate(_ hours: Int64) -> NSPredicate? {
      HealthAccess.predicate(
        ["startMs": Int64(0), "endMs": hours * 3_600_000], options: [.strictStartDate])
    }
    #expect(predicate(23) != nil)
    #expect(predicate(25) != nil)
    #expect(predicate(0) == nil)
    #expect(predicate(-1) == nil)
    #expect(predicate(48) == nil)
  }

  @Test func midnightAndTheFinalFractionOfThePreviousDayStayDistinct() {
    let midnight = Date(timeIntervalSince1970: 1_800_057_600)
    #expect(HealthAccess.milliseconds(midnight) == 1_800_057_600_000)
    #expect(HealthAccess.milliseconds(midnight.addingTimeInterval(-0.0004)) == 1_800_057_599_999)
    #expect(HealthAccess.milliseconds(midnight.addingTimeInterval(0.0004)) == 1_800_057_600_000)
  }

  @Test func activeDurationIsNeitherReplacedWithElapsedTimeNorReducedTwice() {
    #expect(HealthAccess.activeMilliseconds(2400, span: 2_700_000) == 2_400_000)
    #expect(HealthAccess.activeMilliseconds(2400, span: 2_399_999) == 2_399_999)
    #expect(HealthAccess.activeMilliseconds(2400, span: 2_399_998) == nil)
    #expect(HealthAccess.activeMilliseconds(.infinity, span: 2_700_000) == nil)
    #expect(HealthAccess.activeMilliseconds(0, span: 2_700_000) == nil)
  }

  @Test func backgroundInvalidatesAllPendingReadsEvenAfterReturning() {
    var reads = HealthAccess.ForegroundReads()
    let sleep = reads.begin(), workout = reads.begin()
    #expect(reads.accepts(sleep))
    reads.invalidate()
    let resumed = reads.begin()
    #expect(!reads.accepts(sleep))
    #expect(!reads.accepts(workout))
    #expect(reads.accepts(resumed))
  }

  @Test func savedWorkoutsRequireBothIDsAndABoundedWindow() {
    var args: [String: Any] = ["type": "workouts", "startMs": Int64(0), "endMs": Int64(86_400_000)]
    #expect(HealthAccess.readPredicate(args) == nil)
    args["ids"] = [String]()
    #expect(HealthAccess.readPredicate(args) == nil)
    args["ids"] = [UUID().uuidString, "invalid"]
    #expect(HealthAccess.readPredicate(args) == nil)
    args["ids"] = [UUID().uuidString]
    let query = HealthAccess.readPredicate(args) as? NSCompoundPredicate
    #expect(query?.compoundPredicateType == .and)
    #expect(query?.subpredicates.count == 2)
    args["endMs"] = Int64(48 * 3_600_000)
    #expect(HealthAccess.readPredicate(args) == nil)
    args["endMs"] = Int64(86_400_000)
    args["type"] = "sleep"
    #expect(HealthAccess.readPredicate(args) == nil)
    args.removeValue(forKey: "ids")
    #expect(HealthAccess.readPredicate(args) != nil)
  }

  @Test func sleepPreviewAllowsAdjacentDaysAndDaylightSavingOnlyForSleep() {
    func window(_ hours: Int64) -> NSPredicate? {
      HealthAccess.readPredicate(["type": "sleep", "startMs": Int64(0), "endMs": hours * 3_600_000])
    }
    #expect(window(71) != nil)
    #expect(window(73) != nil)
    #expect(window(76) != nil)
    #expect(window(77) == nil)
    #expect(window(0) == nil)
    #expect(window(-1) == nil)
    #expect(HealthAccess.readPredicate(["type": "sleep", "startMs": Int64(0)]) == nil)
  }

  @Test func selectedSleepAllowsOnlyAnExplicitSetOfSampleIDs() {
    let id = UUID().uuidString
    let args: [String: Any] = ["type": "sleep", "ids": [id, UUID().uuidString]]
    #expect(HealthAccess.readPredicate(args) != nil)
    for key in ["startMs", "endMs", "source"] {
      var mixed = args
      mixed[key] = Int64(0)
      #expect(HealthAccess.readPredicate(mixed) == nil)
    }
    for ids in [[String](), [id, "bad"], [id, id.lowercased()]] {
      #expect(HealthAccess.readPredicate(["type": "sleep", "ids": ids]) == nil)
    }
    #expect(HealthAccess.readPredicate(["type": "workouts", "ids": [id]]) == nil)
  }
}

struct HealthChoiceTests {
  private let first = String(repeating: "a", count: 64)
  private let second = String(repeating: "b", count: 64)
  private let day = "2026-12-29"

  private func withStore(_ body: (HealthChoiceStore) throws -> Void) throws {
    let files = FileManager.default
    let directory = files.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try files.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? files.removeItem(at: directory) }
    try body(HealthChoiceStore(directory: directory))
  }

  @Test func choicesAreReplacedPerDayAndClearedPerScope() throws {
    try withStore { store in
      let id = UUID().uuidString
      let next = "2026-12-30"
      func read(_ scope: String, _ date: String) throws -> [String: String]? {
        try store.perform(.readWorkoutChoices, ["scope": scope, "day": date])
      }
      func write(_ scope: String, _ date: String, _ choices: [String: String]) throws {
        _ = try store.perform(.writeWorkoutChoices, ["scope": scope, "day": date, "choices": choices])
      }
      #expect(try read(first, day) == [:])
      try write(first, day, [id: "skipped"])
      try write(first, day, [id: "accepted"])
      try write(first, next, [id: "skipped"])
      try write(second, day, [id: "skipped"])
      #expect(try read(first, day) == [id.lowercased(): "accepted"])
      let file = store.directory.appendingPathComponent("WorkoutChoices/\(first)/\(day).plist")
      let flags = try file.resourceValues(forKeys: [.isExcludedFromBackupKey])
      #expect(flags.isExcludedFromBackup == true)
      #expect(!FileManager.default.fileExists(
        atPath: file.deletingLastPathComponent().appendingPathComponent(".choices.pending").path))
      #if !targetEnvironment(simulator)
      let attributes = try FileManager.default.attributesOfItem(atPath: file.path)
      #expect(attributes[.protectionKey] as? FileProtectionType == .complete)
      #endif
      try write(first, day, [:])
      #expect(try read(first, day) == [:])
      #expect(try read(first, next) == [id.lowercased(): "skipped"])
      _ = try store.perform(.clearWorkoutChoices, ["scope": first])
      #expect(try read(first, next) == [:])
      #expect(try read(second, day) == [id.lowercased(): "skipped"])
    }
  }

  @Test func sleepChoicesAreProtectedAndIndependentOfWorkoutsAndOtherDays() throws {
    try withStore { store in
      let firstID = UUID().uuidString.lowercased()
      let ids = [firstID, UUID().uuidString.lowercased()].sorted().joined(separator: ",")
      let choices = [ids: "night", UUID().uuidString.lowercased(): "nap",
                     UUID().uuidString.lowercased(): "skipped"]
      let next = "2026-12-30"
      func read(_ scope: String, _ date: String) throws -> [String: String]? {
        try store.perform(.readSleepChoices, ["scope": scope, "day": date])
      }
      func write(_ scope: String, _ date: String, _ values: [String: String]) throws {
        _ = try store.perform(.writeSleepChoices, ["scope": scope, "day": date, "choices": values])
      }
      let workouts = [firstID: "accepted"]
      _ = try store.perform(.writeWorkoutChoices, ["scope": first, "day": day, "choices": workouts])
      #expect(try read(first, day) == [:])
      try write(first, day, choices)
      try write(first, next, choices)
      try write(second, day, choices)
      #expect(try read(first, day) == choices)
      let file = store.directory.appendingPathComponent("SleepChoices/\(first)/\(day).plist")
      let flags = try file.resourceValues(forKeys: [.isExcludedFromBackupKey])
      #expect(flags.isExcludedFromBackup == true)
      #if !targetEnvironment(simulator)
      let attributes = try FileManager.default.attributesOfItem(atPath: file.path)
      #expect(attributes[.protectionKey] as? FileProtectionType == .complete)
      #endif
      try write(first, day, [:])
      #expect(try read(first, day) == [:])
      #expect(try read(first, next) == choices)
      _ = try store.perform(.clearSleepChoices, ["scope": first])
      #expect(try read(first, next) == [:])
      #expect(try read(second, day) == choices)
      #expect(try store.perform(.readWorkoutChoices, ["scope": first, "day": day]) == workouts)
    }
  }

  @Test func sleepSessionKeysRejectInvalidComponentsAndNoncanonicalOrder() throws {
    try withStore { store in
      let a = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa"
      let b = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb"
      func write(_ key: String, _ value: String) throws {
        _ = try store.perform(.writeSleepChoices, ["scope": first, "day": day, "choices": [key: value]])
      }
      try write(a, "night")
      for key in ["", "invalid", a.uppercased(), a + ",", "," + a, a + ",," + b, a + "," + a, b + "," + a] {
        #expect(throws: HealthChoiceStore.Failure.self) { try write(key, "night") }
      }
      #expect(throws: HealthChoiceStore.Failure.self) { try write(a, "accepted") }
      #expect(try store.perform(.readSleepChoices, ["scope": first, "day": day]) == [a: "night"])
    }
  }

  @Test func rejectsPathsUnknownChoicesAndLinkedDirectories() throws {
    try withStore { store in
      let id = UUID().uuidString
      for scope in ["../", first.uppercased(), String(first.dropLast())] {
        #expect(throws: HealthChoiceStore.Failure.self) {
          try store.perform(.clearWorkoutChoices, ["scope": scope])
        }
      }
      for invalidDay in ["2026-02-29", "../outside", "2026-12-1"] {
        #expect(throws: HealthChoiceStore.Failure.self) {
          try store.perform(.readWorkoutChoices, ["scope": first, "day": invalidDay])
        }
      }
      for choices in [["not-an-id": "accepted"], [id: "unknown"]] {
        #expect(throws: HealthChoiceStore.Failure.self) {
          try store.perform(.writeWorkoutChoices, ["scope": first, "day": day, "choices": choices])
        }
      }
      let link = store.directory.appendingPathComponent("WorkoutChoices")
      try FileManager.default.createSymbolicLink(at: link, withDestinationURL: store.directory)
      #expect(throws: HealthChoiceStore.Failure.self) {
        try store.perform(.writeWorkoutChoices, ["scope": first, "day": day, "choices": [id: "accepted"]])
      }
    }
  }
}

struct JournalCoverTests {
  @Test @MainActor func privacyCoverUsesTheOpaqueLaunchBackgroundAndBook() throws {
    let cover = SceneDelegate.makePrivacyCover()
    let image = try #require(cover.image)
    #expect(image.size == CGSize(width: 256, height: 224))
    #expect(cover.contentMode == .center)
    #expect(cover.backgroundColor?.cgColor.alpha == 1)
    #expect(cover.isUserInteractionEnabled)
    #expect(cover.accessibilityViewIsModal)
    #expect(cover.accessibilityLabel == "Denoti")
  }
}

struct TabIconTests {
  @Test(arguments: ["SolarDay", "SolarPlans", "SolarNotes", "SolarStats", "SolarApps", "SolarSettings"])
  func tabIconsHaveMatchingTemplateSizes(_ name: String) throws {
    for asset in [name, name + "Selected"] {
      let icon = try #require(UIImage(named: asset))
      #expect(icon.size == CGSize(width: 22, height: 22))
      #expect(icon.renderingMode == .alwaysTemplate)
    }
  }
}

#if os(iOS) && canImport(AlarmKit) && !targetEnvironment(macCatalyst)
import AVFoundation

struct AlarmActionTests {
  @Test func revokedAccessRequiresConfirmedAlarmRemoval() {
    guard #available(iOS 26.0, *) else { return }
    let kept = UUID(), stale = UUID(), orphan = UUID()
    var live: Set<UUID> = [kept, stale, orphan]
    func remove(_ cancel: (UUID) throws -> Void) -> Bool {
      DenotiSystemAlarms.cancelWhileRevoked(
        known: [kept, stale], keeping: [kept],
        current: { live }, cancel: cancel
      )
    }
    let failed = remove { _ in throw CocoaError(.fileReadNoPermission) }
    #expect(!failed)
    let cleared = remove { live.remove($0) }
    #expect(cleared)
    #expect(live == [kept])
    let alreadyGone = remove { _ in Issue.record("Nothing left to cancel") }
    #expect(alreadyGone)
    var attempted = Set<UUID>()
    let unreadable = DenotiSystemAlarms.cancelWhileRevoked(
      known: [kept, stale], keeping: [kept],
      current: { throw CocoaError(.fileReadNoPermission) },
      cancel: { attempted.insert($0) }
    )
    #expect(!unreadable)
    #expect(attempted == [stale])
  }

  @Test(arguments: ["dew", "orbit", "chime", "tide"])
  func alarmUsesItsBundledMelody(_ id: String) throws {
    let file = try #require(SoundFiles.alarmURL(id))
    #expect(file.deletingLastPathComponent().standardizedFileURL == Bundle.main.resourceURL?.standardizedFileURL)
    let audio = try AVAudioFile(forReading: file)
    let duration = Double(audio.length) / audio.fileFormat.sampleRate
    #expect((20..<30).contains(duration))
    guard #available(iOS 26.0, *) else { return }
    let signal = try DenotiAlarmSignal([
      "id": 1, "body": "Alarm", "date": [2026, 12, 18, 7, 0], "sound": id,
    ], stop: "Stop", snooze: "Snooze")
    #expect(signal.soundFile == file.lastPathComponent)
    #expect(signal.delayed(at: Date()).soundFile == signal.soundFile)
  }

  @Test func recoveredMelodyReplacesLegacySchedule() throws {
    guard #available(iOS 26.0, *) else { return }
    let row: [String: Any] = [
      "id": 1, "body": "Alarm", "date": [2026, 12, 18, 7, 0],
      "sound": "dew", "weekdays": [1, 3, 5],
    ]
    let original = try DenotiAlarmSignal(row, stop: "Stop", snooze: "Snooze", resolveSound: { _ in nil })
    // A missing optional key matches the registry written before build 22.
    let data = try PropertyListEncoder().encode(original)
    let restored = try PropertyListDecoder().decode(DenotiAlarmSignal.self, from: data)
    let corrected = try DenotiAlarmSignal(row, stop: "Stop", snooze: "Snooze")
    #expect(restored.sound == corrected.sound)
    #expect(restored.soundFile == nil)
    #expect(restored.scheduleKey != corrected.scheduleKey)
  }

  @available(iOS 26.0, *)
  private func signal(_ weekdays: [Int] = []) throws -> DenotiAlarmSignal {
    try DenotiAlarmSignal([
      "id": 1, "body": "Morning", "date": [2026, 12, 18, 7, 0],
      "snooze": true, "weekdays": weekdays,
    ], stop: "Stop", snooze: "Snooze")
  }

  @Test func fixedActionCannotBeReplayedAfterCancellingSnooze() throws {
    guard #available(iOS 26.0, *) else { return }
    var alarm = try signal()
    let fire = try #require(alarm.fireDate)
    #expect(!alarm.acceptsSnooze(at: fire.addingTimeInterval(-60), alerting: false))
    #expect(alarm.acceptsSnooze(at: fire, alerting: false))
    #expect(!alarm.acceptsSnooze(at: fire.addingTimeInterval(3601), alerting: false))
    let deferred = alarm.delayed(at: fire)
    let second = try #require(deferred.fireDate)
    #expect(second.timeIntervalSince(fire) == 600)
    #expect(!deferred.acceptsSnooze(at: second, alerting: true))
    alarm.handledAt = fire
    let data = try PropertyListEncoder().encode(alarm)
    let restored = try PropertyListDecoder().decode(DenotiAlarmSignal.self, from: data)
    #expect(!restored.acceptsSnooze(at: second, alerting: false))
  }

  @Test func weeklyAlarmFollowsLocalTimeAndAllowsNextDay() throws {
    guard #available(iOS 26.0, *) else { return }
    let schedule = try signal([5, 6])
    var alarm = schedule
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try #require(TimeZone(identifier: "Europe/Kyiv"))
    let friday = try #require(calendar.date(from: DateComponents(
      year: 2026, month: 12, day: 18, hour: 7
    )))
    let saturday = try #require(calendar.date(byAdding: .day, value: 1, to: friday))
    let sunday = try #require(calendar.date(byAdding: .day, value: 2, to: friday))
    #expect(alarm.acceptsSnooze(at: friday, alerting: false, calendar: calendar))
    alarm.handledAt = friday
    #expect(alarm.scheduleKey == schedule)
    #expect(!alarm.acceptsSnooze(at: friday.addingTimeInterval(601), alerting: false, calendar: calendar))
    #expect(alarm.acceptsSnooze(at: saturday, alerting: false, calendar: calendar))
    #expect(!alarm.acceptsSnooze(at: sunday, alerting: false, calendar: calendar))
    calendar.timeZone = try #require(TimeZone(identifier: "Europe/London"))
    #expect(!alarm.acceptsSnooze(at: saturday, alerting: false, calendar: calendar))
    #expect(alarm.acceptsSnooze(at: saturday.addingTimeInterval(7200), alerting: false, calendar: calendar))
  }
}
#endif
