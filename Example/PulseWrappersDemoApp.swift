import SwiftUI
import PulseWrappers

/// Shared settings, backed by reactive UserDefaults storage.
///
/// Any screen holding a reference to this store observes the same keys, so a
/// write from one screen propagates to every other screen automatically.
final class SettingsStore: ObservableObject {
    @ObservableUserDefault(key: "demo.fontScale", defaultValue: 1.0)
    var fontScale: Double

    @ObservableUserDefault(key: "demo.isDarkMode", defaultValue: false)
    var isDarkMode: Bool
}

@main
struct PulseWrappersDemoApp: App {
    @StateObject private var settings = SettingsStore()

    var body: some Scene {
        WindowGroup {
            TabView {
                ControlsView(settings: settings)
                    .tabItem { Label("Controls", systemImage: "slider.horizontal.3") }

                PreviewScreen(settings: settings)
                    .tabItem { Label("Preview", systemImage: "eye") }
            }
        }
    }
}
