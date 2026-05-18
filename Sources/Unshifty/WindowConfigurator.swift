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
            window.title = "Unshifty"
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            // Dragging the dark stage should not move the whole app window:
            // the main direct-manipulation gesture is anchor-box resizing.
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
        window.alphaValue = 0.75

        guard coordinator.lastOverlayMode != true else { return }
        coordinator.lastOverlayMode = true

        if window.styleMask.contains(.fullScreen) {
            coordinator.observeOnce(
                name: NSWindow.didExitFullScreenNotification,
                on: window
            ) { [weak window, weak coordinator] in
                guard let window, let coordinator else { return }
                coordinator.shrinkToFloat(window)
            }
            window.toggleFullScreen(nil)
        } else {
            coordinator.shrinkToFloat(window)
        }
    }

    private func applyWindowMode(to window: NSWindow, coordinator: Coordinator) {
        window.level = .normal
        window.hasShadow = true
        window.alphaValue = 1.0
        window.styleMask.insert(.resizable)
        window.collectionBehavior = [
            .fullScreenAllowsTiling,
            .managed
        ]

        let previousOverlayMode = coordinator.lastOverlayMode
        guard coordinator.lastOverlayMode != false else { return }
        coordinator.lastOverlayMode = false

        if previousOverlayMode == true, window.styleMask.contains(.fullScreen) {
            coordinator.observeOnce(
                name: NSWindow.didExitFullScreenNotification,
                on: window
            ) { [weak window, weak coordinator] in
                guard let window, let coordinator else { return }
                coordinator.restoreFromFloat(window)
            }
            window.toggleFullScreen(nil)
            return
        }

        if coordinator.enterInitialFullScreenIfNeeded(window) {
            return
        }

        coordinator.restoreFromFloat(window)
    }

    static func windowFillsScreen(_ window: NSWindow) -> Bool {
        guard let screenFrame = (window.screen ?? NSScreen.main)?.frame else { return false }
        return abs(window.frame.width - screenFrame.width) < 2
            && abs(window.frame.height - screenFrame.height) < 2
    }

    static func centerStandardWindow(_ window: NSWindow) {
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
        var didRequestInitialFullScreen = false
        var preFloatFrame: CGRect?
        private var observers: [NSObjectProtocol] = []

        func shrinkToFloat(_ window: NSWindow) {
            let current = window.frame
            preFloatFrame = current
            let newWidth = current.width * 0.75
            let newHeight = current.height * 0.75
            let newOrigin = CGPoint(x: current.midX - newWidth / 2, y: current.midY - newHeight / 2)
            window.setFrame(CGRect(origin: newOrigin, size: CGSize(width: newWidth, height: newHeight)), display: true, animate: true)
        }

        func restoreFromFloat(_ window: NSWindow) {
            if let saved = preFloatFrame {
                window.setFrame(saved, display: true, animate: true)
                preFloatFrame = nil
            } else if WindowConfigurator.windowFillsScreen(window) {
                WindowConfigurator.centerStandardWindow(window)
            }
        }

        func enterInitialFullScreenIfNeeded(_ window: NSWindow) -> Bool {
            guard !didRequestInitialFullScreen else { return false }
            didRequestInitialFullScreen = true

            guard !window.styleMask.contains(.fullScreen) else { return true }
            if let screen = window.screen ?? NSScreen.main {
                window.setFrame(screen.frame, display: true, animate: false)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak window] in
                guard let window, !window.styleMask.contains(.fullScreen) else { return }
                window.makeKeyAndOrderFront(nil)
                window.toggleFullScreen(nil)
            }
            return true
        }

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
