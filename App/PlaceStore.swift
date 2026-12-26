import AppKit
import Combine
import CoreLocation
import WidgetKit

/// Follows the Mac's location, saves it for the widget and drives the menu bar.
@MainActor
final class PlaceStore: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var place = Place.load()
    @Published private(set) var problem: String?
    @Published private(set) var now = Date.now

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var timer: Timer?
    private var hasStarted = false
    private var hasAsked = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        timer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.now = .now }
        }
        // The widget already knows the coming two days, so waking up must not make it
        // start over; `update` reloads it when the place has really changed.
        let refresh: @Sendable (Notification) -> Void = { [weak self] _ in
            Task { @MainActor in
                self?.now = .now
                self?.refresh()
            }
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main, using: refresh)
        NotificationCenter.default.addObserver(
            forName: .NSSystemTimeZoneDidChange, object: nil, queue: .main) { _ in
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    var moment: PrayerMoment { PrayerMoment(now: now, place: place ?? .fallback) }

    /// Called once the app is really running; drawing previews never touches location.
    func start() {
        hasStarted = true
        refresh()
    }

    func refresh() {
        guard hasStarted else { return }
        switch manager.authorizationStatus {
        case .notDetermined:
            // Core Location also reports this state on launch, so ask only once.
            guard !hasAsked else { return }
            hasAsked = true
            NSApp.activate(ignoringOtherApps: true)
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            problem = "Konum izni kapalı"
        default:
            problem = nil
            manager.requestLocation()
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in self.refresh() }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in await self.update(location) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.problem = "Konum alınamadı, son bilinen yer kullanılıyor" }
    }

    private func update(_ location: CLLocation) async {
        let mark = try? await geocoder.reverseGeocodeLocation(
            location, preferredLocale: Locale(identifier: "tr_TR")).first
        let name = mark?.subAdministrativeArea ?? mark?.locality ?? mark?.administrativeArea
        // Two decimals (about 1 km) is plenty for prayer times.
        let latitude = (location.coordinate.latitude * 100).rounded() / 100
        let longitude = (location.coordinate.longitude * 100).rounded() / 100
        problem = nil
        if let place, abs(place.latitude - latitude) < 0.025, abs(place.longitude - longitude) < 0.025,
           name == nil || name == place.name {
            // Same spot: small drift, or no network yet to look up the name.
            return
        }
        let new = Place(name: name ?? "Konumum", latitude: latitude, longitude: longitude)
        do {
            try new.save()
            place = new
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            problem = "Konum kaydedilemedi"
        }
    }
}
