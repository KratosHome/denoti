import Foundation
import Testing

struct DeviceUsageTests {
    typealias Report = DeviceUsage<String>
    let start = Date(timeIntervalSince1970: 1_796_083_200)

    @Test func missingOrInvalidDataIsNotZero() {
        let period = DateInterval(start: start, duration: 86_400)
        var snapshot = Report.Snapshot(period: period, updated: period.end)
        for seconds in [-1.0, .infinity, .nan, 86_401] {
            snapshot.record(period, seconds: seconds)
        }
        snapshot.record(DateInterval(start: period.end, duration: 86_400), seconds: 100)
        snapshot.record(DateInterval(start: start.addingTimeInterval(-86_400), end: start), seconds: 50)
        #expect(snapshot.seconds == nil)
        snapshot.record(period, seconds: 0)
        #expect(snapshot.seconds == 0)
    }

    @Test func handlesShortAndLongDaysAndSkipsFutureDays() {
        let first = DateInterval(start: start, duration: 23 * 3600)
        let second = DateInterval(start: first.end, duration: 25 * 3600)
        let third = DateInterval(start: second.end, duration: 24 * 3600)
        let period = DateInterval(start: start, end: third.end)
        var snapshot = Report.Snapshot(period: period, updated: second.end.addingTimeInterval(-1))
        snapshot.record(first, seconds: 7200)
        snapshot.record(first, seconds: 7200)
        snapshot.record(second, seconds: 88_200)
        snapshot.record(third, seconds: 120)
        #expect(snapshot.seconds == 95_400)
    }

    @Test func devicesStaySeparateAcrossCorrectionsAndReplays() {
        let period = DateInterval(start: start, duration: 86_400)
        var report = Report()
        var initial = Report.Snapshot(period: period, updated: start.addingTimeInterval(3600))
        initial.record(period, seconds: 900)
        for device in ["phone1", "phone2", "mac"] {
            report.update(device, snapshot: initial)
        }
        var newer = Report.Snapshot(period: period, updated: start.addingTimeInterval(7200))
        newer.record(period, seconds: 600)
        report.update("phone1", snapshot: newer)
        report.update("phone1", snapshot: newer)
        report.update("phone1", snapshot: initial)
        #expect(report.devices["phone1"]?.seconds == 600)
        #expect(report.devices["phone1"]?.updated == newer.updated)
        #expect(report.devices["phone2"]?.seconds == 900)
        #expect(report.devices["mac"]?.seconds == 900)
        report.update("mac", snapshot: Report.Snapshot(period: period, updated: period.end))
        #expect(report.devices["mac"]?.seconds == nil)
    }
}
