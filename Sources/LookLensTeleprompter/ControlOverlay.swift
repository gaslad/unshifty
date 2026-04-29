import SwiftUI

struct ControlOverlay: View {
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var lens: LensSettings
    @EnvironmentObject private var globalHotkeys: GlobalHotkeyManager
    @EnvironmentObject private var menuBar: MenuBarController
    @EnvironmentObject private var remote: RemoteControlManager
    @Environment(\.openWindow) private var openWindow
    let maxLensSize: CGSize
    let maxPanelHeight: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            playbackRow

            scriptChip

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    SettingsSection(
                        title: "Display",
                        icon: "paintbrush.pointed",
                        storageKey: "settings.section.display.expanded",
                        defaultExpanded: true
                    ) {
                        displaySection
                    }

                    SettingsSection(
                        title: "Window",
                        icon: "macwindow",
                        storageKey: "settings.section.window.expanded"
                    ) {
                        windowSection
                    }

                    SettingsSection(
                        title: "Mirror & HUD",
                        icon: "arrow.left.and.right.righttriangle.left.righttriangle.right",
                        storageKey: "settings.section.mirror.expanded"
                    ) {
                        mirrorSection
                    }

                    SettingsSection(
                        title: "System",
                        icon: "gearshape",
                        storageKey: "settings.section.system.expanded"
                    ) {
                        systemSection
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollIndicators(.visible)
        }
        .padding(14)
        .frame(width: 320)
        .frame(maxHeight: maxPanelHeight, alignment: .top)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(.primary.opacity(0.15), lineWidth: 1)
        }
    }

    // MARK: - Playback row

    private var playbackRow: some View {
        HStack(spacing: 8) {
            Button {
                playback.togglePlayback()
            } label: {
                Label(playback.isPlaying ? "Pause" : "Play", systemImage: playback.isPlaying ? "pause.fill" : "play.fill")
            }

            Button {
                playback.resetScroll()
            } label: {
                Label("Reset", systemImage: "backward.end.fill")
            }

            Spacer()

            Button {
                library.requestEditorOpenForSelectedScript()
                openWindow(id: "script-editor")
            } label: {
                Image(systemName: "text.book.closed")
            }
            .help("Scripts (⌘E)")

            Button {
                lens.controlsVisible = false
            } label: {
                Image(systemName: "eye.slash")
            }
            .help("Hide controls")
        }
    }

    // MARK: - Script chip

    private var scriptChip: some View {
        Menu {
            if library.scripts.isEmpty {
                Text("No scripts yet")
            } else {
                ForEach(library.scripts.prefix(8)) { script in
                    Button {
                        library.selectScript(script.id)
                    } label: {
                        if script.id == library.selectedScriptID {
                            Label(script.title, systemImage: "checkmark")
                        } else {
                            Text(script.title)
                        }
                    }
                }
                if library.scripts.count > 8 {
                    Divider()
                    Text("\(library.scripts.count - 8) more in Scripts…")
                }
            }

            Divider()

            Button("New Script") {
                library.createScript()
            }
            Button("Open Scripts…") {
                library.requestEditorOpenForSelectedScript()
                openWindow(id: "script-editor")
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "text.book.closed")
                    .foregroundStyle(.secondary)

                Text(library.selectedScriptID == nil ? "Choose a script…" : library.scriptTitle)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundStyle(.primary)

                Spacer(minLength: 4)

                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .contentShape(Rectangle())
        }
        .menuStyle(.borderlessButton)
        .help("Switch active script")
    }

    // MARK: - Display section

    @ViewBuilder
    private var displaySection: some View {
        HoverRevealRow(
            icon: "speedometer",
            accessibilityLabel: "Speed",
            value: "\(Int(playback.speed)) pt/s · ~\(estimatedWPM) wpm",
            onDecrement: { playback.adjustSpeed(by: -8) },
            onIncrement: { playback.adjustSpeed(by: 8) }
        ) {
            Slider(value: speedBinding, in: 0...220, step: 1)
        }

        HoverRevealRow(
            icon: "textformat.size",
            accessibilityLabel: "Font Size",
            value: "\(Int(appearance.fontSize))",
            onDecrement: { appearance.adjustFontSize(by: -3) },
            onIncrement: { appearance.adjustFontSize(by: 3) }
        ) {
            Slider(value: $appearance.fontSize, in: 18...120, step: 1)
        }

        HStack(spacing: 8) {
            Image(systemName: "character.book.closed")
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.secondary)
                .frame(width: 22, alignment: .center)
                .help("Font")
                .accessibilityLabel("Font")

            Picker("Font", selection: $appearance.fontDesign) {
                ForEach(PromptFontDesign.allCases) { fontDesign in
                    Text(fontDesign.rawValue).tag(fontDesign)
                }
            }
            .labelsHidden()
        }

        HStack(spacing: 8) {
            Image(systemName: "bold")
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.secondary)
                .frame(width: 22, alignment: .center)
                .help("Weight")
                .accessibilityLabel("Weight")

            Picker("Weight", selection: $appearance.fontWeight) {
                ForEach(PromptFontWeight.allCases) { fontWeight in
                    Text(fontWeight.rawValue).tag(fontWeight)
                }
            }
            .labelsHidden()
        }

        Text("AaBb 0123 The quick fox")
            .font(.system(size: 22, weight: appearance.fontWeight.weight, design: appearance.fontDesign.design))
            .foregroundStyle(appearance.textColor)
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, alignment: appearance.textAlignment.frameAlignment)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                appearance.backgroundColor.opacity(appearance.backgroundOpacity),
                in: RoundedRectangle(cornerRadius: 6, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(.primary.opacity(0.10), lineWidth: 1)
            )
            .accessibilityLabel("Font preview")

        HStack(spacing: 8) {
            Image(systemName: "text.aligncenter")
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.secondary)
                .frame(width: 22, alignment: .center)
                .help("Alignment")
                .accessibilityLabel("Alignment")

            Picker("Alignment", selection: $appearance.textAlignment) {
                ForEach(PromptTextAlignment.allCases) { alignment in
                    Text(alignment.rawValue).tag(alignment)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }

        HStack(spacing: 12) {
            ColorPicker("", selection: $appearance.backgroundColor, supportsOpacity: false)
                .labelsHidden()
                .help("Background color")
                .accessibilityLabel("Background color")

            Text("Background")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)

            Spacer()

            ColorPicker("", selection: $appearance.textColor, supportsOpacity: false)
                .labelsHidden()
                .help("Text color")
                .accessibilityLabel("Text color")

            Text("Text")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
        }

        HoverRevealRow(
            icon: "circle.lefthalf.filled",
            accessibilityLabel: "Background Opacity",
            value: "\(Int(appearance.backgroundOpacity * 100))%"
        ) {
            Slider(value: $appearance.backgroundOpacity, in: 0...1, step: 0.01)
        }

        HoverRevealToggle(
            icon: "square.dashed",
            label: "Edge Fade",
            isOn: $appearance.fadeEnabled,
            help: "Soft fade at the top and bottom of the lens so text glides in instead of popping."
        )

        if appearance.fadeEnabled {
            HoverRevealRow(
                icon: "arrow.down.to.line.compact",
                accessibilityLabel: "Top Fade",
                value: "\(Int(appearance.topFadeDepth * 100))%"
            ) {
                Slider(value: $appearance.topFadeDepth, in: 0...0.9, step: 0.01)
            }

            HoverRevealRow(
                icon: "arrow.up.to.line.compact",
                accessibilityLabel: "Bottom Fade",
                value: "\(Int(appearance.bottomFadeDepth * 100))%"
            ) {
                Slider(value: $appearance.bottomFadeDepth, in: 0...0.9, step: 0.01)
            }
        }
    }

    // MARK: - Window section

    @ViewBuilder
    private var windowSection: some View {
        HoverRevealRow(
            icon: "arrow.left.and.right",
            accessibilityLabel: "Box Width",
            value: "\(Int(min(lens.lensWidth, Double(maxLensSize.width))))"
        ) {
            Slider(value: lensWidthBinding, in: 220...max(220, Double(maxLensSize.width)), step: 5)
        }

        HoverRevealRow(
            icon: "arrow.up.and.down",
            accessibilityLabel: "Box Height",
            value: "\(Int(min(lens.lensHeight, Double(maxLensSize.height))))"
        ) {
            Slider(value: lensHeightBinding, in: 100...max(100, Double(maxLensSize.height)), step: 5)
        }

        HoverRevealToggle(
            icon: "square.stack.3d.up",
            label: "Float Above Other Apps",
            isOn: $lens.overlayMode,
            help: "Turns the prompter into a translucent full-screen window that stays above your other apps. Use this to read copy over a video call, recording app, or any other window."
        )

        HoverRevealToggle(
            icon: lens.lensLocked ? "lock" : "lock.open",
            label: "Lock Lens Box",
            isOn: $lens.lensLocked,
            help: "Disables resize handles so the lens can't move during a take."
        )
    }

    // MARK: - Mirror & HUD section

    @ViewBuilder
    private var mirrorSection: some View {
        HoverRevealToggle(
            icon: "arrow.left.and.right.righttriangle.left.righttriangle.right",
            label: "Mirror Horizontal",
            isOn: $lens.mirrorHorizontal,
            help: "Horizontal flip — for beamsplitter teleprompter rigs."
        )

        HoverRevealToggle(
            icon: "arrow.up.and.down.righttriangle.up.righttriangle.down",
            label: "Mirror Vertical",
            isOn: $lens.mirrorVertical,
            help: "Vertical flip — for overhead reflector setups."
        )

        HoverRevealToggle(
            icon: "chart.bar.horizontal.page",
            label: "Progress Circle",
            isOn: $appearance.hudEnabled,
            help: "Show the circular red dot and trail around the lens while the script advances."
        )

        HoverRevealToggle(
            icon: "chart.bar.horizontal.page",
            label: "Progress Bar",
            isOn: $appearance.progressBarEnabled,
            help: "Show a flat red progress bar at the bottom of the main window while the script advances."
        )
    }

    // MARK: - System section

    @ViewBuilder
    private var systemSection: some View {
        HStack(spacing: 8) {
            Image(systemName: "timer")
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.secondary)
                .frame(width: 22, alignment: .center)
                .help("Countdown")
                .accessibilityLabel("Countdown")

            Toggle("Countdown", isOn: $playback.countdownEnabled)
                .toggleStyle(.checkbox)

            Spacer()

            Stepper(value: $playback.countdownSeconds, in: 1...10) {
                Text("\(playback.countdownSeconds)s")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .disabled(!playback.countdownEnabled)
        }

        HoverRevealToggle(
            icon: "keyboard",
            label: "Global Hotkeys",
            isOn: $globalHotkeys.enabled,
            help: "⌘⌥Space toggles play/pause and ⌘⌥R resets scroll, even when LookLens is in the background."
        )

        HoverRevealToggle(
            icon: "menubar.rectangle",
            label: "Menu Bar Item",
            isOn: $menuBar.enabled,
            help: "Adds a small icon to the macOS menu bar with quick play/pause, reset, and speed controls."
        )

        HoverRevealToggle(
            icon: "gamecontroller",
            label: remoteToggleLabel,
            isOn: $remote.enabled,
            help: "Bluetooth/USB game-controller support. A button = play/pause, B = reset, D-pad = nudge. Most presenter remotes already work via the keyboard shortcuts; enable this for controllers that don't emulate a keyboard."
        )
    }

    private var remoteToggleLabel: String {
        if remote.enabled, let name = remote.connectedControllerName {
            return "Game Controller — \(name)"
        }
        return "Game Controller"
    }

    private var estimatedWPM: Int {
        // Vertical scrolling means full lines pass the eye-line, so reading rate is
        // words-per-line × lines-per-minute. Empirical constants: average English
        // word ≈ 5.5 characters, glyph width ≈ 0.55 × fontSize, line height ≈
        // 1.2 × fontSize. contentWidth mirrors ScriptScroller's lensSize.width - 48.
        let avgWordWidth = 5.5 * 0.55 * appearance.fontSize
        let lineHeight = 1.2 * appearance.fontSize
        let contentWidth = max(80, lens.lensWidth - 48)

        guard avgWordWidth > 0, lineHeight > 0 else { return 0 }

        let wordsPerLine = contentWidth / avgWordWidth
        let linesPerMinute = playback.speed * 60 / lineHeight
        return Int(wordsPerLine * linesPerMinute)
    }

    private var speedBinding: Binding<Double> {
        Binding(
            get: { playback.speed },
            set: { playback.setSpeed($0) }
        )
    }

    private var lensWidthBinding: Binding<Double> {
        Binding(
            get: { min(lens.lensWidth, Double(maxLensSize.width)) },
            set: { lens.lensWidth = min(max($0, 220), Double(maxLensSize.width)) }
        )
    }

    private var lensHeightBinding: Binding<Double> {
        Binding(
            get: { min(lens.lensHeight, Double(maxLensSize.height)) },
            set: { lens.lensHeight = min(max($0, 100), Double(maxLensSize.height)) }
        )
    }
}
