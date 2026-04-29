import AppKit
import SwiftUI

/// Local NSEvent monitor for keys that SwiftUI's `keyboardShortcut` modifier
/// doesn't reliably catch on macOS — chiefly an unmodified Space.
///
/// The monitor lives as long as the host SwiftUI view; the `Coordinator.deinit`
/// releases the AppKit registration. It's installed once and forwarded through
/// a closure so `updateNSView` stays cheap when the action's captured state
/// changes.
struct KeyboardEventMonitor: NSViewRepresentable {
    /// Return `true` from the closure to consume the event, `false` to let it
    /// propagate (e.g. so a TextEditor still receives space when typing).
    let onKey: (NSEvent) -> Bool

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        context.coordinator.install(onKey: onKey)
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        context.coordinator.onKey = onKey
    }

    final class Coordinator {
        var onKey: ((NSEvent) -> Bool)?
        private var monitor: Any?

        func install(onKey: @escaping (NSEvent) -> Bool) {
            self.onKey = onKey
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let handler = self?.onKey else { return event }
                return handler(event) ? nil : event
            }
        }

        deinit {
            if let monitor {
                NSEvent.removeMonitor(monitor)
            }
        }
    }
}

/// Returns `true` if the current key window's first responder is a text input
/// surface — so callers can avoid hijacking keys while the user is typing.
@MainActor
func currentResponderIsTextEditing() -> Bool {
    guard let responder = NSApp.keyWindow?.firstResponder else { return false }

    if responder is NSTextView { return true }
    if responder is NSText { return true }

    // NSTextField forwards key events to a field editor (an NSTextView) once
    // editing begins, but in some intermediate states the responder is the
    // field itself. Cover that case too.
    if let view = responder as? NSView,
       view is NSTextField || view.enclosingScrollView?.documentView is NSTextView {
        return true
    }

    return false
}
