import AVFoundation
import Foundation
#if os(iOS)
import Flutter
import UIKit
#else
import Cocoa
import FlutterMacOS
#endif

private enum VoiceFailure: String, Error {
  case denied, noSpace, unavailable, interrupted, tooShort, limit, failed

  var flutter: FlutterError { FlutterError(code: rawValue, message: nil, details: nil) }

  static func from(_ error: Error?) -> Self {
    if let failure = error as? Self { return failure }
    guard let ns = error as NSError? else { return .failed }
    if (ns.domain == NSCocoaErrorDomain && ns.code == CocoaError.fileWriteOutOfSpace.rawValue)
        || (ns.domain == NSPOSIXErrorDomain && ns.code == ENOSPC)
        || (ns.domain == AVFoundationErrorDomain && ns.code == AVError.diskFull.rawValue)
        || (ns.domain == NSOSStatusErrorDomain && ns.code == -34) {
      return .noSpace
    }
    if let cause = ns.userInfo[NSUnderlyingErrorKey] as? NSError, cause !== ns {
      return from(cause)
    }
    return .failed
  }
}

// A pause finalizes a segment. Previewing closed files works even if a
// phone call has torn down the original input route.
private enum VoiceFiles {
  static let settings: [String: Any] = [
    AVFormatIDKey: kAudioFormatMPEG4AAC,
    AVSampleRateKey: 16000,
    AVNumberOfChannelsKey: 1,
    AVEncoderBitRateKey: 48000,
  ]
  static let wave: [String: Any] = [
    AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 16000,
    AVNumberOfChannelsKey: 1, AVLinearPCMBitDepthKey: 16,
    AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false,
  ]
  static let root = FileManager.default.temporaryDirectory
    .appendingPathComponent("denoti-voice", isDirectory: true)

  struct Segment {
    let url: URL
    let elapsed: TimeInterval
  }
  typealias Clip = (bytes: Data, duration: TimeInterval)

  static func duration(of url: URL) throws -> TimeInterval {
    let file = try AVAudioFile(forReading: url)
    let seconds = Double(file.length) / file.processingFormat.sampleRate
    guard seconds.isFinite, seconds > 0 else { throw VoiceFailure.tooShort }
    return seconds
  }

  static func render(_ segments: [Segment]) async throws -> Clip {
    var parts: [URL] = []
    var seconds: TimeInterval = 0
    // The last container header can still be pending after stop. Bound the
    // wait for the whole take, off the main actor, and keep originals for retry.
    var delays = [UInt64(20), 40, 80, 160, 320].makeIterator()
    for segment in segments {
      while true {
        try Task.checkCancellation()
        do {
          seconds += try duration(of: segment.url)
          parts.append(segment.url)
          break
        } catch {
          let failure = VoiceFailure.from(error)
          if failure == .noSpace { throw error }
          guard let delay = delays.next() else {
            // A tap on resume immediately followed by pause can yield no frames.
            let size = try? segment.url.resourceValues(forKeys: [.fileSizeKey]).fileSize
            if segment.elapsed <= 0.1, failure == .tooShort || size == 0 { break }
            throw error
          }
          try await Task.sleep(nanoseconds: delay * 1_000_000)
        }
      }
    }
    guard seconds >= 0.1 else { throw VoiceFailure.tooShort }
    return (try combine(parts), seconds)
  }

  private static func combine(_ parts: [URL]) throws -> Data {
    guard let first = parts.first else { throw VoiceFailure.tooShort }
    if parts.count == 1, first.pathExtension == "m4a" { return try Data(contentsOf: first) }
    let folder = first.deletingLastPathComponent()
    do {
      return try concatenate(parts, to: folder.appendingPathComponent("joined.m4a"), settings: settings)
    } catch {
      if VoiceFailure.from(error) == .noSpace || Task.isCancelled { throw error }
      // Some systems lack an AAC encoder. AVAudioPlayer can read WAV by its header.
      if parts.count == 1 { return try Data(contentsOf: first) }
      return try concatenate(parts, to: folder.appendingPathComponent("joined.wav"), settings: wave)
    }
  }

  private static func concatenate(_ parts: [URL], to url: URL, settings: [String: Any]) throws -> Data {
    defer { try? FileManager.default.removeItem(at: url) }
    try encode(parts, to: AVAudioFile(forWriting: url, settings: settings))
    return try Data(contentsOf: url)
  }

  private static func encode(_ parts: [URL], to out: AVAudioFile) throws {
    guard let buffer = AVAudioPCMBuffer(pcmFormat: out.processingFormat, frameCapacity: 8192) else {
      throw VoiceFailure.failed
    }
    for file in parts {
      let input = try AVAudioFile(forReading: file)
      if input.processingFormat != buffer.format {
        try convert(input, to: out, using: buffer)
        continue
      }
      while input.framePosition < input.length {
        try Task.checkCancellation()
        let count = min(AVAudioFramePosition(buffer.frameCapacity), input.length - input.framePosition)
        try input.read(into: buffer, frameCount: AVAudioFrameCount(count))
        if buffer.frameLength == 0 { break }
        try out.write(from: buffer)
      }
    }
  }

  // A change of input route between pauses can change the hardware format.
  private static func convert(
    _ input: AVAudioFile, to out: AVAudioFile, using buffer: AVAudioPCMBuffer
  ) throws {
    guard let converter = AVAudioConverter(from: input.processingFormat, to: buffer.format),
          let source = AVAudioPCMBuffer(pcmFormat: input.processingFormat, frameCapacity: 8192)
    else { throw VoiceFailure.failed }
    converter.downmix = true
    while true {
      try Task.checkCancellation()
      var readError: Error?
      var conversionError: NSError?
      let status = converter.convert(to: buffer, error: &conversionError) { count, state in
        let remaining = input.length - input.framePosition
        if remaining > 0 {
          do {
            let frames = min(AVAudioFramePosition(min(count, source.frameCapacity)), remaining)
            try input.read(into: source, frameCount: AVAudioFrameCount(frames))
            if source.frameLength > 0 {
              state.pointee = .haveData
              return source
            }
          } catch { readError = error }
        }
        state.pointee = .endOfStream
        return nil
      }
      if let readError { throw readError }
      if let conversionError { throw conversionError }
      guard status != .error else { throw VoiceFailure.failed }
      if buffer.frameLength > 0 { try out.write(from: buffer) }
      if status == .endOfStream { return }
      guard buffer.frameLength > 0 else { throw VoiceFailure.failed }
    }
  }
}

@MainActor
final class DenotiVoice: NSObject, AVAudioRecorderDelegate, AVAudioPlayerDelegate {
  private static let limit: TimeInterval = 600
  private var channel: FlutterMethodChannel?
  private var recorder: AVAudioRecorder?
  private var player: AVAudioPlayer?
  private var folder: URL?
  private var segments: [VoiceFiles.Segment] = []
  private var recorded: TimeInterval = 0
  private var render: Task<VoiceFiles.Clip, Error>?
  private var generation = 0
  private var sessionActive = false

  func register(_ messenger: FlutterBinaryMessenger) {
    let voice = FlutterMethodChannel(name: "app.denoti.journal/voice", binaryMessenger: messenger)
    channel = voice
    voice.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(VoiceFailure.unavailable.flutter) }
      self.handle(call, result: result)
    }
    // Only our scratch directory can contain recordings left by a crash.
    try? FileManager.default.removeItem(at: VoiceFiles.root)
    let center = NotificationCenter.default
    #if os(iOS)
    center.addObserver(self, selector: #selector(interrupt(_:)), name: UIScene.willDeactivateNotification, object: nil)
    center.addObserver(self, selector: #selector(interrupt(_:)), name: UIApplication.didEnterBackgroundNotification, object: nil)
    center.addObserver(self, selector: #selector(audioChanged(_:)), name: AVAudioSession.interruptionNotification, object: nil)
    center.addObserver(self, selector: #selector(audioChanged(_:)), name: AVAudioSession.routeChangeNotification, object: nil)
    center.addObserver(self, selector: #selector(audioChanged(_:)), name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
    #else
    center.addObserver(self, selector: #selector(interrupt(_:)), name: NSApplication.willResignActiveNotification, object: nil)
    center.addObserver(self, selector: #selector(cancel(_:)), name: NSApplication.willTerminateNotification, object: nil)
    #endif
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    do {
      switch call.method {
      case "start":
        cancel()
        let token = generation
        Task {
          do {
            let allowed = await AVCaptureDevice.requestAccess(for: .audio)
            guard token == generation else { throw VoiceFailure.interrupted }
            guard allowed else { throw VoiceFailure.denied }
            // Dismissing the system permission prompt may finish before
            // the app has regained focus. Never start recording while hidden.
            for _ in 0..<20 where !active && generation == token {
              try await Task.sleep(nanoseconds: 50_000_000)
            }
            guard token == generation, active else { throw VoiceFailure.interrupted }
            try begin()
            result(nil)
          } catch {
            if token == generation { cancel() }
            result(VoiceFailure.from(error).flutter)
          }
        }
        return
      case "status": return result(status())
      case "pause": try closeSegment()
      case "resume":
        guard folder != nil, recorder == nil, render == nil else { throw VoiceFailure.unavailable }
        stopPlayback()
        try begin()
      case "play", "finish":
        let finish = call.method == "finish"
        if finish { try closeSegment() }
        let bytes = (args?["bytes"] as? FlutterStandardTypedData)?.data
        let position = (args?["positionMs"] as? NSNumber)?.doubleValue ?? 0
        if !finish, bytes == nil, let existing = player {
          try play(existing, at: position / 1000)
          break
        }
        guard recorder == nil, render == nil else { throw VoiceFailure.unavailable }
        stopPlayback()
        if !finish, let bytes {
          try play(AVAudioPlayer(data: bytes), at: position / 1000)
          break
        }
        try process(finish: finish, position: position / 1000, result: result)
        return
      case "pausePlayback": pausePlayback()
      case "stopPlayback": stopPlayback()
      case "cancel": cancel()
      default: return result(FlutterMethodNotImplemented)
      }
      result(nil)
    } catch {
      result(VoiceFailure.from(error).flutter)
    }
  }

  private var active: Bool {
    #if os(iOS)
    return UIApplication.shared.applicationState == .active
    #else
    return NSApp.isActive
    #endif
  }

  private func activate(recording: Bool) throws {
    guard active else { throw VoiceFailure.interrupted }
    #if os(iOS)
    let session = AVAudioSession.sharedInstance()
    try session.setCategory(recording ? .record : .playback, mode: .default)
    try session.setActive(true)
    sessionActive = true
    #endif
  }

  private func deactivate() {
    #if os(iOS)
    guard sessionActive else { return }
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    sessionActive = false
    #endif
  }

  private func begin() throws {
    let remaining = Self.limit - recorded
    guard remaining > 0 else { throw VoiceFailure.limit }
    let dir = folder ?? VoiceFiles.root.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    folder = dir
    do {
      try activate(recording: true)
      for (ext, settings) in [("m4a", VoiceFiles.settings), ("wav", VoiceFiles.wave)] {
        let url = dir.appendingPathComponent(UUID().uuidString + "." + ext)
        do {
          let input = try AVAudioRecorder(url: url, settings: settings)
          input.delegate = self
          input.isMeteringEnabled = true
          if input.prepareToRecord(), input.record(forDuration: remaining) {
            recorder = input
            return
          }
        } catch {
          if VoiceFailure.from(error) == .noSpace {
            try? FileManager.default.removeItem(at: url)
            throw VoiceFailure.noSpace
          }
        }
        try? FileManager.default.removeItem(at: url)
      }
      throw VoiceFailure.unavailable
    } catch {
      deactivate()
      throw error
    }
  }

  private func closeSegment() throws {
    guard let input = recorder else { return }
    recorder = nil
    input.delegate = nil
    let elapsed = max(0, input.currentTime)
    input.stop()
    deactivate()
    segments.append(.init(url: input.url, elapsed: elapsed))
    do {
      let duration = try VoiceFiles.duration(of: input.url)
      recorded = min(Self.limit, recorded + duration)
    } catch {
      recorded = min(Self.limit, recorded + elapsed)
      if VoiceFailure.from(error) == .noSpace { throw error }
    }
  }

  private func process(finish: Bool, position: Double, result: @escaping FlutterResult) throws {
    guard !segments.isEmpty else { throw VoiceFailure.tooShort }
    let token = generation
    let parts = segments
    let work = Task.detached(priority: .userInitiated) { try await VoiceFiles.render(parts) }
    render = work
    Task {
      do {
        let (data, seconds) = try await work.value
        guard token == generation else { throw VoiceFailure.interrupted }
        render = nil
        recorded = min(Self.limit, seconds)
        if finish {
          guard !data.isEmpty else { throw VoiceFailure.failed }
          let duration = Int((recorded * 1000).rounded())
          // Flutter releases the take with cancel after accepting the result.
          // If delivery fails, finish can be retried with the same segments.
          result(["bytes": FlutterStandardTypedData(bytes: data), "durationMs": duration])
        } else {
          try play(AVAudioPlayer(data: data), at: position)
          result(nil)
        }
      } catch {
        if token == generation { render = nil }
        result(VoiceFailure.from(error).flutter)
      }
    }
  }

  private func play(_ output: AVAudioPlayer, at position: Double) throws {
    try activate(recording: false)
    output.currentTime = max(0, min(position, output.duration))
    output.isMeteringEnabled = true
    output.delegate = self
    guard output.play() else {
      deactivate()
      throw VoiceFailure.unavailable
    }
    player = output
  }

  private func pausePlayback() {
    player?.pause()
    if recorder == nil { deactivate() }
  }

  private func stopPlayback() {
    player?.delegate = nil
    player?.stop()
    player = nil
    if recorder == nil { deactivate() }
  }

  @objc private func cancel(_ notification: Notification? = nil) {
    generation += 1
    render?.cancel()
    render = nil
    stopPlayback()
    recorder?.delegate = nil
    recorder?.stop()
    recorder = nil
    deactivate()
    segments.removeAll()
    recorded = 0
    if let folder { try? FileManager.default.removeItem(at: folder) }
    folder = nil
  }

  private func status() -> [String: Any] {
    var state = folder == nil ? "idle" : "paused"
    var position = recorded
    var duration = recorded
    var level: Float = -160
    if let player {
      state = player.isPlaying ? "playing" : "playbackPaused"
      position = player.currentTime
      duration = player.duration
      player.updateMeters()
      level = player.averagePower(forChannel: 0)
    } else if let recorder {
      state = "recording"
      position = min(Self.limit, position + recorder.currentTime)
      duration = position
      recorder.updateMeters()
      level = recorder.averagePower(forChannel: 0)
    }
    return [
      "state": state, "positionMs": Int((position * 1000).rounded()),
      "durationMs": Int((duration * 1000).rounded()),
      "level": Double(min(1, max(0, (level + 60) / 60))),
    ]
  }

  #if os(iOS)
  @objc private nonisolated func audioChanged(_ note: Notification) {
    let info = note.userInfo
    let began = info?[AVAudioSessionInterruptionTypeKey] as? UInt
    let route = info?[AVAudioSessionRouteChangeReasonKey] as? UInt
    if note.name == AVAudioSession.mediaServicesWereResetNotification ||
       began == AVAudioSession.InterruptionType.began.rawValue ||
       route == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue {
      Task { @MainActor in self.interrupt() }
    }
  }
  #endif

  @objc private func interrupt(_ notification: Notification? = nil) {
    guard recorder != nil || player?.isPlaying == true || sessionActive else { return }
    pausePlayback()
    do {
      try closeSegment()
      channel?.invokeMethod("interrupted", arguments: nil)
    } catch {
      send(VoiceFailure.from(error))
    }
  }

  private func send(_ failure: VoiceFailure) {
    channel?.invokeMethod("error", arguments: ["code": failure.rawValue])
  }

  nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
    Task { @MainActor in
      guard self.recorder === recorder else { return }
      do {
        try closeSegment()
        if !flag { send(.failed) }
        else if recorded >= Self.limit - 0.1 { send(.limit) }
        else { channel?.invokeMethod("interrupted", arguments: nil) }
      } catch { send(VoiceFailure.from(error)) }
    }
  }

  nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
    Task { @MainActor in
      guard self.recorder === recorder else { return }
      try? closeSegment()
      send(VoiceFailure.from(error))
    }
  }

  func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
    guard self.player === player else { return }
    stopPlayback()
    if flag { channel?.invokeMethod("playbackEnded", arguments: nil) }
    else { send(.failed) }
  }

  func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
    guard self.player === player else { return }
    stopPlayback()
    send(VoiceFailure.from(error))
  }
}
