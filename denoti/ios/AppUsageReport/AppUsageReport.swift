import Combine
import DeviceActivity
import ExtensionKit
import FamilyControls
import ManagedSettings
import SwiftUI

@main
struct AppUsageReport: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        AppUsageScene { report in UsageView(report: report) }
        DeviceUsageScene { report in DeviceUsageView(report: report) }
        LimitScene { seconds in
            duration(seconds).font(.headline).minimumScaleFactor(0.6)
        }
    }
}

private typealias AppleDeviceUsage = DeviceUsage<DeviceActivityData.Device>

private struct DeviceUsageScene: DeviceActivityReportScene {
    let context = DeviceActivityReport.Context("denoti.devices")
    let content: (AppleDeviceUsage) -> DeviceUsageView

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> AppleDeviceUsage {
        var report = AppleDeviceUsage()
        for await result in data {
            guard case .daily(let period) = result.segmentInterval else { continue }
            var snapshot = AppleDeviceUsage.Snapshot(period: period, updated: result.lastUpdatedDate)
            for await segment in result.activitySegments {
                if Task.isCancelled { return AppleDeviceUsage() }
                // Screen Time already accounts for apps and websites in the segment total.
                snapshot.record(segment.dateInterval, seconds: segment.totalActivityDuration)
            }
            report.update(result.device, snapshot: snapshot)
        }
        return report
    }
}

private struct DeviceUsageView: View {
    let report: AppleDeviceUsage

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                section(.iPhone, title: "iPhone", icon: "iphone")
                Divider()
                section(.mac, title: "Mac", icon: "desktopcomputer")
                if report.devices.keys.contains(where: { $0.model == .iPad }) {
                    Divider()
                    section(.iPad, title: "iPad", icon: "ipad")
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
        }
    }

    @ViewBuilder
    private func section(_ model: DeviceActivityData.Device.Model, title: String, icon: String) -> some View {
        let rows = report.devices.filter { $0.key.model == model }.sorted {
            ($0.key.name ?? "").localizedStandardCompare($1.key.name ?? "") == .orderedAscending
        }
        VStack(alignment: .leading, spacing: 12) {
            Label { Text(verbatim: title) } icon: { Image(systemName: icon) }
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            if rows.isEmpty {
                Text("deviceReportMissing")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(Array(rows.enumerated()), id: \.element.key) { index, row in
                let name = row.key.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                VStack(alignment: .leading, spacing: 4) {
                    if rows.count > 1 || (!name.isEmpty && name != title) {
                        Text(verbatim: name.isEmpty ? "\(title) \(index + 1)" : name)
                            .font(.body.weight(.medium))
                    }
                    if let seconds = row.value.seconds {
                        duration(seconds).font(.title2.bold()).minimumScaleFactor(0.65)
                    } else {
                        Text("appTimeEmpty").font(.subheadline)
                    }
                    Text("deviceUpdated \(row.value.updated, format: .dateTime.year().month().day().hour().minute())")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct LimitScene<Content: View>: DeviceActivityReportScene {
    let context = DeviceActivityReport.Context("denoti.app-limit")
    let content: (TimeInterval) -> Content

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> TimeInterval {
        var total: TimeInterval = 0
        for await device in data {
            for await segment in device.activitySegments {
                if Task.isCancelled { return 0 }
                for await category in segment.categories {
                    for await activity in category.applications {
                        let seconds = activity.totalActivityDuration
                        if activity.application.token != nil, seconds > 0, seconds.isFinite {
                            total += seconds
                        }
                    }
                }
            }
        }
        return total
    }
}

private struct UsageReport {
    var days: [Date] = []
    var totals: [ApplicationToken: TimeInterval] = [:]
    var byDay: [Date: [ApplicationToken: TimeInterval]] = [:]
    var dailyTotals: [Date: TimeInterval] = [:]

    mutating func record(_ token: ApplicationToken, seconds: TimeInterval, day: Date) {
        guard seconds > 0, seconds.isFinite else { return }
        totals[token, default: 0] += seconds
        byDay[day, default: [:]][token, default: 0] += seconds
        dailyTotals[day, default: 0] += seconds
    }
}

private struct AppUsageScene {
    let context = DeviceActivityReport.Context("denoti.app-usage")
    let content: (UsageReport) -> UsageView
}

extension AppUsageScene: DeviceActivityReportScene {
    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> UsageReport {
        let calendar = Calendar(identifier: .gregorian)
        var report = UsageReport()
        for await device in data {
            guard case .daily(let interval) = device.segmentInterval else { continue }
            // Keep gaps and local calendar boundaries even across daylight saving changes.
            if report.days.isEmpty {
                var day = calendar.startOfDay(for: interval.start)
                while day < interval.end {
                    report.days.append(day)
                    guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
                    day = calendar.startOfDay(for: next)
                }
            }
            for await segment in device.activitySegments {
                if Task.isCancelled { return UsageReport() }
                let day = calendar.startOfDay(for: segment.dateInterval.start)
                guard day >= interval.start, day < interval.end else { continue }
                for await category in segment.categories {
                    for await activity in category.applications {
                        if let token = activity.application.token {
                            report.record(token, seconds: activity.totalActivityDuration, day: day)
                        }
                    }
                }
            }
        }
        return report
    }
}

private func duration(_ seconds: TimeInterval) -> some View {
    let duration = Duration.seconds(seconds.rounded())
    return Text(duration.formatted(.time(pattern: .hourMinuteSecond(padHourToLength: 2))))
        .monospacedDigit()
        .lineLimit(1)
        .accessibilityLabel(duration.formatted(.units(allowed: [.hours, .minutes, .seconds])))
}

private final class ReportSelection: ObservableObject {
    @Published var day: Date? {
        didSet { expanded = nil }
    }
    @Published var expanded: ApplicationToken?
    @Published var detailDay: Date?

    func toggle(_ app: ApplicationToken) {
        expanded = expanded == app ? nil : app
        detailDay = nil
    }
}

private struct UsageView {
    let report: UsageReport
}

extension UsageView: View {
    var body: some View {
        if report.totals.isEmpty {
            Text("appTimeEmpty")
                .font(.headline)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            InteractiveReport(report: report).id(report.days)
        }
    }
}

private struct InteractiveReport: View {
    let report: UsageReport
    @Environment(\.dynamicTypeSize) private var typeSize
    @StateObject private var selection = ReportSelection()
    private let colors: [Color] = [.purple, .mint, .orange, .blue, .pink]

    var body: some View {
        let amounts = selection.day.map { report.byDay[$0, default: [:]] } ?? report.totals
        let rows = amounts.sorted { $0.value > $1.value }
        let total = amounts.values.reduce(0, +)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                rowLayout {
                    if report.days.count == 1 {
                        ring(shares: rows.map { $0.value / total })
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        if let day = selection.day {
                            Button { selection.day = nil } label: {
                                Label {
                                    Text(day, format: .dateTime.weekday().day().month())
                                } icon: {
                                    Image(systemName: "xmark.circle.fill")
                                }
                            }
                            .font(.subheadline)
                            .buttonStyle(.bordered)
                            .accessibilityHint(Text("totalCount"))
                        } else {
                            Text("totalCount")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        duration(total)
                            .font(.title.bold())
                            .minimumScaleFactor(0.65)
                    }
                }
                if report.days.count > 1 {
                    DayChart(days: report.days, values: report.dailyTotals,
                             color: .purple, selection: $selection.day)
                }
                ForEach(Array(rows.enumerated()), id: \.element.key) { index, row in
                    let color = colors[index % colors.count]
                    let share = row.value / total
                    let canExpand = report.days.count > 1 && selection.day == nil
                    let open = canExpand && selection.expanded == row.key
                    let content = VStack(alignment: .leading, spacing: 6) {
                        rowLayout {
                            Label(row.key)
                                .labelStyle(.titleAndIcon)
                                .font(.body.weight(.medium))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            HStack(spacing: 8) {
                                let percent = max(share, 0.001).formatted(.percent.precision(.fractionLength(0...1)))
                                Text(verbatim: share < 0.001 ? "<" + percent : percent)
                                duration(row.value).fontWeight(.semibold)
                                if canExpand {
                                    Image(systemName: open ? "chevron.up" : "chevron.down")
                                }
                            }
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .layoutPriority(1)
                        }
                        ProgressView(value: share)
                            .tint(color)
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .combine)
                    if canExpand {
                        Button { selection.toggle(row.key) } label: { content }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(open ? .isSelected : [])
                    } else {
                        content
                    }
                    if open {
                        DayChart(days: report.days, values: report.byDay.compactMapValues { $0[row.key] },
                                 color: color, selection: $selection.detailDay, detail: true)
                    }
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
        }
    }

    private var rowLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 10))
    }

    private func ring(shares: [Double]) -> some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            var start = -90.0
            for (index, share) in shares.enumerated() {
                let end = start + share * 360
                let gap = shares.count == 1 ? 0 : min(0.8, (end - start) * 0.06)
                var arc = Path()
                if shares.count == 1 {
                    arc.addEllipse(in: CGRect(origin: .zero, size: size).insetBy(dx: 6, dy: 6))
                } else {
                    arc.addArc(center: center, radius: center.x - 6, startAngle: .degrees(start + gap),
                               endAngle: .degrees(end - gap), clockwise: false)
                }
                context.stroke(arc, with: .color(colors[index % colors.count]), lineWidth: 11)
                start = end
            }
        }
        .frame(width: 74, height: 74)
        .accessibilityHidden(true)
    }
}

private struct DayChart: View {
    let days: [Date]
    let values: [Date: TimeInterval]
    let color: Color
    @Binding var selection: Date?
    var detail = false

    var body: some View {
        let peak = values.values.max() ?? 1
        let height: CGFloat = detail ? 64 : 88
        let week = days.count == 7
        VStack(spacing: 5) {
            HStack {
                if detail, let selection, let seconds = values[selection] {
                    Text(selection, format: .dateTime.weekday().day().month())
                    Spacer()
                    duration(seconds)
                } else {
                    duration(peak)
                    Rectangle().frame(height: 1).opacity(0.25)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(days, id: \.self) { day in
                    let seconds = values[day, default: 0]
                    let active = selection == day
                    Button {
                        selection = active ? nil : day
                    } label: {
                        VStack(spacing: 5) {
                            RoundedRectangle(cornerRadius: week ? 5 : 3)
                                .fill(seconds > 0 ? color : Color.secondary.opacity(0.3))
                                .opacity(active || selection == nil ? 1 : 0.35)
                                .frame(maxWidth: 26)
                                .frame(height: seconds == 0 ? 2 : max(3, height * seconds / peak))
                                .frame(maxWidth: .infinity, minHeight: height, alignment: .bottom)
                                .padding(.horizontal, 1)
                            if week {
                                Text(day, format: .dateTime.weekday(.abbreviated))
                                    .font(.caption)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(seconds == 0)
                    .accessibilityHidden(seconds == 0)
                    .accessibilityLabel(Text(day, format: .dateTime.weekday().day().month()))
                    .accessibilityValue(Duration.seconds(seconds.rounded()).formatted(.units()))
                    .accessibilityAddTraits(active ? .isSelected : [])
                }
            }
            if !week {
                HStack(spacing: 0) {
                    ForEach(0..<5) { tick in
                        if tick > 0 { Spacer() }
                        let index = Int((Double(days.count - 1) * Double(tick) / 4).rounded())
                        Text(days[index], format: .dateTime.day())
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            }
        }
    }
}
