import AppKit
import SwiftUI

@main
struct EthernetBarApp: App {
    @StateObject private var monitor = NetworkMonitor()
    @StateObject private var localization = LocalizationManager()

    var body: some Scene {
        MenuBarExtra {
            ContentView(monitor: monitor, localization: localization)
                .environment(\.locale, localization.language.locale)
        } label: {
            menuBarIcon
                .accessibilityLabel(
                    "\(localization.text("ethernet")): \(monitor.connectionState.title(using: localization))"
                )
        }
        .menuBarExtraStyle(.window)
    }

    @ViewBuilder
    private var menuBarIcon: some View {
        switch monitor.connectionState {
        case .connected:
            Image(nsImage: ConnectedEthernetIcon.image)
        case .disconnected:
            Image(nsImage: DisconnectedEthernetIcon.image)
        case .unavailable:
            Image(systemName: "questionmark.circle")
        }
    }
}

/// Fixed-size AppKit template image for the macOS status bar. A Canvas view is
/// unsuitable here because MenuBarExtra can propose a zero/partial label width.
private enum ConnectedEthernetIcon {
    static let image: NSImage = {
        let size = NSSize(width: 22, height: 16)
        let image = NSImage(size: size, flipped: false) { _ in
            NSColor.black.setStroke()
            NSColor.black.setFill()

            let brackets = NSBezierPath()
            brackets.lineWidth = 2
            brackets.lineCapStyle = .round
            brackets.lineJoinStyle = .round
            brackets.move(to: NSPoint(x: 5, y: 13))
            brackets.line(to: NSPoint(x: 1.5, y: 8))
            brackets.line(to: NSPoint(x: 5, y: 3))
            brackets.move(to: NSPoint(x: 17, y: 13))
            brackets.line(to: NSPoint(x: 20.5, y: 8))
            brackets.line(to: NSPoint(x: 17, y: 3))
            brackets.stroke()

            for x in [8.0, 11.0, 14.0] {
                NSBezierPath(ovalIn: NSRect(x: x - 0.9, y: 7.1, width: 1.8, height: 1.8)).fill()
            }
            return true
        }
        image.isTemplate = true
        return image
    }()
}

/// Disconnected variant of the Ethernet mark: `<·/·>`.
private enum DisconnectedEthernetIcon {
    static let image: NSImage = {
        let size = NSSize(width: 22, height: 16)
        let image = NSImage(size: size, flipped: false) { _ in
            NSColor.black.setStroke()
            NSColor.black.setFill()

            let brackets = NSBezierPath()
            brackets.lineWidth = 2
            brackets.lineCapStyle = .round
            brackets.lineJoinStyle = .round
            brackets.move(to: NSPoint(x: 5, y: 13))
            brackets.line(to: NSPoint(x: 1.5, y: 8))
            brackets.line(to: NSPoint(x: 5, y: 3))
            brackets.move(to: NSPoint(x: 17, y: 13))
            brackets.line(to: NSPoint(x: 20.5, y: 8))
            brackets.line(to: NSPoint(x: 17, y: 3))
            brackets.stroke()

            NSBezierPath(ovalIn: NSRect(x: 7.1, y: 7.1, width: 1.8, height: 1.8)).fill()
            NSBezierPath(ovalIn: NSRect(x: 13.1, y: 7.1, width: 1.8, height: 1.8)).fill()

            let slash = NSBezierPath()
            slash.lineWidth = 1.8
            slash.lineCapStyle = .round
            slash.move(to: NSPoint(x: 9.8, y: 4.5))
            slash.line(to: NSPoint(x: 12.2, y: 11.5))
            slash.stroke()
            return true
        }
        image.isTemplate = true
        return image
    }()
}
