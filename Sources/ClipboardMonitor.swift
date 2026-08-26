import AppKit
import Foundation

@MainActor
final class ClipboardMonitor {
    private let pasteboard = NSPasteboard.general
    private var timer: DispatchSourceTimer?
    private var lastChangeCount: Int = NSPasteboard.general.changeCount
    private let interval: DispatchTimeInterval
    private let leeway: DispatchTimeInterval
    private let onChange: (ClipboardContent) -> Void

    init(
        interval: DispatchTimeInterval = .milliseconds(800),
        leeway: DispatchTimeInterval = .milliseconds(200),
        onChange: @escaping (ClipboardContent) -> Void
    ) {
        self.interval = interval
        self.leeway = leeway
        self.onChange = onChange
    }

    func start() {
        stop()

        lastChangeCount = pasteboard.changeCount
        let source = DispatchSource.makeTimerSource(queue: .main)
        source.schedule(deadline: .now() + interval, repeating: interval, leeway: leeway)
        source.setEventHandler { [weak self] in
            self?.poll()
        }
        source.resume()
        timer = source
    }

    func stop() {
        timer?.cancel()
        timer = nil
    }

    private func poll() {
        let currentChangeCount = pasteboard.changeCount
        guard currentChangeCount != lastChangeCount else {
            return
        }

        lastChangeCount = currentChangeCount

        if let imageData = imageDataOnPasteboard() {
            onChange(.image(imageData))
            return
        }

        if let text = pasteboard.string(forType: .string) {
            onChange(.text(text))
        }
    }

    private func imageDataOnPasteboard() -> Data? {
        if let pngData = pasteboard.data(forType: .png) {
            return pngData
        }

        guard let tiffData = pasteboard.data(forType: .tiff),
              let bitmap = NSBitmapImageRep(data: tiffData) else {
            return nil
        }

        return bitmap.representation(using: .png, properties: [:])
    }
}
