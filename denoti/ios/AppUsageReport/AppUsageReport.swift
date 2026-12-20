import DeviceActivity
import ExtensionKit
import FamilyControls
import ManagedSettings
import SwiftUI

@main
struct AppUsageReport: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        AppUsageScene { rows in UsageView(rows: rows) }
    }
}

private struct AppUsage: Identifiable {
    let id: ApplicationToken
    let seconds: TimeInterval
}

private struct AppUsageScene {
    let context = DeviceActivityReport.Context("denoti.app-usage")
    let content: ([AppUsage]) -> UsageView
}

extension AppUsageScene: DeviceActivityReportScene {
    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> [AppUsage] {
        var totals: [ApplicationToken: TimeInterval] = [:]
        for await device in data {
            for await segment in device.activitySegments {
                if Task.isCancelled { return [] }
                for await category in segment.categories {
                    for await activity in category.applications {
                        guard let token = activity.application.token,
                              activity.totalActivityDuration > 0 else { continue }
                        totals[token, default: 0] += activity.totalActivityDuration
                    }
                }
            }
        }
        return totals.map { AppUsage(id: $0.key, seconds: $0.value) }
            .sorted { $0.seconds > $1.seconds }
    }
}

private struct UsageView {
    let rows: [AppUsage]
    @Environment(\.dynamicTypeSize) private var typeSize
}

extension UsageView: View {
    var body: some View {
        if rows.isEmpty {
            Text("appTimeEmpty")
                .font(.headline)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            let total = rows.reduce(0) { $0 + $1.seconds }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("totalCount")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        duration(total)
                            .font(.title.bold())
                            .minimumScaleFactor(0.65)
                    }
                    .accessibilityElement(children: .combine)
                    ForEach(rows) { row in
                        VStack(alignment: .leading, spacing: 6) {
                            rowLayout {
                                Label(row.id)
                                    .labelStyle(.titleAndIcon)
                                    .font(.body.weight(.medium))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                duration(row.seconds)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .layoutPriority(1)
                            }
                            ProgressView(value: row.seconds, total: total)
                                .accessibilityHidden(true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 4)
            }
        }
    }

    private var rowLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 10))
    }

    private func duration(_ seconds: TimeInterval) -> some View {
        let duration = Duration.seconds(seconds.rounded())
        return Text(duration.formatted(.time(pattern: .hourMinuteSecond(padHourToLength: 2))))
            .monospacedDigit()
            .lineLimit(1)
            .accessibilityLabel(duration.formatted(.units(allowed: [.hours, .minutes, .seconds])))
    }
}
