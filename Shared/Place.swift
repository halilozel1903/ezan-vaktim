import Foundation
#if canImport(Glibc)
import Glibc
#endif

/// The last known location. The app writes it, the widget reads it.
struct Place: Codable, Equatable {
    var name: String
    var latitude: Double
    var longitude: Double

    static let fallback = Place(name: "İstanbul (varsayılan)", latitude: 41.0082, longitude: 28.9784)

    private static var file: URL {
        // The widget is sandboxed, so ask the system for the real home folder.
        let home = getpwuid(getuid()).flatMap { String(cString: $0.pointee.pw_dir) } ?? NSHomeDirectory()
        return URL(fileURLWithPath: home)
            .appendingPathComponent("Library/Application Support/EzanVakti/place.json")
    }

    static func load() -> Place? {
        guard let data = try? Data(contentsOf: file) else { return nil }
        return try? JSONDecoder().decode(Place.self, from: data)
    }

    func save() throws {
        try FileManager.default.createDirectory(
            at: Self.file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(self).write(to: Self.file, options: .atomic)
    }
}
