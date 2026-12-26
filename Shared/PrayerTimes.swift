import Foundation

/// The five daily prayers and sunrise, in the order of the day.
public enum Prayer: Int, CaseIterable, Identifiable, Sendable {
    case imsak, gunes, ogle, ikindi, aksam, yatsi

    public var id: Int { rawValue }

    /// Turkish name, such as "Öğle".
    public var name: String {
        ["İmsak", "Güneş", "Öğle", "İkindi", "Akşam", "Yatsı"][rawValue]
    }

    /// Name with the Turkish dative suffix, as in "Öğle'ye kalan".
    public var dative: String {
        ["İmsak'a", "Güneş'e", "Öğle'ye", "İkindi'ye", "Akşam'a", "Yatsı'ya"][rawValue]
    }

    /// Name of an SF Symbol.
    public var symbol: String {
        ["sunrise", "sun.horizon.fill", "sun.max.fill", "sun.min.fill", "sunset.fill", "moon.stars.fill"][rawValue]
    }
}

/// Offline prayer times: 18°/17° twilight angles plus the precaution
/// offsets (temkin) used by Türkiye's Diyanet.
public struct PrayerDay: Sendable {
    /// Start of the day.
    public let date: Date
    public let times: [Prayer: Date]

    public func time(_ prayer: Prayer) -> Date { times[prayer]! }

    /// Times when prayer is discouraged:
    /// 45 min after sunrise, just before noon, and 45 min before sunset.
    public var kerahat: [Range<Date>] {
        func range(_ p: Prayer, _ from: Double, _ to: Double) -> Range<Date> {
            time(p).addingTimeInterval(from * 60)..<time(p).addingTimeInterval(to * 60)
        }
        return [range(.gunes, 0, 45), range(.ogle, -6, 0), range(.aksam, -45, 0)]
    }

    public init(date: Date, latitude: Double, longitude: Double, timeZone: TimeZone = .current) {
        self.init(date: date, latitude: latitude, longitude: longitude, calendar: .gregorian(in: timeZone))
    }

    init(date: Date, latitude: Double, longitude: Double, calendar: Calendar) {
        self.date = calendar.startOfDay(for: date)
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0)!
        let midnight = utc.date(from: DateComponents(year: c.year, month: c.month, day: c.day))!
        let sun = Sun(midnightUTC: midnight, latitude: latitude, longitude: longitude)

        let noon = sun.noon()
        // Above the Arctic Circle the sun may not rise or set; fall back to 6h each side.
        let sunrise = sun.hour(altitude: -0.833, afterNoon: false) ?? noon - 6
        let sunset = sun.hour(altitude: -0.833, afterNoon: true) ?? noon + 6
        let night = 24 - (sunset - sunrise)
        let fajr = sun.hour(altitude: -18, afterNoon: false) ?? sunrise - night / 7
        let isha = sun.hour(altitude: -17, afterNoon: true) ?? sunset + night / 7
        let asr = sun.asr() ?? (noon + sunset) / 2

        func at(_ hours: Double, _ temkin: Double) -> Date {
            let minutes = (hours * 60 + temkin).rounded()
            return midnight.addingTimeInterval(minutes * 60)
        }
        times = [
            .imsak: at(fajr, 0), .gunes: at(sunrise, -7), .ogle: at(noon, 5),
            .ikindi: at(asr, 4), .aksam: at(sunset, 7), .yatsi: at(isha, 0),
        ]
    }
}

private struct Sun {
    let midnightUTC: Date
    let latitude: Double
    let longitude: Double

    private func rad(_ d: Double) -> Double { d * .pi / 180 }
    private func deg(_ r: Double) -> Double { r * 180 / .pi }

    /// Declination in degrees and equation of time in hours, at a UTC hour of the day.
    private func position(_ hour: Double) -> (declination: Double, equation: Double) {
        let d = (midnightUTC.timeIntervalSince1970 / 86400 + 2440587.5 + hour / 24) - 2451545.0
        let g = rad((357.529 + 0.98560028 * d).truncatingRemainder(dividingBy: 360))
        let q = (280.459 + 0.98564736 * d).truncatingRemainder(dividingBy: 360)
        let l = rad(q + 1.915 * sin(g) + 0.020 * sin(2 * g))
        let e = rad(23.439 - 0.00000036 * d)
        let ra = deg(atan2(cos(e) * sin(l), cos(l))) / 15
        var eq = (q / 15 - ra).truncatingRemainder(dividingBy: 24)
        if eq > 12 { eq -= 24 }
        if eq < -12 { eq += 24 }
        return (deg(asin(sin(e) * sin(l))), eq)
    }

    func noon() -> Double {
        var t = 12 - longitude / 15
        for _ in 0..<3 { t = 12 - longitude / 15 - position(t).equation }
        return t
    }

    func hour(altitude: Double, afterNoon: Bool) -> Double? {
        solve(afterNoon: afterNoon) { _ in altitude }
    }

    func asr() -> Double? {
        solve(afterNoon: true) { declination in
            deg(atan(1 / (1 + tan(rad(abs(latitude - declination))))))
        }
    }

    private func solve(afterNoon: Bool, altitude: (Double) -> Double) -> Double? {
        var t = noon()
        for _ in 0..<5 {
            let p = position(t)
            let x = (sin(rad(altitude(p.declination))) - sin(rad(latitude)) * sin(rad(p.declination)))
                / (cos(rad(latitude)) * cos(rad(p.declination)))
            guard abs(x) <= 1 else { return nil }
            let h = deg(acos(x)) / 15
            t = 12 - longitude / 15 - p.equation + (afterNoon ? h : -h)
        }
        return t
    }
}

/// The current and the next prayer at one moment.
public struct PrayerMoment: Sendable {
    public let now: Date
    public let current: Prayer
    public let currentStart: Date
    public let next: Prayer
    public let nextDate: Date
    /// The day the next prayer belongs to. After Yatsı this is already tomorrow.
    public let day: PrayerDay
    public let isKerahat: Bool

    public init(now: Date = Date(), latitude: Double, longitude: Double, timeZone: TimeZone = .current) {
        self.init(now: now, place: Place(name: "", latitude: latitude, longitude: longitude),
                  calendar: .gregorian(in: timeZone))
    }

    init(now: Date, place: Place, calendar: Calendar = .prayer) {
        func day(_ offset: Int) -> PrayerDay {
            PrayerDay(date: calendar.date(byAdding: .day, value: offset, to: now)!,
                      latitude: place.latitude, longitude: place.longitude, calendar: calendar)
        }
        let days = [day(-1), day(0), day(1)]
        let all = days.flatMap { d in Prayer.allCases.map { (prayer: $0, date: d.time($0), day: d) } }
            .sorted { $0.date < $1.date }
        let i = all.firstIndex { $0.date > now } ?? all.count - 1
        self.now = now
        next = all[i].prayer
        nextDate = all[i].date
        self.day = all[i].day
        isKerahat = days[1].kerahat.contains { $0.contains(now) }
        current = all[max(i - 1, 0)].prayer
        currentStart = all[max(i - 1, 0)].date
    }

    public enum State: Sendable { case past, active, next, upcoming }

    public func state(_ prayer: Prayer) -> State {
        if prayer == next { return .next }
        if prayer == current { return .active }
        // During Yatsı the list already looks ahead, so nothing in it has passed.
        return current != .yatsi && prayer.rawValue < current.rawValue ? .past : .upcoming
    }

    /// State of one exact prayer time, on any day.
    public func state(at date: Date) -> State {
        if date == nextDate { return .next }
        if date == currentStart { return .active }
        return date < currentStart ? .past : .upcoming
    }

    /// The active period shows when it began, everything else its time on `day`.
    public func time(_ prayer: Prayer) -> Date {
        prayer == current ? currentStart : day.time(prayer)
    }

    public var remaining: TimeInterval { nextDate.timeIntervalSince(now) }
    /// Half an hour or less is left.
    public var isUrgent: Bool { remaining <= 30 * 60 }
}

/// The moments at which the widget has to look different. The countdown ticks by
/// itself, so this stays short: every extra moment slows down each refresh.
enum WidgetTimeline {
    static func dates(from now: Date, place: Place, calendar: Calendar = .prayer) -> [Date] {
        var dates: Set<Date> = [now]
        // Two days ahead, so the widget stays right even if macOS delays a refresh.
        for offset in 0..<2 {
            let date = calendar.date(byAdding: .day, value: offset, to: now)!
            let day = PrayerDay(date: date, latitude: place.latitude,
                                longitude: place.longitude, calendar: calendar)
            dates.insert(day.date)
            for range in day.kerahat { dates.formUnion([range.lowerBound, range.upperBound]) }
            for time in day.times.values {
                dates.formUnion([time, time.addingTimeInterval(-30 * 60)])
            }
        }
        // Hourly steps for a day move the sun or moon across the sky.
        for hour in 1...24 { dates.insert(now.addingTimeInterval(Double(hour) * 3600)) }
        return dates.filter { $0 >= now }.sorted()
    }
}

extension Calendar {
    static func gregorian(in timeZone: TimeZone) -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = timeZone
        return c
    }

    /// Gregorian, in the Mac's current time zone, whatever the system calendar is.
    static var prayer: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .autoupdatingCurrent
        c.locale = Locale(identifier: "tr_TR")
        return c
    }
}
