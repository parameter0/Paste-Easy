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

    /// 每次面板显示时更新一次，驱动列表滚动回顶部。
    @Published private(set) var scrollToTopSignal = UUID()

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
        scrollToTopSignal = UUID()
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

    /// 每次面板打开前调用：清空搜索，选中最新一条。
    func prepareForPresentation() {
        searchText = ""
        selectedItemID = filteredItems.first?.id
    }

    /// 窗口显示后调用：触发列表滚回顶部。
    func requestScrollToTop() {
        scrollToTopSignal = UUID()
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
