import AppKit
import SwiftUI

/// The menu bar icon: a rounded tile, like a tiny app icon, with the app icon's grin (eyes and
/// mouth) cut out. Drawn in code as a template image, so it's sharp at any scale and macOS tints it for
/// light and dark menu bars. The proportions follow the face in scripts/make-icon.swift.
enum MenuBarIcon {
    static let active = make(alpha: 1)
    /// Dimmed, for when moj is turned off or can't see typing yet.
    static let inactive = make(alpha: 0.35)

    private static func make(alpha: CGFloat) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            // r sizes the face the features come from; the tile itself is 15pt with 3.5pt corners.
            let r: CGFloat = 8.2, cx: CGFloat = 9, cy: CGFloat = 9
            let path = NSBezierPath()
            path.windingRule = .evenOdd
            path.appendRoundedRect(NSRect(x: 1.5, y: 1.5, width: 15, height: 15), xRadius: 3.5, yRadius: 3.5)

            // Eyes: tall ovals.
            let eyeWidth = r * 0.27, eyeHeight = r * 0.40, eyeY = cy - r * 0.36
            for x in [cx - r * 0.335, cx + r * 0.335] {
                path.appendOval(in: NSRect(x: x - eyeWidth / 2, y: eyeY - eyeHeight / 2,
                                           width: eyeWidth, height: eyeHeight))
            }

            // Grin: flat across the top, rounded below.
            let top = cy + r * 0.11, bottom = cy + r * 0.71, half = r * 0.57
            let bend = top + 0.58 * (bottom - top)
            path.move(to: NSPoint(x: cx - half, y: top))
            path.line(to: NSPoint(x: cx + half, y: top))
            path.curve(to: NSPoint(x: cx, y: bottom),
                       controlPoint1: NSPoint(x: cx + half, y: bend),
                       controlPoint2: NSPoint(x: cx + half * 0.58, y: bottom))
            path.curve(to: NSPoint(x: cx - half, y: top),
                       controlPoint1: NSPoint(x: cx - half * 0.58, y: bottom),
                       controlPoint2: NSPoint(x: cx - half, y: bend))
            path.close()

            NSColor.black.withAlphaComponent(alpha).setFill()
            path.fill()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "moj"
        return image
    }
}

/// The menu bar label, dimmed while moj is off or waiting for Accessibility access.
struct MenuBarLabel: View {
    @ObservedObject var appState: AppState
    @AppStorage(PrefKey.enabled) private var enabled = true

    var body: some View {
        Image(nsImage: enabled && appState.tapRunning ? MenuBarIcon.active : MenuBarIcon.inactive)
    }
}
