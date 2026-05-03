import Foundation
import GameController

/// Bluetooth/USB game-controller and presenter-remote support via the
/// GameController framework.
///
/// Most off-the-shelf presenter remotes (Logitech R400, Kensington Wireless
/// Presenter) and many USB foot pedals (Olympus RS-31H) emulate a USB keyboard
/// and trigger our existing keyboard shortcuts without any extra code. This
/// manager covers the remaining cases — MFi-certified Bluetooth controllers
/// (Xbox Wireless, DualShock, DualSense) and HID gamepads that do NOT emulate
/// keyboards.
///
/// Mapping: A button → play/pause, B button → reset, D-pad up/down → nudge.
@MainActor
final class RemoteControlManager: ObservableObject {
    @Published var enabled: Bool {
        didSet {
            guard oldValue != enabled else { return }
            Persistence.write(enabled, forKey: Self.enabledKey)
            if enabled { start() } else { stop() }
        }
    }
    @Published private(set) var connectedControllerName: String?

    var onPlayPause: () -> Void = {}
    var onReset: () -> Void = {}
    var onNudgeForward: () -> Void = {}
    var onNudgeBack: () -> Void = {}

    private var observers: [NSObjectProtocol] = []

    private static let enabledKey = "remoteControl.enabled"

    init() {
        self.enabled = Persistence.read(Self.enabledKey, default: false)
    }

    /// Honors a previously-saved enabled state once the App has wired callbacks.
    func restoreIfEnabled() {
        if enabled, observers.isEmpty {
            start()
        }
    }

    deinit {
        for token in observers {
            NotificationCenter.default.removeObserver(token)
        }
    }

    private func start() {
        let center = NotificationCenter.default

        let connect = center.addObserver(
            forName: .GCControllerDidConnect,
            object: nil,
            queue: .main
        ) { [weak self] note in
            guard let self, let controller = note.object as? GCController else { return }
            MainActor.assumeIsolated {
                self.bind(controller)
            }
        }

        let disconnect = center.addObserver(
            forName: .GCControllerDidDisconnect,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            MainActor.assumeIsolated {
                if GCController.controllers().isEmpty {
                    self.connectedControllerName = nil
                }
            }
        }

        observers = [connect, disconnect]

        for controller in GCController.controllers() {
            bind(controller)
        }
    }

    private func stop() {
        for token in observers {
            NotificationCenter.default.removeObserver(token)
        }
        observers.removeAll()

        for controller in GCController.controllers() {
            unbind(controller)
        }

        connectedControllerName = nil
    }

    private func bind(_ controller: GCController) {
        connectedControllerName = controller.vendorName ?? "Controller"

        guard let pad = controller.extendedGamepad else {
            return
        }

        pad.buttonA.pressedChangedHandler = { [weak self] _, _, pressed in
            guard pressed else { return }
            Task { @MainActor in self?.onPlayPause() }
        }

        pad.buttonB.pressedChangedHandler = { [weak self] _, _, pressed in
            guard pressed else { return }
            Task { @MainActor in self?.onReset() }
        }

        pad.dpad.up.pressedChangedHandler = { [weak self] _, _, pressed in
            guard pressed else { return }
            Task { @MainActor in self?.onNudgeBack() }
        }

        pad.dpad.down.pressedChangedHandler = { [weak self] _, _, pressed in
            guard pressed else { return }
            Task { @MainActor in self?.onNudgeForward() }
        }
    }

    private func unbind(_ controller: GCController) {
        guard let pad = controller.extendedGamepad else { return }
        pad.buttonA.pressedChangedHandler = nil
        pad.buttonB.pressedChangedHandler = nil
        pad.dpad.up.pressedChangedHandler = nil
        pad.dpad.down.pressedChangedHandler = nil
    }
}
