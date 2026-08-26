import AppKit
import Combine
import Foundation

@MainActor
final class ClipboardPanelViewModel: ObservableObject {
    @Published var searchText: String = "" {
        didSet {
            syncSelection()
        }
    }

    @Published private(set) var selectedItemID: ClipboardItem.ID?

    private unowned let store: ClipboardStore
    private var cancellables = Set<AnyCancellable>()

    var onCloseRequested: () -> Void = {}
    var onPasteRequested: () -> Void = {}

    init(store: ClipboardStore) {
        self.store = store

        store.$items
            .sink { [weak self] _ in
                self?.syncSelection()
            }
            .store(in: &cancellables)
    }

    var filteredItems: [ClipboardItem] {
        let term = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else {
            return store.items
        }

        return store.items.filter { item in
            item.searchText.localizedCaseInsensitiveContains(term)
        }
    }

    var selectedItem: ClipboardItem? {
        guard let selectedItemID else {
            return filteredItems.first
        }

        return filteredItems.first { $0.id == selectedItemID }
    }

    func showLatestSelection() {
        syncSelection()
    }

    func moveSelection(by offset: Int) {
        let items = filteredItems
        guard !items.isEmpty else {
            selectedItemID = nil
            return
        }

        let currentIndex = items.firstIndex(where: { $0.id == selectedItemID }) ?? 0
        let nextIndex = min(max(currentIndex + offset, 0), items.count - 1)
        selectedItemID = items[nextIndex].id
    }

    func selectCurrentItem() {
        guard let item = selectedItem else {
            return
        }

        select(item)
    }

    func select(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        let didWrite: Bool
        if let textContent = item.textContent {
            didWrite = pasteboard.setString(textContent, forType: .string)
        } else if let imageData = store.imageData(for: item) {
            didWrite = pasteboard.setData(imageData, forType: .png)
        } else {
            didWrite = false
        }

        guard didWrite else {
            return
        }

        onCloseRequested()
        onPasteRequested()
    }

    func image(for item: ClipboardItem) -> NSImage? {
        store.image(for: item)
    }

    func resetSearch() {
        searchText = ""
        syncSelection()
    }

    private func syncSelection() {
        let items = filteredItems
        guard !items.isEmpty else {
            selectedItemID = nil
            return
        }

        if let selectedItemID, items.contains(where: { $0.id == selectedItemID }) {
            return
        }

        selectedItemID = items.first?.id
    }
}
