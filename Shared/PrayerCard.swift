import SwiftUI

/// Text layer of the widget in all its sizes; it sits on top of `Skyline`.
struct PrayerCard: View {
    enum Size { case small, medium, large, extraLarge, week }

    let size: Size
    let moment: PrayerMoment
    let place: Place
    /// Stops the countdown at `moment.now`, for drawing screenshots.
    var isStill = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            switch size {
            case .small: small
            case .medium: medium
            case .large: large
            case .extraLarge: extraLarge
            case .week: week
            }
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // MARK: Sizes

    @ViewBuilder private var small: some View {
        title(13)
        countdown(29)
        Spacer(minLength: 0)
        HStack {
            HStack(spacing: 4) {
                Circle().frame(width: 6, height: 6)
                Text(moment.current.name)
            }
            .foregroundStyle(PrayerMoment.State.active.color)
            Spacer(minLength: 2)
            Text("\(moment.next.name) \(Format.clock(moment.nextDate))")
                .monospacedDigit()
                .foregroundStyle(PrayerMoment.State.next.color)
        }
        .font(.system(size: 13, weight: .semibold, design: .rounded))
        .minimumScaleFactor(0.8)
        .lineLimit(1)
    }

    @ViewBuilder private var medium: some View {
        title(13)
        countdown(34).frame(width: 150, alignment: .leading)
        dayLabel
        placeLabel.padding(.top, 2)
        Spacer(minLength: 0)
        HStack(spacing: 4) {
            ForEach(Prayer.allCases) { prayer in
                VStack(spacing: 1) {
                    Text(prayer.name).font(.system(size: 11, weight: .medium, design: .rounded)).unredacted()
                    Text(Format.clock(moment.time(prayer)))
                        .font(.system(size: 13.5, weight: .bold, design: .rounded)).monospacedDigit()
                }
                .lineLimit(1)
                .padding(.vertical, 3)
                .frame(maxWidth: .infinity)
                .foregroundStyle(moment.state(prayer).color)
                .background(moment.state(prayer).tag == nil ? .clear : moment.state(prayer).fill,
                            in: .rect(cornerRadius: 9))
            }
        }
        .padding(.horizontal, -6)
        .padding(.bottom, -8)
    }

    @ViewBuilder private var large: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 0) {
                title(15)
                countdown(46)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                placeLabel
                Text(Format.day(moment.now))
                Text(Format.hijri(moment.now))
            }
            .font(.system(size: 12, weight: .medium, design: .rounded))
        }
        Spacer(minLength: 0)
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            GridRow { tile(.imsak); tile(.gunes); tile(.ogle) }
            GridRow { tile(.ikindi); tile(.aksam); tile(.yatsi) }
        }
    }

    private var extraLarge: some View {
        HStack(spacing: 32) {
            VStack(alignment: .leading, spacing: 0) { large }
                .frame(maxWidth: .infinity)
            WeekTable(moment: moment, place: place)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(Skyline.ink.opacity(0.72), in: .rect(cornerRadius: 14))
        }
    }

    private var week: some View {
        GeometryReader { geometry in
            // 32 is the widget's own margin; the table fills the ground up to a small gap.
            let ground = Skyline.weekGround(height: geometry.size.height + 32)
            VStack(alignment: .leading, spacing: 0) {
                title(13)
                countdown(34).frame(width: 150, alignment: .leading)
                dayLabel
                placeLabel.padding(.top, 2)
                Spacer(minLength: 0)
                WeekTable(moment: moment, place: place)
                    .frame(height: ground - 22)
                    .padding(.bottom, -4)
            }
        }
    }

    // MARK: Parts

    private func tile(_ prayer: Prayer) -> some View {
        let state = moment.state(prayer)
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 5) {
                // The tag takes the icon's place, so long names are never cut off.
                if state.tag == nil {
                    Image(systemName: prayer.symbol).font(.system(size: 11))
                }
                Text(prayer.name).font(.system(size: 12, weight: .medium, design: .rounded)).fixedSize().unredacted()
                Spacer(minLength: 0)
                if let tag = state.tag {
                    Text(tag).font(.system(size: 10, weight: .bold, design: .rounded)).fixedSize()
                }
            }
            Text(Format.clock(moment.time(prayer)))
                .font(.system(size: 19, weight: .bold, design: .rounded)).monospacedDigit()
        }
        .lineLimit(1)
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, minHeight: 56, maxHeight: 56, alignment: .leading)
        .foregroundStyle(state.color)
        .background(state.fill, in: .rect(cornerRadius: 12))
    }

    private func title(_ points: CGFloat) -> some View {
        Text(moment.isKerahat ? "Kerahat · \(moment.next.dative) kalan" : "\(moment.next.dative) kalan")
            .font(.system(size: points, weight: .semibold, design: .rounded))
            .foregroundStyle(moment.isKerahat ? Color.gold : .white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    private var dayLabel: some View {
        Text(Format.day(moment.now))
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .lineLimit(1)
    }

    private var placeLabel: some View {
        Text(place.name)
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .lineLimit(1)
            .opacity(0.9)
    }

    /// Ticks every second on its own, without widget refreshes.
    private func countdown(_ points: CGFloat) -> some View {
        Group {
            if isStill {
                Text(Format.countdown(moment.remaining))
            } else {
                Text(timerInterval: moment.now...moment.nextDate, countsDown: true)
            }
        }
            .font(.system(size: points, weight: .bold, design: .rounded))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(moment.isUrgent ? Color.gold : .white)
    }
}
