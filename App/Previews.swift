import SwiftUI

/// Draws the cards to PNG files, to check the design without placing widgets.
@MainActor
enum Previews {
    static func write(to folder: URL) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let sizes: [(PrayerCard.Size, String, CGSize)] = [
            (.small, "small", CGSize(width: 160, height: 160)),
            (.medium, "medium", CGSize(width: 340, height: 160)),
            (.large, "panel", CGSize(width: 364, height: 382)),
            (.week, "large", CGSize(width: 340, height: 340)),
            (.extraLarge, "extra-large", CGSize(width: 710, height: 340)),
        ]
        let place = Place(name: "İstanbul", latitude: 41.0082, longitude: 28.9784)
        for hour in [7, 11, 14, 17, 22] {
            let now = Calendar.prayer.date(bySettingHour: hour, minute: 20, second: 0, of: .now)!
            let moment = PrayerMoment(now: now, place: place)
            for (size, name, frame) in sizes {
                let card = PrayerCard(size: size, moment: moment, place: place, isStill: true)
                    .padding(16)
                    .frame(width: frame.width, height: frame.height)
                    .background(Skyline(size: size, moment: moment))
                    .clipShape(.rect(cornerRadius: 22))
                    .environment(\.colorScheme, .dark)
                let renderer = ImageRenderer(content: card)
                renderer.scale = 2
                guard let image = renderer.cgImage else { continue }
                let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
                try? png?.write(to: folder.appendingPathComponent("\(name)-\(hour).png"))
            }
        }

        // How long one full refresh of the large widget takes to draw.
        let dates = WidgetTimeline.dates(from: .now, place: place)
        let start = Date.now
        for date in dates {
            let moment = PrayerMoment(now: date, place: place)
            let renderer = ImageRenderer(content: PrayerCard(size: .week, moment: moment, place: place)
                .padding(16).frame(width: 364, height: 382).background(Skyline(size: .week, moment: moment)))
            _ = renderer.cgImage
        }
        print("Drew \(dates.count) timeline entries in \(String(format: "%.2f", -start.timeIntervalSinceNow)) s")
    }
}
