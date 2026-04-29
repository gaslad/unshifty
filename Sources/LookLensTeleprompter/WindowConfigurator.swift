import AppKit
import SwiftUI

struct WindowConfigurator: NSViewRepresentable {
    let overlayMode: Bool
    let clickThrough: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> NSView {
        let view = NSView(frame: .zero)

        DispatchQueue.main.async {
            applyConfiguration(window: view.window, coordinator: context.coordinator)
        }

        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        DispatchQueue.main.async {
            applyConfiguration(window: view.window, coordinator: context.coordinator)
        }
    }

    private func applyConfiguration(window: NSWindow?, coordinator: Coordinator) {
        guard let window else { return }

        if !coordinator.didApplyChrome {
            window.title = "LookLens Teleprompter"
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            // Dragging the dark stage should not move the whole app window:
            // the main direct-manipulation gesture is lens-box resizing.
            window.isMovableByWindowBackground = false
            window.isOpaque = false
            window.backgroundColor = .clear
            coordinator.didApplyChrome = true
        }

        if overlayMode {
            applyOverlayMode(to: window, coordinator: coordinator)
        } else {
            applyWindowMode(to: window, coordinator: coordinator)
        }

        window.ignoresMouseEvents = clickThrough
    }

    private func applyOverlayMode(to window: NSWindow, coordinator: Coordinator) {
        window.level = .floating
        window.hasShadow = false
        window.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .ignoresCycle,
            .stationary
        ]

        guard coordinator.lastOverlayMode != true else {
            Self.fitWindowToScreen(window)
            return
        }

        coordinator.lastOverlayMode = true

        if window.styleMask.contains(.fullScreen) {
            coordinator.observeOnce(
                name: NSWindow.didExitFullScreenNotification,
                on: window
            ) { [weak window] in
                guard let window else { return }
                Self.fitWindowToScreen(window)
            }
            window.toggleFullScreen(nil)
        } else {
            Self.fitWindowToScreen(window)
        }
    }

    private func applyWindowMode(to window: NSWindow, coordinator: Coordinator) {
        window.level = .normal
        window.hasShadow = true
        window.styleMask.insert(.resizable)
        window.collectionBehavior = [
            .fullScreenAllowsTiling,
            .managed
        ]

        guard coordinator.lastOverlayMode != false else {
            return
        }

        coordinator.lastOverlayMode = false

        if window.styleMask.contains(.fullScreen) {
            coordinator.observeOnce(
                name: NSWindow.didExitFullScreenNotification,
                on: window
            ) { [weak window] in
                guard let window else { return }
                Self.centerStandardWindow(window)
            }
            window.toggleFullScreen(nil)
            return
        }

        if Self.windowFillsScreen(window) {
            Self.centerStandardWindow(window)
        }
    }

    private static func fitWindowToScreen(_ window: NSWindow) {
        let screen = window.screen ?? NSScreen.main
        guard let frame = screen?.frame else { return }
        window.setFrame(frame, display: true, animate: false)
    }

    private static func windowFillsScreen(_ window: NSWindow) -> Bool {
        guard let screenFrame = (window.screen ?? NSScreen.main)?.frame else { return false }
        return abs(window.frame.width - screenFrame.width) < 2
            && abs(window.frame.height - screenFrame.height) < 2
    }

    private static func centerStandardWindow(_ window: NSWindow) {
        guard let visibleFrame = (window.screen ?? NSScreen.main)?.visibleFrame else { return }

        let width = min(max(1100, window.minSize.width), visibleFrame.width * 0.9)
        let height = min(max(720, window.minSize.height), visibleFrame.height * 0.85)
        let origin = CGPoint(
            x: visibleFrame.midX - width / 2,
            y: visibleFrame.midY - height / 2
        )

        window.setFrame(CGRect(origin: origin, size: CGSize(width: width, height: height)), display: true, animate: false)
    }

    final class Coordinator {
        var lastOverlayMode: Bool?
        var didApplyChrome = false
        private var observers: [NSObjectProtocol] = []

        func observeOnce(name: Notification.Name, on object: NSWindow, action: @escaping () -> Void) {
            let holder = NotificationTokenHolder()
            holder.token = NotificationCenter.default.addObserver(
                forName: name,
                object: object,
                queue: .main
            ) { [weak self] _ in
                action()
                guard let self, let token = holder.token else { return }
                NotificationCenter.default.removeObserver(token)
                self.observers.removeAll { ($0 as AnyObject) === (token as AnyObject) }
            }
            if let token = holder.token { observers.append(token) }
        }

        deinit {
            for observer in observers {
                NotificationCenter.default.removeObserver(observer)
            }
        }
    }
}
