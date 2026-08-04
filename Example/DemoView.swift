import SwiftUI
import PulseWrappers

/// Screen A — writes the shared values.
struct ControlsView: View {
    let settings: SettingsStore
    @State private var fontScale = 1.0
    @State private var isDarkMode = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Font scale") {
                    Slider(value: $fontScale, in: 0.5...2.0, step: 0.1)
                    Text("Scale: \(fontScale, specifier: "%.1f")×")
                        .font(.system(size: 17 * fontScale))
                }
                Section("Appearance") {
                    Toggle("Dark mode", isOn: $isDarkMode)
                }
                Section {
                    Text("Change these, then open the Preview tab — it updates live because both screens observe the same @ObservableUserDefault keys.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Controls")
            // Push local edits into shared storage.
            .onChange(of: fontScale) { settings.fontScale = $0 }
            .onChange(of: isDarkMode) { settings.isDarkMode = $0 }
            .onAppear {
                fontScale = settings.fontScale
                isDarkMode = settings.isDarkMode
            }
        }
    }
}

/// Screen B — reacts to the shared values without knowing who changed them.
struct PreviewScreen: View {
    let settings: SettingsStore
    @State private var fontScale = 1.0
    @State private var isDarkMode = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Live preview")
                    .font(.system(size: 28 * fontScale, weight: .bold))
                Text("This text scales and themes itself the instant you change a control on the other tab.")
                    .font(.system(size: 17 * fontScale))
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(isDarkMode ? Color.black : Color(white: 0.97))
            .foregroundStyle(isDarkMode ? .white : .black)
            .navigationTitle("Preview")
            // Subscribe to the shared publishers — updates arrive automatically.
            .onReceive(settings.$fontScale) { fontScale = $0 }
            .onReceive(settings.$isDarkMode) { isDarkMode = $0 }
        }
    }
}
