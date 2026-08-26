import Foundation
import Combine
import CryptoKit
import AppKit

@MainActor
final class ClipboardStore: ObservableObject {
    @Published private(set) var items: [ClipboardItem]

    static let maximumHistoryItems = 50
    private static let maximumContentLength = 20_000
    private static let maximumImageSize = 20 * 1024 * 1024

    private let fileURL: URL
    private let imageDirectoryURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init() {
        self.fileURL = Self.historyURL()
        self.imageDirectoryURL = Self.imageDirectoryURL()
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()

        let loadedItems = Self.loadHistory(from: fileURL, decoder: decoder)
        self.items = Array(loadedItems.prefix(Self.maximumHistoryItems))

        if self.items.count != loadedItems.count {
            let retainedFileNames = Set(self.items.compactMap(\.imageFileName))
            let removedFileNames = loadedItems
                .compactMap(\.imageFileName)
                .filter { !retainedFileNames.contains($0) }
            removedFileNames.forEach { fileName in
                try? FileManager.default.removeItem(at: imageDirectoryURL.appendingPathComponent(fileName))
            }
            save()
        }
    }

    func add(content: String) {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return
        }

        let normalizedContent = Self.truncatedContent(content)
        if items.first?.textContent == normalizedContent {
            return
        }

        var updatedItems = items.filter { $0.textContent != normalizedContent }
        updatedItems.insert(ClipboardItem(content: normalizedContent), at: 0)
        let removedItems = removedItems(from: items, afterUpdatingTo: updatedItems)
        items = limitedItems(updatedItems)
        cleanupImages(for: removedItems, retaining: items)
        save()
    }

    func add(imageData: Data) {
        guard !imageData.isEmpty, imageData.count <= Self.maximumImageSize else {
            if imageData.count > Self.maximumImageSize {
                NSLog("Skipped clipboard image larger than 20 MB")
            }
            return
        }

        let fingerprint = Self.fingerprint(for: imageData)
        if items.first?.isImage == true, items.first?.fingerprint == fingerprint {
            return
        }

        let fileName = UUID().uuidString + ".png"
        let imageURL = imageDirectoryURL.appendingPathComponent(fileName)
        do {
            try imageData.write(to: imageURL, options: [.atomic])
        } catch {
            NSLog("Failed to save clipboard image: \(error.localizedDescription)")
            return
        }

        var updatedItems = items.filter { $0.fingerprint != fingerprint }
        updatedItems.insert(
            ClipboardItem(imageFileName: fileName, fingerprint: fingerprint),
            at: 0
        )

        let removedItems = removedItems(from: items, afterUpdatingTo: updatedItems)
        items = limitedItems(updatedItems)
        cleanupImages(for: removedItems, retaining: items)
        save()
    }

    func clear() {
        let imageFileNames = items.compactMap(\.imageFileName)
        items.removeAll()
        imageFileNames.forEach { removeImageFile(named: $0) }
        save()
    }

    func remove(id: ClipboardItem.ID) {
        let removedItems = items.filter { $0.id == id }
        items.removeAll { $0.id == id }
        removedItems.compactMap(\.imageFileName).forEach { removeImageFile(named: $0) }
        save()
    }

    func image(for item: ClipboardItem) -> NSImage? {
        guard let imageFileName = item.imageFileName else {
            return nil
        }
        guard let data = try? Data(contentsOf: imageDirectoryURL.appendingPathComponent(imageFileName)) else {
            return nil
        }
        return NSImage(data: data)
    }

    func imageData(for item: ClipboardItem) -> Data? {
        guard let imageFileName = item.imageFileName else {
            return nil
        }
        return try? Data(contentsOf: imageDirectoryURL.appendingPathComponent(imageFileName))
    }

    private func save() {
        do {
            let data = try encoder.encode(items)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            NSLog("Failed to save clipboard history: \(error.localizedDescription)")
        }
    }

    private static func truncatedContent(_ content: String) -> String {
        guard content.count > maximumContentLength else {
            return content
        }

        return String(content.prefix(maximumContentLength))
    }

    private static func fingerprint(for data: Data) -> String {
        SHA256.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
    }

    private func limitedItems(_ items: [ClipboardItem]) -> [ClipboardItem] {
        Array(items.prefix(Self.maximumHistoryItems))
    }

    private func removedItems(
        from oldItems: [ClipboardItem],
        afterUpdatingTo updatedItems: [ClipboardItem]
    ) -> [ClipboardItem] {
        let retainedIDs = Set(limitedItems(updatedItems).map(\.id))
        return oldItems.filter { !retainedIDs.contains($0.id) }
    }

    private func cleanupImages(for removedItems: [ClipboardItem], retaining items: [ClipboardItem]) {
        let retainedFileNames = Set(items.compactMap(\.imageFileName))
        for fileName in removedItems.compactMap(\.imageFileName) where !retainedFileNames.contains(fileName) {
            removeImageFile(named: fileName)
        }
    }

    private func removeImageFile(named fileName: String) {
        let imageURL = imageDirectoryURL.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: imageURL)
    }

    private static func loadHistory(from url: URL, decoder: JSONDecoder) -> [ClipboardItem] {
        guard let data = try? Data(contentsOf: url) else {
            return []
        }

        do {
            return try decoder.decode([ClipboardItem].self, from: data)
        } catch {
            NSLog("Failed to load clipboard history: \(error.localizedDescription)")
            return []
        }
    }

    private static func historyURL() -> URL {
        let fileManager = FileManager.default
        let fallbackURL = fileManager.currentDirectoryPath.isEmpty
            ? URL(fileURLWithPath: NSTemporaryDirectory())
            : URL(fileURLWithPath: fileManager.currentDirectoryPath)
        let baseURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? fallbackURL
        let directoryURL = baseURL.appendingPathComponent("PastemeLite", isDirectory: true)
        try? fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        return directoryURL.appendingPathComponent("history.json")
    }

    private static func imageDirectoryURL() -> URL {
        let directoryURL = historyURL().deletingLastPathComponent().appendingPathComponent("Images", isDirectory: true)
        try? FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        return directoryURL
    }
}
