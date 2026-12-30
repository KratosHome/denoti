import Foundation

/// A report refresh replaces each device's snapshot. Devices can be active simultaneously.
struct DeviceUsage<Device: Hashable> {
    struct Snapshot {
        let period: DateInterval
        let updated: Date
        private var daily: [Date: TimeInterval] = [:]

        init(period: DateInterval, updated: Date) {
            self.period = period
            self.updated = updated
        }

        var seconds: TimeInterval? {
            daily.isEmpty ? nil : daily.values.reduce(0, +)
        }

        mutating func record(_ day: DateInterval, seconds: TimeInterval) {
            guard day.start >= period.start, day.end <= period.end, day.start <= updated,
                  day.duration > 0, seconds.isFinite, seconds >= 0, seconds <= day.duration else { return }
            daily[day.start] = max(daily[day.start, default: 0], seconds)
        }
    }

    private(set) var devices: [Device: Snapshot] = [:]

    mutating func update(_ device: Device, snapshot: Snapshot) {
        if let previous = devices[device], previous.updated > snapshot.updated { return }
        devices[device] = snapshot
    }
}
