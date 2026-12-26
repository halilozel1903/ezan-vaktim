import SwiftUI

/// Full-bleed background: the sky of the current period, the sun or moon
/// moving behind a mosque silhouette, and a dark ground that carries the times.
struct Skyline: View {
    let size: PrayerCard.Size
    let moment: PrayerMoment

    static let ink = Color(red: 0.055, green: 0.070, blue: 0.165)

    var body: some View {
        // Plain vector shapes: WidgetKit stores every timeline entry, and a Canvas is costly to store.
        GeometryReader { geometry in
            let canvas = geometry.size
            let layout = self.layout(canvas)
            let ground = canvas.height - layout.ground
            let light = isNight ? Color.gold : Color.white.opacity(0.16)
            let mosque = mosqueTransform(canvas, ground: ground)
            ZStack {
                moment.current.sky
                if isNight { stars(canvas, below: ground).fill(.white.opacity(0.7)) }
                skyBody(canvas)
                    .fill(bodyColor)
                    .shadow(color: bodyColor.opacity(0.75), radius: layout.body)
                hills(canvas, ground: ground).fill(Self.ink.opacity(0.45))
                Self.mosque.applying(mosque).fill(Self.ink)
                Self.windows.applying(mosque).fill(light)
                Path(CGRect(x: 0, y: ground - 0.5, width: canvas.width, height: layout.ground + 1)).fill(Self.ink)
            }
        }
        .accessibilityHidden(true)
    }

    private var isNight: Bool { [.imsak, .aksam, .yatsi].contains(moment.current) }

    private struct Layout {
        /// Height of the dark ground, and the mosque's scale.
        var ground: CGFloat, scale: CGFloat
        /// The band of sky the sun or moon crosses, and its radius.
        var left: CGFloat, top: CGFloat, drop: CGFloat, body: CGFloat
    }

    /// Widget sizes differ between Macs, so tall layouts follow the real height.
    private func layout(_ canvas: CGSize) -> Layout {
        switch size {
        case .small:
            return Layout(ground: 40, scale: 0.72, left: 22, top: 80, drop: 22, body: 9)
        case .medium:
            return Layout(ground: 48, scale: 1, left: 176, top: 24, drop: 34, body: 12)
        case .large, .extraLarge:
            let sky = canvas.height - 150
            return Layout(ground: 150, scale: min(1.7, max(0.8, (sky - 92) / 77)),
                          left: 30, top: min(104, sky * 0.53), drop: sky * 0.25, body: 17)
        case .week:
            return Layout(ground: Self.weekGround(height: canvas.height), scale: 1,
                          left: 176, top: 26, drop: 36, body: 12)
        }
    }

    /// Leaves room above the week table for the countdown, the date and the place.
    static func weekGround(height: CGFloat) -> CGFloat {
        min(248, height - 120)
    }

    /// In the extra large size the right half belongs to the week table.
    private func stage(_ canvas: CGSize) -> CGFloat {
        size == .extraLarge ? canvas.width / 2 : canvas.width
    }

    private var bodyColor: Color {
        isNight ? Color(red: 0.98, green: 0.94, blue: 0.82) : Color(red: 1.0, green: 0.85, blue: 0.52)
    }

    private func mosqueTransform(_ canvas: CGSize, ground: CGFloat) -> CGAffineTransform {
        let scale = layout(canvas).scale
        let center = size == .small ? canvas.width / 2 : stage(canvas) - 87 * scale + (scale > 1 ? 26 : 0)
        return CGAffineTransform(translationX: center, y: ground).scaledBy(x: scale, y: scale)
    }

    /// Far hills, a lighter layer behind the mosque.
    private func hills(_ canvas: CGSize, ground: CGFloat) -> Path {
        let scale = layout(canvas).scale
        return Path { p in
            p.move(to: CGPoint(x: 0, y: canvas.height))
            for i in 0...40 {
                let t = Double(i) / 40
                let h = 11 + 5 * sin(t * 9 + 0.6) + 3 * sin(t * 23)
                p.addLine(to: CGPoint(x: t * canvas.width, y: ground - h * scale))
            }
            p.addLine(to: CGPoint(x: canvas.width, y: canvas.height))
            p.closeSubpath()
        }
    }

    /// Drawn around x = 0 with the ground at y = 0; about 130 wide and 78 high.
    private static let mosque: Path = {
        func dome(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat) -> Path {
            Path { p in
                p.move(to: CGPoint(x: x - rx, y: y))
                p.addCurve(to: CGPoint(x: x, y: y - ry), control1: CGPoint(x: x - rx, y: y - ry * 0.62),
                           control2: CGPoint(x: x - rx * 0.5, y: y - ry * 0.95))
                p.addCurve(to: CGPoint(x: x + rx, y: y), control1: CGPoint(x: x + rx * 0.5, y: y - ry * 0.95),
                           control2: CGPoint(x: x + rx, y: y - ry * 0.62))
                p.closeSubpath()
            }
        }
        var shape = Path()
        shape.addRect(CGRect(x: -52, y: -17, width: 104, height: 18))
        shape.addRect(CGRect(x: -27, y: -29, width: 54, height: 14))
        shape.addPath(dome(0, -28, 25, 25))
        for side: CGFloat in [-1, 1] {
            shape.addPath(dome(side * 27, -16, 14, 13))
            shape.addPath(dome(side * 45, -16, 7, 7))
            // Alternate minaret heights: outer pair tall, inner pair shorter.
            for (x, height): (CGFloat, CGFloat) in [(63, 62), (52, 50)] {
                let c = side * x
                shape.addRect(CGRect(x: c - 2, y: -height, width: 4, height: height + 1))
                shape.addRect(CGRect(x: c - 3.6, y: -height * 0.60, width: 7.2, height: 2.2))
                shape.addRect(CGRect(x: c - 3.6, y: -height * 0.86, width: 7.2, height: 2.2))
                shape.move(to: CGPoint(x: c - 2.8, y: -height))
                shape.addLine(to: CGPoint(x: c, y: -height - 15))
                shape.addLine(to: CGPoint(x: c + 2.8, y: -height))
                shape.closeSubpath()
            }
        }
        shape.addRect(CGRect(x: -0.6, y: -59, width: 1.2, height: 8))
        return shape
    }()

    private static let windows = Path { p in
        for i in -4...4 {
            p.addRoundedRect(in: CGRect(x: CGFloat(i) * 10 - 1.7, y: -11, width: 3.4, height: 7),
                             cornerSize: CGSize(width: 1.7, height: 1.7))
        }
        for i in -2...2 {
            p.addRoundedRect(in: CGRect(x: CGFloat(i) * 8.5 - 1.1, y: -26, width: 2.2, height: 4.5),
                             cornerSize: CGSize(width: 1.1, height: 1.1))
        }
    }

    /// The sun as a disc, or the moon as a crescent, at its place for this moment.
    private func skyBody(_ canvas: CGSize) -> Path {
        let l = layout(canvas)
        let day = moment.day
        let start: Date, end: Date
        if isNight {
            start = moment.currentStart
            end = moment.nextDate
        } else {
            start = day.time(.gunes)
            end = day.time(.aksam)
        }
        let t = min(max(moment.now.timeIntervalSince(start) / end.timeIntervalSince(start), 0), 1)
        let right = stage(canvas) - 24
        let c = CGPoint(x: l.left + t * (right - l.left), y: l.top + (1 - sin(t * .pi)) * l.drop)
        let r = l.body
        let disc = circle(c, r)
        guard isNight else { return disc }
        return disc.subtracting(circle(CGPoint(x: c.x + r * 0.5, y: c.y - r * 0.26), r * 0.84))
    }

    private func stars(_ canvas: CGSize, below ground: CGFloat) -> Path {
        let stars: [(Double, Double, Double)] = [
            (0.05, 0.62, 0.9), (0.13, 0.80, 0.7), (0.22, 0.66, 0.6), (0.31, 0.84, 0.8), (0.41, 0.58, 0.9),
            (0.47, 0.20, 0.7), (0.53, 0.42, 0.6), (0.59, 0.10, 0.9), (0.66, 0.30, 0.7), (0.74, 0.14, 0.6),
            (0.82, 0.36, 0.9), (0.90, 0.10, 0.7), (0.96, 0.46, 0.8),
        ]
        return Path { p in
            for (x, y, r) in stars {
                p.addPath(circle(CGPoint(x: x * canvas.width, y: y * ground), r * 1.3))
            }
        }
    }

    private func circle(_ c: CGPoint, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
    }
}
