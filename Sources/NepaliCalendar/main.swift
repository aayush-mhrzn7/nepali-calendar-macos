import AppKit
import SwiftUI

private final class CalendarPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var panel: NSPanel!
    private var hosting: NSHostingView<CalendarView>!
    private var clickMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.action = #selector(toggle)
        statusItem.button?.target = self
        updateTitle()

        hosting = NSHostingView(rootView: CalendarView())
        let effect = NSVisualEffectView(frame: NSRect(origin: .zero, size: hosting.fittingSize))
        effect.material = .popover
        effect.state = .active
        effect.blendingMode = .behindWindow
        effect.wantsLayer = true
        effect.layer?.cornerRadius = 12
        effect.layer?.masksToBounds = true
        effect.layer?.borderWidth = 0.5
        effect.layer?.borderColor = NSColor.separatorColor.cgColor
        hosting.frame = effect.bounds
        hosting.autoresizingMask = [.width, .height]
        effect.addSubview(hosting)

        panel = CalendarPanel(contentRect: effect.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.contentView = effect
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .popUpMenu
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false

        NotificationCenter.default.addObserver(forName: .panelNeedsResize, object: nil, queue: .main) { [weak self] _ in
            self?.resizeKeepingTop()
        }

        Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in self?.updateTitle() }
    }

    private func updateTitle() {
        let t = BSCalendar.today()
        statusItem.button?.title = "\(BSCalendar.nepaliDigits(t.day)) \(BSCalendar.monthNames[t.month - 1])"
    }

    @objc private func toggle() {
        if panel.isVisible { close(); return }
        guard let buttonWindow = statusItem.button?.window else { return }
        NotificationCenter.default.post(name: .panelWillShow, object: nil)

        let size = hosting.fittingSize
        let bf = buttonWindow.frame
        let vf = (buttonWindow.screen ?? NSScreen.main!).visibleFrame
        let margin: CGFloat = 8
        // Center under the status item, then clamp so it never leaves the screen.
        var x = bf.midX - size.width / 2
        x = min(max(x, vf.minX + margin), vf.maxX - size.width - margin)
        let y = bf.minY - size.height - 4
        panel.setFrame(NSRect(x: x, y: y, width: size.width, height: size.height), display: true)
        panel.orderFrontRegardless()
        panel.makeKey()
        // Close on any click outside the app (status item clicks are handled by toggle).
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.close()
        }
    }

    /// Month length changes the row count; resize the panel and keep its top edge fixed.
    private func resizeKeepingTop() {
        guard panel.isVisible else { return }
        let size = hosting.fittingSize
        var f = panel.frame
        f.origin.y += f.height - size.height
        f.size = size
        panel.setFrame(f, display: true)
    }

    private func close() {
        panel.orderOut(nil)
        if let m = clickMonitor { NSEvent.removeMonitor(m); clickMonitor = nil }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
