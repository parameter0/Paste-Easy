import AppKit
import Carbon.HIToolbox
import SwiftUI

@MainActor
final class ClipboardPanelController: NSObject, NSWindowDelegate {
    private let window: NSPanel
    private let viewModel: ClipboardPanelViewModel
    private var keyMonitor: Any?
    private var previousApplication: NSRunningApplication?

    init(store: ClipboardStore) {
        self.viewModel = ClipboardPanelViewModel(store: store)
        let rootView = ClipboardPanelView(viewModel: viewModel)
        let hostingView = NSHostingView(rootView: rootView)

        self.window = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 520, height: 620),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        super.init()

        window.contentView = hostingView
        window.isFloatingPanel = true
        window.level = .floating
        window.title = "Clipboard"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.hidesOnDeactivate = true
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.delegate = self

        viewModel.onCloseRequested = { [weak self] in
            self?.hide()
        }
        viewModel.onPasteRequested = { [weak self] in
            self?.pasteIntoPreviousApplication()
        }
    }

    func show() {
        let frontmostApplication = NSWorkspace.shared.frontmostApplication
        if frontmostApplication?.processIdentifier != ProcessInfo.processInfo.processIdentifier {
            previousApplication = frontmostApplication
        }

        viewModel.prepareForPresentation()
        NSApp.activate(ignoringOtherApps: true)
        window.center()
        window.makeKeyAndOrderFront(nil)
        installKeyboardMonitorIfNeeded()

        // 窗口复用时 SwiftUI onAppear 不会再触发，这里显式滚回顶部。
        // 放到下一个 runloop，确保窗口已显示、列表已完成布局。
        DispatchQueue.main.async { [weak self] in
            self?.viewModel.requestScrollToTop()
        }
    }

    func toggle() {
        if window.isVisible {
            hide()
        } else {
            show()
        }
    }

    func hide() {
        window.orderOut(nil)
        removeKeyboardMonitor()
    }

    func windowWillClose(_ notification: Notification) {
        removeKeyboardMonitor()
    }

    private func installKeyboardMonitorIfNeeded() {
        guard keyMonitor == nil else {
            return
        }

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else {
                return event
            }

            switch event.keyCode {
            case UInt16(kVK_Escape):
                self.hide()
                return nil
            case UInt16(kVK_Return), UInt16(kVK_ANSI_KeypadEnter):
                self.viewModel.selectCurrentItem()
                return nil
            case UInt16(kVK_DownArrow):
                self.viewModel.moveSelection(by: 1)
                return nil
            case UInt16(kVK_UpArrow):
                self.viewModel.moveSelection(by: -1)
                return nil
            default:
                return event
            }
        }
    }

    private func removeKeyboardMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
    }

    private func pasteIntoPreviousApplication() {
        let targetApplication = previousApplication

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            if let targetApplication, targetApplication.processIdentifier != ProcessInfo.processInfo.processIdentifier {
                targetApplication.activate(options: [.activateIgnoringOtherApps])
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
                let pasted = PasteController.performPasteIfPermitted(promptForPermission: true)
                self.previousApplication = nil
                if !pasted {
                    self.showAccessibilityPermissionAlert()
                }
            }
        }
    }

    private func showAccessibilityPermissionAlert() {
        let alert = NSAlert()
        alert.messageText = "Enable Accessibility to paste automatically"
        alert.informativeText = "Pasteme Lite copied the selected text. To insert it at the cursor automatically, allow Pasteme Lite in System Settings > Privacy & Security > Accessibility."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}
