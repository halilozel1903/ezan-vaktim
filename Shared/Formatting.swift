import SwiftUI

enum Format {
    // Creating a DateFormatter is slow and the week table formats dozens of times,
    // so each pattern gets one shared formatter.
    private static let clockFormat = make("HH:mm")
    private static let dayFormat = make("d MMMM EEEE")
    private static let shortDayFormat = make("d EEE")
    private static let monthFormat = make("LLLL")
    private static let shortMonthFormat = make("LLL")
    private static let hijriFormat = make("d MMMM y", calendar: Calendar(identifier: .islamicUmmAlQura))

    static func clock(_ date: Date) -> String { clockFormat.string(from: date) }
    static func day(_ date: Date) -> String { dayFormat.string(from: date) }
    static func shortDay(_ date: Date) -> String { shortDayFormat.string(from: date) }
    static func hijri(_ date: Date) -> String { hijriFormat.string(from: date) }

    /// "Aralık", or "Ara–Oca" when the range spans two months.
    static func months(from first: Date, to last: Date) -> String {
        let (a, b) = (monthFormat.string(from: first), monthFormat.string(from: last))
        return a == b ? a : "\(shortMonthFormat.string(from: first))–\(shortMonthFormat.string(from: last))"
    }

    /// "2 sa 14 dk", rounded up so it never reads zero before the call to prayer.
    static func remaining(_ interval: TimeInterval) -> String {
        let minutes = max(0, Int((interval / 60).rounded(.up)))
        return minutes >= 60 ? "\(minutes / 60) sa \(minutes % 60) dk" : "\(minutes) dk"
    }

    /// "2:14:00", the way the system timer writes it.
    static func countdown(_ interval: TimeInterval) -> String {
        let s = max(0, Int(interval))
        let (h, m) = (s / 3600, s / 60 % 60)
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s % 60) : String(format: "%d:%02d", m, s % 60)
    }

    private static func make(_ pattern: String, calendar: Calendar = .prayer) -> DateFormatter {
        let f = DateFormatter()
        f.calendar = calendar
        f.timeZone = .autoupdatingCurrent
        f.locale = Locale(identifier: "tr_TR")
        f.dateFormat = pattern
        return f
    }
}

extension Color {
    static let gold = Color(red: 1.0, green: 0.80, blue: 0.42)
    static let activeGreen = Color(red: 0.42, green: 0.94, blue: 0.70)
}

extension PrayerMoment.State {
    /// Active is green, next is gold, past is dimmed, the rest is white.
    var color: Color {
        switch self {
        case .past: .white.opacity(0.42)
        case .active: .activeGreen
        case .next: .gold
        case .upcoming: .white.opacity(0.92)
        }
    }

    var fill: Color {
        switch self {
        case .active: .activeGreen.opacity(0.20)
        case .next: .gold.opacity(0.18)
        case .past: .white.opacity(0.03)
        case .upcoming: .white.opacity(0.07)
        }
    }

    var tag: String? {
        switch self {
        case .active: "Şu an"
        case .next: "Sırada"
        default: nil
        }
    }
}

extension Prayer {
    /// Sky colors while this period is running.
    var sky: LinearGradient {
        let c: [Color] = switch self {
        case .imsak: [Color(red: 0.13, green: 0.13, blue: 0.34), Color(red: 0.62, green: 0.35, blue: 0.45)]
        case .gunes: [Color(red: 0.16, green: 0.38, blue: 0.62), Color(red: 0.80, green: 0.58, blue: 0.44)]
        case .ogle: [Color(red: 0.09, green: 0.34, blue: 0.62), Color(red: 0.30, green: 0.58, blue: 0.74)]
        case .ikindi: [Color(red: 0.17, green: 0.32, blue: 0.54), Color(red: 0.82, green: 0.52, blue: 0.32)]
        case .aksam: [Color(red: 0.17, green: 0.13, blue: 0.38), Color(red: 0.80, green: 0.36, blue: 0.32)]
        case .yatsi: [Color(red: 0.07, green: 0.09, blue: 0.25), Color(red: 0.29, green: 0.25, blue: 0.49)]
        }
        return LinearGradient(colors: c, startPoint: .top, endPoint: .bottom)
    }
}
