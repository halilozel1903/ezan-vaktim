import ServiceManagement
import SwiftUI
import WidgetKit

@main
struct EzanVaktiApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra {
            MenuContent(store: delegate.store)
        } label: {
            MenuBarLabel(store: delegate.store)
        }
        .menuBarExtraStyle(.window)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let store = PlaceStore()

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let i = CommandLine.arguments.firstIndex(of: "--previews"), i + 1 < CommandLine.arguments.count {
            Previews.write(to: URL(fileURLWithPath: CommandLine.arguments[i + 1]))
            exit(0)
        }
        store.start()
        // Only a new build has to redraw the widget; an ordinary login does not.
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        if UserDefaults.standard.string(forKey: "drawnBuild") != build {
            WidgetCenter.shared.reloadAllTimelines()
            UserDefaults.standard.set(build, forKey: "drawnBuild")
        }
        // Start at login by default, but only decide once: the user can turn it off.
        if !UserDefaults.standard.bool(forKey: "loginItemConfigured") {
            try? SMAppService.mainApp.register()
            UserDefaults.standard.set(true, forKey: "loginItemConfigured")
        }
    }
}

private struct MenuBarLabel: View {
    @ObservedObject var store: PlaceStore

    var body: some View {
        let m = store.moment
        Text("\(m.next.name) \(Format.remaining(m.remaining))")
    }
}

private struct MenuContent: View {
    @ObservedObject var store: PlaceStore
    @State private var opensAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        VStack(spacing: 0) {
            PrayerCard(size: .large, moment: store.moment, place: store.place ?? .fallback)
                .padding(16)
                .frame(width: 364, height: 382)
                .background(Skyline(size: .large, moment: store.moment))
            controls
                .padding(.horizontal, 16)
                .padding(.bottom, 14)
        }
        .foregroundStyle(.white)
        .background(Skyline.ink)
        .environment(\.colorScheme, .dark)
        .onChange(of: opensAtLogin) { _, on in
            do {
                if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            } catch {
                opensAtLogin = SMAppService.mainApp.status == .enabled
            }
        }
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let problem = store.problem {
                HStack {
                    Label(problem, systemImage: "location.slash").font(.caption)
                    Spacer()
                    Button("Ayarları aç") {
                        NSWorkspace.shared.open(URL(string:
                            "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices")!)
                    }
                    .controlSize(.small)
                }
            }
            HStack {
                Toggle("Mac açılınca başlat", isOn: $opensAtLogin).toggleStyle(.checkbox)
                Spacer()
                Button { store.refresh() } label: { Image(systemName: "location") }
                    .help("Konumu yenile")
                Button { NSApp.terminate(nil) } label: { Image(systemName: "power") }
                    .help("Çık")
            }
            .font(.caption)
        }
    }
}
