import SwiftUI

/// Seven days of prayer times, one row per day, starting today.
struct WeekTable: View {
    let moment: PrayerMoment
    private let days: [PrayerDay]

    init(moment: PrayerMoment, place: Place) {
        self.moment = moment
        let calendar = Calendar.prayer
        days = (0..<7).map { offset in
            PrayerDay(date: calendar.date(byAdding: .day, value: offset, to: moment.now)!,
                      latitude: place.latitude, longitude: place.longitude, calendar: calendar)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text(Format.months(from: days[0].date, to: days[6].date))
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(width: 48, alignment: .leading)
                ForEach(Prayer.allCases) { prayer in
                    Text(prayer.name).unredacted().frame(maxWidth: .infinity)
                }
            }
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.65))
            .padding(.leading, 6)
            .padding(.bottom, 3)

            ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                HStack(spacing: 0) {
                    Text(index == 0 ? "Bugün" : Format.shortDay(day.date))
                        .font(.system(size: 12, weight: index == 0 ? .bold : .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(index == 0 ? 1 : 0.75))
                        .frame(width: 48, alignment: .leading)
                    ForEach(Prayer.allCases) { prayer in
                        let state = moment.state(at: day.time(prayer))
                        Text(Format.clock(day.time(prayer)))
                            .font(.system(size: 12.5, weight: state.tag == nil ? .medium : .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(state.color)
                            .padding(.vertical, 3)
                            .frame(maxWidth: .infinity)
                            .background(state.tag == nil ? .clear : state.fill, in: .rect(cornerRadius: 7))
                    }
                }
                .lineLimit(1)
                .padding(.leading, 6)
                .frame(maxHeight: .infinity)
                .background(.white.opacity(index == 0 ? 0.08 : 0), in: .rect(cornerRadius: 8))
            }
        }
        .padding(.horizontal, -6)
    }
}
