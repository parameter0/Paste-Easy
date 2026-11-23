import AppKit
import SwiftUI

struct ClipboardPanelView: View {
    @ObservedObject var viewModel: ClipboardPanelViewModel
    @FocusState private var searchFocused: Bool

    var body: some View {
        VStack(spacing: 12) {
            header

            TextField("Search clipboard", text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)
                .focused($searchFocused)

            Divider()

            if viewModel.filteredItems.isEmpty {
                emptyState
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        // 非惰性的顶部锚点，避免 LazyVStack 中首行未实例化导致 scrollTo 失效
                        Color.clear
                            .frame(height: 0)
                            .id(Self.topAnchorID)

                        LazyVStack(spacing: 8) {
                            ForEach(viewModel.filteredItems) { item in
                                ClipboardRow(
                                    item: item,
                                    image: viewModel.image(for: item),
                                    isSelected: item.id == viewModel.selectedItemID,
                                    onSelect: {
                                        viewModel.select(item)
                                    }
                                )
                                .id(item.id)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onChange(of: viewModel.scrollToTopSignal) { _ in
                        searchFocused = true
                        scrollToTop(proxy: proxy)
                    }
                    .onAppear {
                        scrollToTop(proxy: proxy)
                    }
                }
            }
        }
        .padding(16)
        .frame(width: 520, height: 620)
        .onAppear {
            searchFocused = true
            viewModel.showLatestSelection()
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }

    /// 面板每次显示时把列表滚回最上方（最新内容在顶部）。
    private static let topAnchorID = "clipboard-list-top"

    private func scrollToTop(proxy: ScrollViewProxy) {
        proxy.scrollTo(Self.topAnchorID, anchor: .top)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Clipboard History")
                    .font(.title2.weight(.semibold))
                Text("Use ↑ ↓ and Return to pick an item")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "doc.on.clipboard")
                .font(.system(size: 26))
                .foregroundStyle(.secondary)
            Text("No clipboard history yet")
                .font(.headline)
            Text("Copy text or an image first, then press Option+V.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct ClipboardRow: View {
    let item: ClipboardItem
    let image: NSImage?
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    if item.isImage {
                        if let image {
                            Image(nsImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: .infinity, maxHeight: 180, alignment: .leading)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        } else {
                            Label("Image unavailable", systemImage: "photo.on.rectangle.angled")
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text(item.preview)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                    }

                    Text(item.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Image(systemName: item.isImage ? "photo" : "return.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? Color.accentColor.opacity(0.16) : Color(nsColor: .controlBackgroundColor))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
