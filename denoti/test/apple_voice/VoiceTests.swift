import AVFoundation
import FlutterMacOS
import Foundation

// Shadow capture, playback and authorization. The real AVAudioFile and
// AVAudioConverter process synthetic samples inside a unique scratch folder.
enum NSApp { static let isActive = true }
enum AVCaptureDevice {
  static func requestAccess(for media: AVMediaType) async -> Bool { true }
}
protocol AVAudioPlayerDelegate: AnyObject {}
protocol AVAudioRecorderDelegate: AnyObject {}

final class AVAudioPlayer {
  init(data: Data) throws { fatalError("Playback is disabled") }
  var currentTime = 0.0, duration = 0.0
  var isMeteringEnabled = false, isPlaying = false
  weak var delegate: AVAudioPlayerDelegate?
  func play() -> Bool { false }
  func stop() {}
  func pause() {}
  func updateMeters() {}
  func averagePower(forChannel channel: Int) -> Float { -160 }
}

@MainActor final class AVAudioRecorder {
  static var rate = 16_000
  static var delay = 0
  static var lastURL: URL!
  let url: URL
  let currentTime = 0.5
  var isMeteringEnabled = false
  weak var delegate: AVAudioRecorderDelegate?
  init(url: URL, settings: [String: Any]) throws { self.url = url }
  func prepareToRecord() -> Bool { url.pathExtension == "wav" }
  func record(forDuration duration: TimeInterval) -> Bool {
    Self.lastURL = url
    return FileManager.default.createFile(atPath: url.path, contents: nil)
  }
  func updateMeters() {}
  func averagePower(forChannel channel: Int) -> Float { -24 }
  func stop() {
    let delay = Self.delay, rate = Self.rate, target = url
    if delay == 0 { return Self.write(target, rate) }
    if delay < 0 { return }
    Task {
      try? await Task.sleep(nanoseconds: UInt64(delay) * 1_000_000)
      if FileManager.default.fileExists(atPath: target.path) { Self.write(target, rate) }
    }
  }
  static func write(_ url: URL, _ rate: Int) {
    let format = AVAudioFormat(standardFormatWithSampleRate: Double(rate), channels: 1)!
    let output = try! AVAudioFile(forWriting: url, settings: format.settings)
    let count = AVAudioFrameCount(rate / 2)
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count)!
    buffer.frameLength = count
    for i in 0..<Int(count) {
      buffer.floatChannelData![0][i] = Float(0.25 * sin(880 * .pi * Double(i) / Double(rate)))
    }
    try! output.write(from: buffer)
  }
}

@main @MainActor struct VoiceTests {
  static let voice = DenotiVoice()
  static func call(_ method: String) async -> Any? {
    await withCheckedContinuation { reply in
      FlutterMethodChannel.handler!(FlutterMethodCall(method: method, arguments: nil)) {
        reply.resume(returning: $0)
      }
    }
  }
  static func command(_ method: String) async {
    let result = await call(method)
    precondition(result == nil, "\(method) failed")
  }
  static func expectClip(ms: Int) async throws {
    guard let clip = await call("finish") as? [String: Any],
          let bytes = (clip["bytes"] as? FlutterStandardTypedData)?.data,
          clip["durationMs"] as? Int == ms else { fatalError("Missing voice clip") }
    let scratch = FileManager.default.temporaryDirectory
    let path = scratch.appendingPathComponent(bytes.starts(with: "RIFF".utf8) ? "out.wav" : "out.m4a")
    try bytes.write(to: path)
    let file = try AVAudioFile(forReading: path)
    let duration = Double(file.length) / file.processingFormat.sampleRate
    precondition(abs(duration * 1000 - Double(ms)) < 100)
  }
  static func main() async throws {
    let fm = FileManager.default
    let temp = fm.temporaryDirectory.resolvingSymlinksInPath()
    precondition(temp.deletingLastPathComponent().lastPathComponent.hasPrefix("denoti-voice-check."))
    voice.register(0)
    AVAudioRecorder.delay = 70
    await command("start")
    try await expectClip(ms: 500)
    let first = AVAudioRecorder.lastURL!
    precondition(fm.fileExists(atPath: first.path))
    try await expectClip(ms: 500)
    await command("cancel")
    precondition(!fm.fileExists(atPath: first.path))
    print("PASS delayed finalization, repeat finish, cleanup on acknowledgement")

    AVAudioRecorder.delay = 0
    await command("start")
    await command("pause")
    AVAudioRecorder.rate = 48_000
    AVAudioRecorder.delay = 70
    await command("resume")
    try await expectClip(ms: 1000)
    await command("cancel")
    print("PASS paused and resumed recording with a different sample rate")

    AVAudioRecorder.delay = -1
    await command("start")
    let last = AVAudioRecorder.lastURL!
    let failed = await call("finish")
    precondition(failed is FlutterError && fm.fileExists(atPath: last.path))
    let status = await call("status") as! [String: Any]
    precondition(status["state"] as? String == "paused")
    AVAudioRecorder.write(last, 16_000)
    try await expectClip(ms: 500)
    await command("cancel")
    print("PASS unavailable file preserves take for retry")

    await command("start")
    let cancelled = AVAudioRecorder.lastURL!
    let pending = Task { await call("finish") }
    try await Task.sleep(nanoseconds: 30_000_000)
    await command("cancel")
    let reply = await pending.value
    precondition(reply is FlutterError && !fm.fileExists(atPath: cancelled.path))
    print("PASS cancellation during finalization does not deliver stale data")
  }
}
