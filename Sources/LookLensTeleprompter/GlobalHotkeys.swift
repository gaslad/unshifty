import AppKit
import Carbon.HIToolbox

/// System-wide hotkeys via the Carbon `RegisterEventHotKey` API. These fire even
/// when LookLens is not the focused app — essential for live takes where the
/// presenter has another window on top (a chat, a doc, a recording app).
///
/// The Carbon hotkey API does NOT require Accessibility permissions. We only
/// listen for `kEventClassKeyboard` events delivered to our application's event
/// target, so the OS routes them without the app being focused.
@MainActor
final class GlobalHotkeyManager: ObservableObject {
    @Published var enabled: Bool {
        didSet {
            guard oldValue != enabled else { return }
            Persistence.write(enabled, forKey: Self.enabledKey)
            if enabled { register() } else { unregister() }
        }
    }

    var onPlayPause: (() -> Void)?
    var onReset: (() -> Void)?

    private var playPauseRef: EventHotKeyRef?
    private var resetRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?
    private var didInstallHandler = false

    private static let signature: OSType = 0x4C4C544D // 'LLTM'
    private static let playPauseID: UInt32 = 1
    private static let resetID: UInt32 = 2
    private static let enabledKey = "globalHotkeys.enabled"

    init() {
        // Load from UserDefaults but defer registration: callers wire onPlayPause /
        // onReset via .onAppear *after* init, so registering immediately would
        // hot-key-press into nil callbacks. Instead, expose `restoreIfEnabled()`
        // which the App calls once callbacks are connected.
        self.enabled = Persistence.read(Self.enabledKey, default: false)
    }

    /// After the App has wired `onPlayPause` / `onReset`, call this once to
    /// honor a previously-saved enabled state without re-triggering side effects
    /// in `init`.
    func restoreIfEnabled() {
        if enabled, !didInstallHandler {
            register()
        }
    }

    deinit {
        // Direct C-API teardown; safe to call from deinit (no Swift main-actor
        // hops required, the Carbon refs are unmanaged).
        if let playPauseRef { UnregisterEventHotKey(playPauseRef) }
        if let resetRef { UnregisterEventHotKey(resetRef) }
        if let eventHandler { RemoveEventHandler(eventHandler) }
    }

    private func register() {
        if !didInstallHandler {
            installHandler()
        }

        // Cmd+Option+Space → toggle play/pause
        let playPauseHotkey = EventHotKeyID(signature: Self.signature, id: Self.playPauseID)
        RegisterEventHotKey(
            UInt32(kVK_Space),
            UInt32(cmdKey | optionKey),
            playPauseHotkey,
            GetApplicationEventTarget(),
            0,
            &playPauseRef
        )

        // Cmd+Option+R → reset scroll
        let resetHotkey = EventHotKeyID(signature: Self.signature, id: Self.resetID)
        RegisterEventHotKey(
            UInt32(kVK_ANSI_R),
            UInt32(cmdKey | optionKey),
            resetHotkey,
            GetApplicationEventTarget(),
            0,
            &resetRef
        )
    }

    private func unregister() {
        if let ref = playPauseRef {
            UnregisterEventHotKey(ref)
            playPauseRef = nil
        }
        if let ref = resetRef {
            UnregisterEventHotKey(ref)
            resetRef = nil
        }
    }

    private func installHandler() {
        var spec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let context = Unmanaged.passUnretained(self).toOpaque()

        let handlerProc: EventHandlerUPP = { _, eventRef, userData in
            guard let eventRef, let userData else { return noErr }

            var hotkeyID = EventHotKeyID()
            let status = GetEventParameter(
                eventRef,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotkeyID
            )
            guard status == noErr else { return noErr }

            let manager = Unmanaged<GlobalHotkeyManager>.fromOpaque(userData).takeUnretainedValue()
            let id = hotkeyID.id

            // Carbon delivers hotkey events on the main thread, but hop through
            // a main-actor task so the published callbacks compose with other
            // SwiftUI mutations safely.
            Task { @MainActor in
                switch id {
                case GlobalHotkeyManager.playPauseID:
                    manager.onPlayPause?()
                case GlobalHotkeyManager.resetID:
                    manager.onReset?()
                default:
                    break
                }
            }

            return noErr
        }

        let installStatus = InstallEventHandler(
            GetApplicationEventTarget(),
            handlerProc,
            1,
            &spec,
            context,
            &eventHandler
        )

        didInstallHandler = (installStatus == noErr)
    }
}
