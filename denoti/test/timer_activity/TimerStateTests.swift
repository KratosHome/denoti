import Foundation

@main
enum TimerStateTests {
    static func main() throws {
        let labels = TimerLabels(timer: "Timer", pause: "Pause", resume: "Resume", next: "Next", expired: "Ended")
        let now = Date(timeIntervalSince1970: 120)
        let running = TimerSnapshot(
            key: "area:private:2026-12-18", startedUs: 100_000_000, elapsedUs: 15_250_000,
            endsUs: 150_000_000, nextKey: "plan:12:2026-12-18", canControl: true, labels: labels
        )
        let state = running.presentation(token: "t")
        precondition(state.displayStart == Date(timeIntervalSince1970: 84.75))
        precondition(state.accepts(.pause, token: "t", now: now))
        precondition(!state.accepts(.resume, token: "t", now: now))
        precondition(!state.accepts(.pause, token: "other", now: now))
        precondition(state.accepts(.next, token: "t", now: now))
        precondition(!state.accepts(.next, token: "t", now: now.addingTimeInterval(30)))
        let publicPayload = String(decoding: try JSONEncoder().encode(state), as: UTF8.self)
        precondition(!publicPayload.contains("private") && !publicPayload.contains("plan:"))
        let paused = TimerSnapshot(
            key: "task", startedUs: nil, elapsedUs: 1_500_000, endsUs: nil, nextKey: nil,
            canControl: true, labels: labels
        ).presentation(token: "p")
        precondition(paused.elapsed == 1.5 && paused.displayStart == nil)
        precondition(paused.accepts(.resume, token: "p", now: now))
        precondition(!paused.accepts(.next, token: "p", now: now))
        let protected = TimerSnapshot(
            key: "task", startedUs: 100_000_000, elapsedUs: 0, endsUs: nil, nextKey: nil,
            canControl: false, labels: labels
        ).presentation(token: "t")
        precondition(!protected.accepts(.pause, token: "t", now: now))
        print("PASS TimerState: privacy, elapsed time, expiry, available actions, stale tokens")
    }
}
