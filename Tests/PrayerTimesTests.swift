import XCTest
@testable import PrayerTimes

final class PrayerTimesTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        return c
    }()
    private let istanbul = Place(name: "İstanbul", latitude: 41.0082, longitude: 28.9784)

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ min: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    private func moment(_ date: Date) -> PrayerMoment {
        PrayerMoment(now: date, place: istanbul, calendar: calendar)
    }

    func testTimesAreInOrderAllYearAcrossTurkiye() {
        for (latitude, longitude) in [(41.68, 26.56), (36.20, 36.16), (39.93, 32.86), (37.57, 43.74), (42.02, 35.15)] {
            for offset in 0..<365 {
                let day = PrayerDay(date: calendar.date(byAdding: .day, value: offset, to: date(2027, 1, 1))!,
                                    latitude: latitude, longitude: longitude, calendar: calendar)
                let times = Prayer.allCases.map(day.time)
                XCTAssertEqual(times, times.sorted(), "Out of order on \(day.date) at \(latitude)")
                XCTAssertTrue(times.allSatisfy { calendar.isDate($0, inSameDayAs: day.date) })
            }
        }
    }

    func testDaylightIsLongerInSummer() {
        func daylight(_ d: Date) -> TimeInterval {
            let day = PrayerDay(date: d, latitude: 41, longitude: 29, calendar: calendar)
            return day.time(.aksam).timeIntervalSince(day.time(.gunes))
        }
        XCTAssertGreaterThan(daylight(date(2027, 6, 21)), 15 * 3600)
        XCTAssertLessThan(daylight(date(2027, 12, 21)), 10 * 3600)
    }

    func testAfterYatsiTheNextPrayerIsTomorrowsImsak() {
        let m = moment(date(2026, 12, 24, 22))
        XCTAssertEqual(m.current, .yatsi)
        XCTAssertEqual(m.next, .imsak)
        XCTAssertEqual(calendar.component(.day, from: m.nextDate), 25)
        XCTAssertEqual(m.state(.yatsi), .active)
        XCTAssertEqual(m.state(.ogle), .upcoming)
    }

    func testBeforeImsakYatsiOfYesterdayIsStillActive() {
        let m = moment(date(2026, 12, 25, 1))
        XCTAssertEqual(m.current, .yatsi)
        XCTAssertEqual(calendar.component(.day, from: m.currentStart), 24)
        XCTAssertEqual(calendar.component(.day, from: m.nextDate), 25)
    }

    func testStatesInTheAfternoon() {
        let m = moment(date(2026, 12, 24, 14))
        XCTAssertEqual(m.state(.imsak), .past)
        XCTAssertEqual(m.state(.gunes), .past)
        XCTAssertEqual(m.state(.ogle), .active)
        XCTAssertEqual(m.state(.ikindi), .next)
        XCTAssertEqual(m.state(.yatsi), .upcoming)
    }

    func testKerahatBeforeSunsetAndNotInTheAfternoon() {
        let sunset = PrayerDay(date: date(2026, 12, 24), latitude: istanbul.latitude,
                               longitude: istanbul.longitude, calendar: calendar).time(.aksam)
        XCTAssertTrue(moment(sunset.addingTimeInterval(-10 * 60)).isKerahat)
        XCTAssertFalse(moment(date(2026, 12, 24, 14)).isKerahat)
        XCTAssertFalse(moment(sunset).isKerahat)
    }

    func testTimelineIsShortSortedAndStartsNow() {
        let now = date(2026, 12, 24, 9, 17)
        let dates = WidgetTimeline.dates(from: now, place: istanbul, calendar: calendar)
        XCTAssertEqual(dates.first, now)
        XCTAssertEqual(dates, dates.sorted())
        XCTAssertLessThan(dates.count, 60)
        XCTAssertGreaterThan(dates.last!.timeIntervalSince(now), 24 * 3600)
    }

    func testPlacesWithoutSunriseStillGetTimes() {
        let day = PrayerDay(date: date(2027, 6, 21), latitude: 69.65, longitude: 18.96, calendar: calendar)
        XCTAssertEqual(day.times.count, 6)
        XCTAssertGreaterThan(day.time(.aksam), day.time(.gunes))
    }
}
