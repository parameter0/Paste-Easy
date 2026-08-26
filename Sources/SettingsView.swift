import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: SettingsStore

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Shortcut Settings")
                .font(.title2.weight(.semibold))

            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Global Hotkey")
                        .font(.headline)

                    HStack(spacing: 10) {
                        modifierToggle(.command)
                        modifierToggle(.option)
                        modifierToggle(.control)
                        modifierToggle(.shift)
                    }

                    Picker("Key", selection: keyBinding) {
                        ForEach(HotKeyKey.allCases, id: \.self) { key in
                            Text(key.label).tag(key)
                        }
                    }
                    .pickerStyle(.menu)

                    Text("Current: \(store.settings.hotKey.displayTitle)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            HStack {
                Button("Restore Default") {
                    store.restoreDefaults()
                }

                Spacer()
            }

            Spacer()
        }
        .padding(20)
        .frame(width: 420, height: 320)
    }

    private func modifierToggle(_ modifier: HotKeyModifier) -> some View {
        Toggle(modifier.label, isOn: Binding(
            get: {
                store.settings.hotKey.modifiers.contains(modifier)
            },
            set: { isOn in
                store.setModifier(modifier, enabled: isOn)
            }
        ))
        .toggleStyle(.checkbox)
    }

    private var keyBinding: Binding<HotKeyKey> {
        Binding(
            get: { store.settings.hotKey.key },
            set: { store.setKey($0) }
        )
    }
}
