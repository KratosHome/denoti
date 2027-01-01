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

struct HealthWatchTests {
  typealias Scope = HealthAccess.WatchScope
  private let day: [String: Any] = ["id": Int64(9), "startMs": Int64(0), "endMs": Int64(86_400_000)]

  @Test func previewsUseTheChannelTypeAndTheirOwnDateLimits() throws {
    let workout = try #require(Scope.workouts.request(day))
    #expect(workout.id == 9)
    #expect(workout.type == HKObjectType.workoutType())
    var days = day
    days["endMs"] = Int64(73 * 3_600_000)
    let sleep = try #require(Scope.sleep.request(days))
    #expect(sleep.type == HKObjectType.categoryType(forIdentifier: .sleepAnalysis))
    #expect(Scope.workouts.request(days) == nil)
    days["endMs"] = Int64(77 * 3_600_000)
    #expect(Scope.sleep.request(days) == nil)
  }

  @Test func selectedWatchesCannotWidenTheirScope() throws {
    let ids = [UUID().uuidString]
    var workouts = day
    workouts["ids"] = ids
    let sleep: [String: Any] = ["id": Int64(7), "ids": ids]
    let activity = try #require(Scope.selectedWorkouts.request(workouts))
    #expect(activity.type == HKObjectType.workoutType())
    let predicate = try #require(activity.predicate as? NSCompoundPredicate)
    #expect(predicate.compoundPredicateType == .and)
    #expect(predicate.subpredicates.count == 2)
    let night = try #require(Scope.selectedSleep.request(sleep))
    #expect(night.type == HKObjectType.categoryType(forIdentifier: .sleepAnalysis))
    #expect(Scope.selectedSleep.request(workouts) == nil)
    #expect(Scope.selectedWorkouts.request(sleep) == nil)
    #expect(Scope.selectedSleep.request(day) == nil)
    #expect(Scope.selectedWorkouts.request(day) == nil)
    #expect(Scope.sleep.request(sleep) == nil)
    #expect(Scope.workouts.request(workouts) == nil)
  }

  @Test func selectedWatchesRejectEmptyInvalidOrRepeatedIDs() {
    let id = UUID().uuidString
    for ids in [[String](), ["bad", id], [id, id.lowercased()]] {
      var workouts = day
      workouts["ids"] = ids
      #expect(Scope.selectedWorkouts.request(workouts) == nil)
      for scope in [Scope.selectedSleep, .statsSleep, .statsWorkouts] {
        #expect(scope.request(["id": Int64(1), "ids": ids]) == nil)
      }
    }
  }

  @Test func statisticsWatchOnlyExplicitIDsOfTheirOwnType() throws {
    let sample = UUID()
    let args: [String: Any] = ["id": NSNumber(value: Int32(7)), "ids": [sample.uuidString]]
    let expected = HKQuery.predicateForObjects(with: [sample]).predicateFormat
    for scope in [Scope.statsSleep, .statsWorkouts] {
      let request = try #require(scope.request(args))
      #expect(request.id == 7)
      #expect(request.type == HealthAccess.sampleType(scope == .statsSleep ? "sleep" : "workouts"))
      #expect(request.predicate?.predicateFormat == expected)
      #expect(scope.request(day) == nil)
      #expect(scope.request(["id": Int64(1)]) == nil)
      for key in ["startMs", "endMs", "source"] {
        var mixed = args
        mixed[key] = Int64(0)
        #expect(scope.request(mixed) == nil)
      }
      for invalid in [NSNumber(value: true), NSNumber(value: 1.0), NSNumber(value: -1)] {
        var badID = args
        badID["id"] = invalid
        #expect(scope.request(badID) == nil)
      }
    }
  }

  @Test func historyChannelsCannotRedirectOrExpandOtherWatches() throws {
    for scope in [Scope.historySleep, .historyWorkouts] {
      let args = ["id": NSNumber(value: 5)]
      let request = try #require(scope.request(args))
      #expect(request.type == HealthAccess.sampleType(scope == .historySleep ? "sleep" : "workouts"))
      #expect(request.predicate == nil)
      #expect(scope.request(day) == nil)
      #expect(scope.request(["id": Int64(5), "ids": [UUID().uuidString]]) == nil)
      for invalid in [NSNumber(value: true), NSNumber(value: 1.0), NSNumber(value: -1)] {
        #expect(scope.request(["id": invalid]) == nil)
      }
      for other in Scope.allCases where !other.isHistory {
        #expect(other.request(args) == nil)
      }
    }
  }

  @Test func historySkipsTimeInBedAndKeepsAwakenings() {
    let bed = HKCategoryValueSleepAnalysis.inBed.rawValue
    let awake = HKCategoryValueSleepAnalysis.awake.rawValue
    #expect(HealthAccess.sleepStage(bed, history: true) == nil)
    #expect(HealthAccess.sleepStage(awake, history: true) == "awake")
    #expect(HealthAccess.sleepStage(1, history: true) == "asleepUnspecified")
  }

  @Test func watchesRequireAListenerIDAndRejectTypeOverrides() {
    for scope in Scope.allCases {
      var args = day
      let ids = [UUID().uuidString]
      switch scope {
      case .workouts, .sleep: break
      case .selectedWorkouts: args["ids"] = ids
      case .selectedSleep, .statsSleep, .statsWorkouts: args = ["ids": ids]
      case .historySleep, .historyWorkouts: args = [:]
      }
      args.removeValue(forKey: "id")
      #expect(scope.request(args) == nil)
      args["id"] = Int64(0)
      #expect(scope.request(args) == nil)
      args["id"] = Int64(1)
      #expect(scope.request(args) != nil)
      args["type"] = "sleep"
      #expect(scope.request(args) == nil)
    }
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

  @Test func rangesIncludeOnlyConfirmedDecisionsForTheRequestedProfileAndType() throws {
    try withStore { store in
      let start = "2024-01-01", end = "2024-12-31"
      let args = ["scope": first, "first": start, "last": end]
      #expect(try store.readRange(.readSleepChoicesRange, args) == [:])
      let night = [UUID(), UUID()].map { $0.uuidString.lowercased() }.sorted().joined(separator: ",")
      let nap = UUID().uuidString.lowercased()
      let workout = UUID().uuidString
      let skipped = UUID().uuidString.lowercased()
      func write(_ command: HealthChoiceStore.Command, _ scope: String, _ date: String,
                 _ choices: [String: String]) throws {
        _ = try store.perform(command, ["scope": scope, "day": date, "choices": choices])
      }
      try write(.writeSleepChoices, first, start, [night: "night", skipped: "skipped"])
      try write(.writeSleepChoices, first, end, [nap: "nap"])
      try write(.writeSleepChoices, first, "2024-02-29", [skipped: "skipped"])
      try write(.writeSleepChoices, first, "2025-01-01", [night: "night"])
      try write(.writeSleepChoices, second, start, [nap: "nap"])
      try write(.writeWorkoutChoices, first, "2024-02-29", [workout: "accepted", skipped: "skipped"])
      try write(.writeWorkoutChoices, first, end, [skipped: "skipped"])
      #expect(try store.readRange(.readSleepChoicesRange, args) == [start: [night: "night"], end: [nap: "nap"]])
      #expect(try store.readRange(.readWorkoutChoicesRange, args) == [
        "2024-02-29": [workout.lowercased(): "accepted"],
      ])
      #expect(try store.perform(.firstSleepChoicesDay, ["scope": first]) == ["day": start])
      #expect(try store.perform(.firstWorkoutChoicesDay, ["scope": first]) == ["day": "2024-02-29"])
      #expect(try store.perform(.firstWorkoutChoicesDay, ["scope": second]) == [:])
      #expect(throws: HealthChoiceStore.Failure.self) {
        try store.perform(.firstSleepChoicesDay, args)
      }
      let single = ["scope": first, "first": start, "last": start]
      #expect(try store.readRange(.readSleepChoicesRange, single) == [start: [night: "night"]])
      #expect(try store.perform(.readSleepChoices, ["scope": first, "day": start]) == [
        night: "night", skipped: "skipped",
      ])
    }
  }

  @Test func rangesRejectInvalidScopeDatesBoundsAndExtraArguments() throws {
    try withStore { store in
      for args in [
        ["scope": "../", "first": day, "last": day],
        ["scope": first, "first": day],
        ["scope": first, "first": "2026-02-29", "last": day],
        ["scope": first, "first": day, "last": "2026-12-3"],
        ["scope": first, "first": day, "last": "2026-12-28"],
        ["scope": first, "first": "2024-01-01", "last": "2025-01-01"],
        ["scope": first, "first": day, "last": day, "day": day],
      ] {
        #expect(throws: HealthChoiceStore.Failure.self) {
          try store.readRange(.readWorkoutChoicesRange, args)
        }
      }
    }
  }

  @Test func rangesIgnoreUnrelatedFilesAndRejectInvalidDecisionsOrLinks() throws {
    try withStore { store in
      let files = FileManager.default
      let folder = store.directory.appendingPathComponent("WorkoutChoices/\(first)")
      try files.createDirectory(at: folder, withIntermediateDirectories: true)
      let args = ["scope": first, "first": "2026-12-01", "last": day]
      for name in [".choices.pending", "2026-12-10.txt", "2026-12-30.plist", "2026-12-0X.plist"] {
        try Data().write(to: folder.appendingPathComponent(name))
      }
      let file = folder.appendingPathComponent(day + ".plist")
      try PropertyListEncoder().encode([String: String]()).write(to: file)
      #expect(try store.readRange(.readWorkoutChoicesRange, args) == [:])
      try PropertyListEncoder().encode(["invalid": "skipped"]).write(to: file)
      #expect(throws: HealthChoiceStore.Failure.self) {
        try store.readRange(.readWorkoutChoicesRange, args)
      }
      try files.removeItem(at: file)
      let other = store.directory.appendingPathComponent("other.plist")
      try PropertyListEncoder().encode([UUID().uuidString: "accepted"]).write(to: other)
      try files.createSymbolicLink(at: file, withDestinationURL: other)
      #expect(throws: HealthChoiceStore.Failure.self) {
        try store.readRange(.readWorkoutChoicesRange, args)
      }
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
  @Test @MainActor func switcherPreviewRequiresExplicitPermission() {
    let delegate = SceneDelegate()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
    delegate.window = window
    let journal = UIView(frame: window.bounds)
    window.addSubview(journal)
    delegate.conceal()
    #expect(window.subviews.last is UIImageView)

    for permission: Any? in [false, nil, 1, "true"] {
      window.subviews.last?.removeFromSuperview()
      delegate.setSwitcherPreview(true)
      delegate.conceal()
      delegate.conceal()
      #expect(window.subviews.last === journal)
      delegate.setSwitcherPreview(permission)
      delegate.conceal()
      #expect(window.subviews.last is UIImageView)
    }
  }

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
