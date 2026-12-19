import Foundation

enum TimerCommand: String, Codable, Sendable {
    case pause, resume, next
}

struct TimerLabels: Codable, Hashable, Sendable {
    let timer, pause, resume, next, expired: String
}

// Public presentation only. No area identifiers, plan IDs, or user-entered text.
struct TimerState: Codable, Hashable, Sendable {
    let token: String
    let startedAt: Date?
    let endsAt: Date?
    let elapsed: TimeInterval
    let hasNext: Bool
    let canControl: Bool
    let labels: TimerLabels

    var displayStart: Date? { startedAt?.addingTimeInterval(-elapsed) }

    func accepts(_ command: TimerCommand, token: String, now: Date) -> Bool {
        guard self.token == token, canControl, endsAt.map({ $0 > now }) ?? true else { return false }
        switch command {
        case .pause: return startedAt != nil
        case .resume: return startedAt == nil
        case .next: return hasNext
        }
    }
}

#if !TIMER_WIDGET
// Only the application resolves a presentation token to a specific timer.
struct TimerSnapshot: Codable, Equatable, Sendable {
    let key: String
    let startedUs: Int64?
    let elapsedUs: Int64
    let endsUs: Int64?
    let nextKey: String?
    let canControl: Bool
    let labels: TimerLabels

    func presentation(token: String) -> TimerState {
        func instant(_ value: Int64) -> Date {
            Date(timeIntervalSince1970: Double(value) / 1_000_000)
        }
        return TimerState(
            token: token, startedAt: startedUs.map(instant), endsAt: endsUs.map(instant),
            elapsed: Double(elapsedUs) / 1_000_000, hasNext: nextKey != nil,
            canControl: canControl, labels: labels
        )
    }
}
#endif
