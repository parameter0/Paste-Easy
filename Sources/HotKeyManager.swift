import Carbon.HIToolbox
import Foundation

@MainActor
final class HotKeyManager {
    private static let signature = OSType(0x504d544c)

    private var hotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?
    private var currentSettings: HotKeySettings?
    private let activationHandler: () -> Void

    init(activationHandler: @escaping () -> Void) {
        self.activationHandler = activationHandler
    }

    func register(settings: HotKeySettings) {
        guard currentSettings != settings || hotKeyRef == nil else {
            return
        }

        unregister()

        installHandlerIfNeeded()

        let eventHotKeyID = EventHotKeyID(signature: Self.signature, id: 1)
        let status = RegisterEventHotKey(
            UInt32(settings.key.keyCode),
            settings.carbonModifiers,
            eventHotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )

        guard status == noErr else {
            NSLog("Failed to register hotkey: \(status)")
            return
        }

        currentSettings = settings
    }

    func unregister() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
        currentSettings = nil
    }

    func stop() {
        unregister()

        if let eventHandlerRef {
            RemoveEventHandler(eventHandlerRef)
            self.eventHandlerRef = nil
        }
    }

    private func installHandlerIfNeeded() {
        guard eventHandlerRef == nil else {
            return
        }

        var eventSpec = EventTypeSpec(eventClass: UInt32(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let userData = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())

        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, _, userData in
                guard let userData else {
                    return noErr
                }

                let manager = Unmanaged<HotKeyManager>.fromOpaque(userData).takeUnretainedValue()
                manager.activationHandler()
                return noErr
            },
            1,
            &eventSpec,
            userData,
            &eventHandlerRef
        )

        if status != noErr {
            NSLog("Failed to install hotkey handler: \(status)")
        }
    }
}
