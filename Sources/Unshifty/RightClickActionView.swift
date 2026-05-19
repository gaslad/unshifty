import AppKit
import SwiftUI

struct RightClickActionView: NSViewRepresentable {
    let action: () -> Void

    func makeNSView(context: Context) -> RightClickMonitorView {
        let view = RightClickMonitorView()
        view.onRightClick = {
            action()
            return true
        }
        return view
    }

    func updateNSView(_ view: RightClickMonitorView, context: Context) {
        view.onRightClick = {
            action()
            return true
        }
    }
}

struct RightClickPopoverView<Content: View>: NSViewRepresentable {
    @Binding var isPresented: Bool
    var horizontalGap: CGFloat = 12
    var preferredSize: CGSize
    @ViewBuilder let content: () -> Content

    func makeCoordinator() -> Coordinator {
        Coordinator(isPresented: $isPresented, preferredSize: preferredSize, content: content)
    }

    func makeNSView(context: Context) -> RightClickMonitorView {
        let view = RightClickMonitorView()
        view.horizontalGap = horizontalGap
        view.preferredSize = preferredSize
        view.onRightClick = { [weak view] in
            guard let view else { return false }
            isPresented = true
            context.coordinator.show(from: view, horizontalGap: horizontalGap)
            return true
        }
        return view
    }

    func updateNSView(_ view: RightClickMonitorView, context: Context) {
        context.coordinator.isPresented = $isPresented
        context.coordinator.preferredSize = preferredSize
        context.coordinator.content = content
        view.horizontalGap = horizontalGap
        view.preferredSize = preferredSize
        view.onRightClick = { [weak view] in
            guard let view else { return false }
            isPresented = true
            context.coordinator.show(from: view, horizontalGap: horizontalGap)
            return true
        }

        if isPresented, let window = view.window, window.isVisible {
            context.coordinator.show(from: view, horizontalGap: horizontalGap)
        } else if !isPresented {
            context.coordinator.close()
        }
    }

    final class Coordinator: NSObject, NSPopoverDelegate {
        var isPresented: Binding<Bool>
        var preferredSize: CGSize
        var content: () -> Content
        private var popover: NSPopover?

        init(
            isPresented: Binding<Bool>,
            preferredSize: CGSize,
            @ViewBuilder content: @escaping () -> Content
        ) {
            self.isPresented = isPresented
            self.preferredSize = preferredSize
            self.content = content
        }

        func show(from view: NSView, horizontalGap: CGFloat) {
            if let popover, popover.isShown {
                popover.contentViewController = NSHostingController(rootView: content())
                popover.contentSize = preferredSize
                return
            }

            let popover = NSPopover()
            popover.behavior = .transient
            popover.animates = true
            popover.contentSize = preferredSize
            popover.contentViewController = NSHostingController(rootView: content())
            popover.delegate = self
            self.popover = popover

            let edge = preferredEdge(for: view, horizontalGap: horizontalGap)
            let positioningRect = positioningRect(
                in: view.bounds,
                edge: edge,
                horizontalGap: horizontalGap
            )
            popover.show(relativeTo: positioningRect, of: view, preferredEdge: edge)
        }

        func close() {
            popover?.performClose(nil)
        }

        func popoverDidClose(_ notification: Notification) {
            isPresented.wrappedValue = false
            popover = nil
        }

        private func preferredEdge(for view: NSView, horizontalGap: CGFloat) -> NSRectEdge {
            guard let window = view.window else { return .maxX }
            let localRect = view.convert(view.bounds, to: nil)
            let screenRect = window.convertToScreen(localRect)
            let visibleFrame = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame
            guard let visibleFrame else { return .maxX }

            let requiredWidth = preferredSize.width + horizontalGap + 8
            let rightSpace = visibleFrame.maxX - screenRect.maxX
            if rightSpace >= requiredWidth {
                return .maxX
            }

            let leftSpace = screenRect.minX - visibleFrame.minX
            if leftSpace >= requiredWidth {
                return .minX
            }

            return rightSpace >= leftSpace ? .maxX : .minX
        }

        private func positioningRect(
            in bounds: CGRect,
            edge: NSRectEdge,
            horizontalGap: CGFloat
        ) -> CGRect {
            let x: CGFloat = edge == .maxX
                ? bounds.maxX + horizontalGap
                : bounds.minX - horizontalGap
            return CGRect(x: x, y: bounds.midY, width: 1, height: 1)
        }
    }
}

final class RightClickMonitorView: NSView {
    var horizontalGap: CGFloat = 12
    var preferredSize: CGSize = .zero
    var onRightClick: (() -> Bool)?
    private var eventMonitor: Any?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil {
            removeMonitor()
        } else {
            installMonitorIfNeeded()
        }
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    deinit {
        removeMonitor()
    }

    private func installMonitorIfNeeded() {
        guard eventMonitor == nil else { return }
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.rightMouseDown, .otherMouseDown]) { [weak self] event in
            guard let self,
                  self.shouldHandle(event),
                  self.onRightClick?() == true else {
                return event
            }
            return nil
        }
    }

    private func removeMonitor() {
        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
            self.eventMonitor = nil
        }
    }

    private func shouldHandle(_ event: NSEvent) -> Bool {
        guard let window,
              event.window === window,
              event.type == .rightMouseDown || (event.type == .otherMouseDown && event.buttonNumber == 2),
              !isHidden,
              alphaValue > 0.01 else {
            return false
        }

        let localPoint = convert(event.locationInWindow, from: nil)
        let forgivingBounds = bounds.insetBy(dx: -2, dy: -2)

        return forgivingBounds.contains(localPoint)
    }
}

enum AppWindowActions {
    static func openSettings() {
        NSApp.activate(ignoringOtherApps: true)

        let showSettings = Selector(("showSettingsWindow:"))
        if NSApp.sendAction(showSettings, to: nil, from: nil) {
            return
        }

        let showPreferences = Selector(("showPreferencesWindow:"))
        NSApp.sendAction(showPreferences, to: nil, from: nil)
    }
}
