import ActivityKit
import SwiftUI
import WidgetKit

private let lavender = Color(red: 0.77, green: 0.70, blue: 1)
private let mint = Color(red: 0.46, green: 0.87, blue: 0.76)
private let navy = Color(red: 0.07, green: 0.08, blue: 0.16)

@main
struct TimerWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerAttributes.self) { context in
            let timer = TimerPresentation(context)
            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    timer.icon
                        .font(.headline)
                        .frame(width: 36, height: 36)
                        .background(timer.tint.opacity(0.14), in: Circle())
                    Text("Denoti · \(timer.state.labels.timer)")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    timer.readout
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .frame(maxWidth: 116, alignment: .trailing)
                }
                timer.controls
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .activityBackgroundTint(navy)
            .activitySystemActionForegroundColor(lavender)
        } dynamicIsland: { context in
            let timer = TimerPresentation(context)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        timer.icon
                        Text("Denoti").font(.headline)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    timer.readout
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .frame(maxWidth: 105, alignment: .trailing)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    timer.controls
                }
            } compactLeading: {
                timer.icon
            } compactTrailing: {
                timer.readout.frame(width: 60, alignment: .trailing)
            } minimal: {
                timer.icon
            }
            .keylineTint(timer.tint)
        }
    }
}

private struct TimerPresentation {
    let state: TimerState
    let expired: Bool

    init(_ context: ActivityViewContext<TimerAttributes>) {
        state = context.state
        expired = context.isStale || (state.endsAt.map { $0 <= Date.now } ?? false)
    }

    private var paused: Bool { state.startedAt == nil }
    var tint: Color { expired ? .orange : (paused ? lavender : mint) }

    var icon: some View {
        Image(systemName: expired ? "clock.badge.checkmark" : (paused ? "pause.fill" : "timer"))
            .foregroundStyle(tint)
            .accessibilityLabel(expired ? state.labels.expired : state.labels.timer)
    }

    var readout: some View {
        Group {
            if expired {
                Text(state.labels.expired)
            } else if let start = state.displayStart {
                if let end = state.endsAt {
                    Text(timerInterval: start...max(start, end), countsDown: false)
                } else {
                    Text(start, style: .timer)
                }
            } else {
                Text(Duration.seconds(state.elapsed).formatted(
                    .time(pattern: state.elapsed >= 3600 ? .hourMinuteSecond : .minuteSecond)
                ))
            }
        }
        .monospacedDigit()
        .multilineTextAlignment(.trailing)
        .minimumScaleFactor(0.65)
        .lineLimit(1)
        .foregroundStyle(tint)
    }

    @ViewBuilder var controls: some View {
        if state.canControl && !expired {
            HStack(spacing: 8) {
                control(paused ? .resume : .pause, title: paused ? state.labels.resume : state.labels.pause,
                        icon: paused ? "play.fill" : "pause.fill", primary: true)
                if state.hasNext {
                    control(.next, title: state.labels.next, icon: "forward.end.fill", primary: false)
                }
            }
        }
    }

    private func control(_ command: TimerCommand, title: String, icon: String, primary: Bool) -> some View {
        Button(intent: TimerCommandIntent(command, state: state)) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(primary ? navy : lavender)
                .background(primary ? lavender : lavender.opacity(0.16), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
