import AppKit
import SwiftUI

/// Local NSEvent monitor for scroll-wheel events. SwiftUI on macOS doesn't
/// expose a stable scroll-wheel hook, so we read raw NSEvents the same way
/// KeyboardEventMonitor does for unmodified keys.
struct ScrollWheelMonitor: NSViewRepresentable {
    /// Return `true` to consume the event (cancel default scrolling), `false`
    /// to let it propagate so other surfaces (e.g. ScrollView) keep working.
    let onScroll: (NSEvent) -> Bool

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        context.coordinator.install(onScroll: onScroll)
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        context.coordinator.onScroll = onScroll
    }

    final class Coordinator {
        var onScroll: ((NSEvent) -> Bool)?
        private var monitor: Any?

        func install(onScroll: @escaping (NSEvent) -> Bool) {
            self.onScroll = onScroll
            monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
                guard let handler = self?.onScroll else { return event }
                return handler(event) ? nil : event
            }
        }

        deinit {
            if let monitor { NSEvent.removeMonitor(monitor) }
        }
    }
}
