import AppKit

let delegate = AppDelegate()
let application = NSApplication.shared
application.setActivationPolicy(.accessory)
application.delegate = delegate

withExtendedLifetime(delegate) {
    application.run()
}
