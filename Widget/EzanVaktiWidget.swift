import SwiftUI
import WidgetKit

struct PrayerEntry: TimelineEntry {
    let date: Date
    let place: Place
    let moment: PrayerMoment

    init(date: Date, place: Place) {
        self.date = date
        self.place = place
        moment = PrayerMoment(now: date, place: place)
    }
}

struct PrayerProvider: TimelineProvider {
    func placeholder(in context: Context) -> PrayerEntry {
        PrayerEntry(date: .now, place: Place.load() ?? .fallback)
    }

    func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
        completion(PrayerEntry(date: .now, place: Place.load() ?? .fallback))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let place = Place.load() ?? .fallback
        let now = Date.now
        let entries = WidgetTimeline.dates(from: now, place: place).map { PrayerEntry(date: $0, place: place) }
        let refresh = now.addingTimeInterval(6 * 3600)
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }
}

private struct EntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PrayerEntry

    private var size: PrayerCard.Size {
        switch family {
        case .systemSmall: .small
        case .systemLarge: .week
        case .systemExtraLarge: .extraLarge
        default: .medium
        }
    }

    var body: some View {
        PrayerCard(size: size, moment: entry.moment, place: entry.place)
            .containerBackground(for: .widget) { Skyline(size: size, moment: entry.moment) }
    }
}

struct EzanVaktiWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "EzanVaktiWidget", provider: PrayerProvider()) { entry in
            EntryView(entry: entry)
                .environment(\.locale, Locale(identifier: "tr_TR"))
        }
        .configurationDisplayName("Ezan Vaktim")
        .description("Sıradaki vakit ve kalan süre. Büyük boyda 7 günün vakitleri alt alta.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge])
        // The silhouette is the design; keep it when macOS fades desktop widgets.
        .containerBackgroundRemovable(false)
    }
}

@main
struct EzanVaktiWidgets: WidgetBundle {
    var body: some Widget {
        EzanVaktiWidget()
    }
}
