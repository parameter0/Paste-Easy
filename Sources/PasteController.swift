import ApplicationServices
import Carbon.HIToolbox
import Foundation

@MainActor
enum PasteController {
    static func performPasteIfPermitted(promptForPermission: Bool) -> Bool {
        guard isAccessibilityTrusted(promptForPermission: promptForPermission) else {
            NSLog("Accessibility permission is required to paste automatically.")
            return false
        }

        guard let source = CGEventSource(stateID: .hidSystemState) else {
            return false
        }

        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: false)
        keyDown?.flags = .maskCommand
        keyUp?.flags = .maskCommand
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
        return true
    }

    private static func isAccessibilityTrusted(promptForPermission: Bool) -> Bool {
        let options = [
            "AXTrustedCheckOptionPrompt": promptForPermission
        ] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }
}
