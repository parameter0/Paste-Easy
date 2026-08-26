import Foundation
import SwiftUI

@MainActor
final class SettingsStore: ObservableObject {
    @Published private(set) var settings: AppSettings

    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init() {
        self.fileURL = Self.settingsURL()
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        self.encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.settings = Self.loadSettings(from: fileURL, decoder: decoder)
    }

    func setModifier(_ modifier: HotKeyModifier, enabled: Bool) {
        var updated = settings
        if enabled {
            updated.hotKey.modifiers.insert(modifier)
        } else {
            updated.hotKey.modifiers.remove(modifier)
        }
        update(updated)
    }

    func setKey(_ key: HotKeyKey) {
        var updated = settings
        updated.hotKey.key = key
        update(updated)
    }

    func restoreDefaults() {
        update(AppSettings())
    }

    private func update(_ newSettings: AppSettings) {
        settings = newSettings
        save()
    }

    private func save() {
        do {
            let data = try encoder.encode(settings)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            NSLog("Failed to save settings: \(error.localizedDescription)")
        }
    }

    private static func loadSettings(from url: URL, decoder: JSONDecoder) -> AppSettings {
        guard let data = try? Data(contentsOf: url) else {
            return AppSettings()
        }

        do {
            return try decoder.decode(AppSettings.self, from: data)
        } catch {
            NSLog("Failed to load settings: \(error.localizedDescription)")
            return AppSettings()
        }
    }

    private static func settingsURL() -> URL {
        let fileManager = FileManager.default
        let baseURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let directoryURL = baseURL.appendingPathComponent("PastemeLite", isDirectory: true)
        try? fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        return directoryURL.appendingPathComponent("settings.json")
    }
}
