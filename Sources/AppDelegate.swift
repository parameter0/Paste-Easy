import AppKit
import Combine

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settingsStore = SettingsStore()
    private let clipboardStore: ClipboardStore
    private var clipboardMonitor: ClipboardMonitor?
    private var hotKeyManager: HotKeyManager?
    private var panelController: ClipboardPanelController?
    private var settingsWindowController: SettingsWindowController?
    private var statusItem: NSStatusItem?
    private var cancellables = Set<AnyCancellable>()

    override init() {
        self.clipboardStore = ClipboardStore()
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let panelController = ClipboardPanelController(store: clipboardStore)
        self.panelController = panelController

        let settingsWindowController = SettingsWindowController(store: settingsStore)
        self.settingsWindowController = settingsWindowController

        let hotKeyManager = HotKeyManager { [weak self] in
            self?.panelController?.toggle()
        }
        self.hotKeyManager = hotKeyManager

        settingsStore.$settings
            .sink { [weak self] settings in
                self?.hotKeyManager?.register(settings: settings.hotKey)
            }
            .store(in: &cancellables)

        hotKeyManager.register(settings: settingsStore.settings.hotKey)

        let monitor = ClipboardMonitor { [weak self] content in
            switch content {
            case .text(let text):
                self?.clipboardStore.add(content: text)
            case .image(let imageData):
                self?.clipboardStore.add(imageData: imageData)
            }
        }
        clipboardMonitor = monitor
        monitor.start()

        buildStatusItem()
    }

    func applicationWillTerminate(_ notification: Notification) {
        clipboardMonitor?.stop()
        hotKeyManager?.stop()
        cancellables.removeAll()

        if let statusItem {
            NSStatusBar.system.removeStatusItem(statusItem)
            self.statusItem = nil
        }
    }

    private func buildStatusItem() {
        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        self.statusItem = statusItem

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Pasteme Lite")
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Show Clipboard", action: #selector(showClipboard), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q"))

        menu.items.forEach { $0.target = self }
        statusItem.menu = menu
    }

    @objc private func showClipboard() {
        panelController?.show()
    }

    @objc private func openSettings() {
        settingsWindowController?.show()
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
