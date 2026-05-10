import SwiftUI

// MARK: - Color helper

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// MARK: - Tone System

enum KeycapTone {
    case matte       // Night primary — black cap, red icon
    case ember       // Night accent — deep red cap
    case terracotta  // Day primary — warm orange-red
    case cream       // Day secondary — warm off-white
    case graphite    // Day tertiary — dark gray

    struct Palette {
        var bezelTop: Color
        var bezelBottom: Color
        var capTop: Color
        var capMid: Color
        var capBottom: Color
        var capSide: Color
        var rimLight: Color
        var rimDark: Color
        var sheenOpacity: Double
        var grainOpacity: Double
        var grainBlendMode: BlendMode
        var iconColor: Color
        var glowColor: Color
    }

    var palette: Palette {
        switch self {
        case .matte:
            Palette(
                bezelTop: Color(hex: 0x08070a), bezelBottom: Color(hex: 0x020203),
                capTop: Color(hex: 0x181618), capMid: Color(hex: 0x100e10), capBottom: Color(hex: 0x0a090b),
                capSide: Color(hex: 0x040305),
                rimLight: .white.opacity(0.07), rimDark: .black.opacity(0.85),
                sheenOpacity: 0.06, grainOpacity: 0.50, grainBlendMode: .screen,
                iconColor: Color(hex: 0xe63b2e), glowColor: Color(hex: 0xe63b2e)
            )
        case .ember:
            Palette(
                bezelTop: Color(hex: 0x08070a), bezelBottom: Color(hex: 0x020203),
                capTop: Color(hex: 0xb6291f), capMid: Color(hex: 0x8a1d16), capBottom: Color(hex: 0x6e1610),
                capSide: Color(hex: 0x3d0a06),
                rimLight: Color(hex: 0xff9682).opacity(0.35), rimDark: Color(hex: 0x280500).opacity(0.70),
                sheenOpacity: 0.18, grainOpacity: 0.55, grainBlendMode: .overlay,
                iconColor: Color(hex: 0xfdf3ee), glowColor: Color(hex: 0xe63b2e)
            )
        case .terracotta:
            Palette(
                bezelTop: Color(hex: 0x1a1614), bezelBottom: Color(hex: 0x0d0b0a),
                capTop: Color(hex: 0xd65f3e), capMid: Color(hex: 0xc54e30), capBottom: Color(hex: 0xb8482b),
                capSide: Color(hex: 0x7a2d1a),
                rimLight: Color(hex: 0xffb496).opacity(0.35), rimDark: Color(hex: 0x50140a).opacity(0.60),
                sheenOpacity: 0.18, grainOpacity: 0.45, grainBlendMode: .overlay,
                iconColor: Color(hex: 0xfdfbf6), glowColor: Color(hex: 0xd65f3e)
            )
        case .cream:
            Palette(
                bezelTop: Color(hex: 0x1a1614), bezelBottom: Color(hex: 0x0d0b0a),
                capTop: Color(hex: 0xe8e0d4), capMid: Color(hex: 0xd8cfc1), capBottom: Color(hex: 0xcec4b4),
                capSide: Color(hex: 0x9a8d78),
                rimLight: .white.opacity(0.70), rimDark: Color(hex: 0x786450).opacity(0.40),
                sheenOpacity: 0.35, grainOpacity: 0.30, grainBlendMode: .overlay,
                iconColor: Color(hex: 0x2a2520), glowColor: .black.opacity(0.2)
            )
        case .graphite:
            Palette(
                bezelTop: Color(hex: 0x1a1614), bezelBottom: Color(hex: 0x0d0b0a),
                capTop: Color(hex: 0x3a3733), capMid: Color(hex: 0x2c2925), capBottom: Color(hex: 0x242220),
                capSide: Color(hex: 0x15130f),
                rimLight: .white.opacity(0.12), rimDark: .black.opacity(0.60),
                sheenOpacity: 0.12, grainOpacity: 0.40, grainBlendMode: .overlay,
                iconColor: Color(hex: 0xddd5c8), glowColor: .black.opacity(0.4)
            )
        }
    }
}

// MARK: - Variant

enum KeycapVariant {
    case square, round, wide
}

// MARK: - Shape helper

private func keycapShape(variant: KeycapVariant, size: CGFloat) -> AnyShape {
    switch variant {
    case .round:
        return AnyShape(Circle())
    default:
        return AnyShape(RoundedRectangle(cornerRadius: max(2, size * 0.18), style: .continuous))
    }
}

// MARK: - KeycapButton

/// Tactile analog-keycap button. Lifts 3 pt when idle, sinks to socket on press.
struct KeycapButton<Content: View>: View {
    var tone: KeycapTone = .matte
    var variant: KeycapVariant = .square
    /// The height (and width for non-wide variants).
    var size: CGFloat = 48
    var isActive: Bool = false
    var isDisabled: Bool = false
    /// When true, the icon renders at 60% opacity while inactive — used for
    /// "set occasionally" controls that share the orbit with frequently-used
    /// ones (e.g. Lock, Float). Active state still pops to full opacity.
    var demoted: Bool = false
    /// Optional theme-follow overrides. When set, the icon and active-glow
    /// render in the active theme's tokens instead of the tone's hardcoded
    /// hex defaults. Used by orbit chrome so utility buttons read in the
    /// active theme's text color and active state glows in `theme.primary`.
    var iconTint: Color? = nil
    var glowTint: Color? = nil
    var action: (() -> Void)?
    /// Fired on press ≥ 0.35s. When set, taps shorter than that fire `action`,
    /// longer presses fire `onLongPress`. When `nil`, every press fires `action`.
    var onLongPress: (() -> Void)? = nil
    @ViewBuilder let content: () -> Content

    @GestureState private var pressing = false
    @State private var pressBegan: Date?
    @State private var hovered = false
    @FocusState private var isFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let bezelPad: CGFloat = 5
    private let travel: CGFloat = 3

    private var buttonWidth: CGFloat {
        variant == .wide ? size * 2 + 12 : size
    }

    var body: some View {
        // Disabled state: swap to graphite palette so the cap reads as inert
        // material rather than a 50% ghost of itself.
        let p = isDisabled ? KeycapTone.graphite.palette : tone.palette
        let bw = buttonWidth
        let capW = bw - bezelPad * 2
        let capH = size - bezelPad * 2
        let bShape = keycapShape(variant: variant, size: size)
        let cShape = keycapShape(variant: variant, size: capH)
        let pressAnim: Animation? = reduceMotion ? nil : .spring(response: 0.06, dampingFraction: 0.68)
        let stateAnim: Animation? = reduceMotion ? nil : .easeOut(duration: 0.12)

        ZStack {
            // Bezel — the dark socket the cap lives in
            bShape
                .fill(LinearGradient(
                    colors: [p.bezelTop, p.bezelBottom],
                    startPoint: .top, endPoint: .bottom
                ))
                .shadow(color: .black.opacity(0.45), radius: 10, y: 8)
                .shadow(color: .black.opacity(0.15), radius: 2, y: 1)

            // Cap — lifted when idle, flush when pressed
            ZStack {
                cShape
                    .fill(LinearGradient(
                        colors: [p.capTop, p.capMid, p.capBottom],
                        startPoint: .top, endPoint: .bottom
                    ))

                // Rim: bright top edge, dark bottom edge
                cShape
                    .fill(LinearGradient(
                        colors: [p.rimLight, .clear, .clear, p.rimDark],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .allowsHitTesting(false)

                // Hover edge highlight — brightens the top edge while the
                // cursor is over the cap. Suppressed during press / disabled.
                cShape
                    .fill(LinearGradient(
                        colors: [p.rimLight, .clear],
                        startPoint: .top, endPoint: .center
                    ))
                    .blendMode(.screen)
                    .opacity(hovered && !pressing && !isDisabled ? 1.0 : 0.0)
                    .animation(stateAnim, value: hovered)
                    .allowsHitTesting(false)

                // Grain texture (blended black overlay)
                cShape
                    .fill(Color.black.opacity(p.grainOpacity * 0.5))
                    .blendMode(p.grainBlendMode)
                    .allowsHitTesting(false)

                // Sheen highlight
                cShape
                    .fill(RadialGradient(
                        colors: [Color.white.opacity(p.sheenOpacity), .clear],
                        center: UnitPoint(x: 0.3, y: 0.15),
                        startRadius: 0, endRadius: capH
                    ))
                    .blendMode(.softLight)
                    .allowsHitTesting(false)

                // Pressed inset shadow
                if pressing {
                    cShape
                        .fill(LinearGradient(
                            colors: [Color.black.opacity(0.28), .clear],
                            startPoint: .top, endPoint: .bottom
                        ))
                        .allowsHitTesting(false)
                }

                content()
                    .foregroundStyle(iconTint ?? p.iconColor)
                    .opacity((demoted && !isActive) ? 0.6 : 1.0)
            }
            .frame(width: capW, height: capH)
            .clipShape(cShape)
            .offset(y: pressing ? 0 : -travel)
            .animation(pressAnim, value: pressing)
        }
        .frame(width: bw, height: size)
        .shadow(color: isActive ? (glowTint ?? p.glowColor).opacity(0.55) : .clear, radius: isActive ? 14 : 0)
        // Keyboard / switch-control focus ring — sits ~3pt outside the bezel.
        .overlay(
            bShape
                .stroke(Color.accentColor.opacity(0.85), lineWidth: 2)
                .padding(-3)
                .opacity(isFocused ? 1 : 0)
                .animation(stateAnim, value: isFocused)
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .onHover { hovered = $0 }
        .focusable(!isDisabled)
        .focused($isFocused)
        .onKeyPress(.space) {
            guard !isDisabled else { return .ignored }
            action?()
            return .handled
        }
        .onKeyPress(.return) {
            guard !isDisabled else { return .ignored }
            action?()
            return .handled
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .updating($pressing) { _, state, _ in
                    if !isDisabled { state = true }
                }
                .onChanged { _ in
                    if !isDisabled, pressBegan == nil { pressBegan = Date() }
                }
                .onEnded { _ in
                    let held = Date().timeIntervalSince(pressBegan ?? Date())
                    pressBegan = nil
                    guard !isDisabled else { return }
                    if let onLongPress, held >= 0.35 {
                        onLongPress()
                    } else {
                        action?()
                    }
                }
        )
    }
}

// MARK: - SF Symbol convenience

struct KeycapSymbol: View {
    let symbol: String
    let size: CGFloat
    var body: some View {
        Image(systemName: symbol)
            .symbolRenderingMode(.hierarchical)
            .font(.system(size: max(10, size * 0.32), weight: .medium))
    }
}

extension KeycapButton where Content == KeycapSymbol {
    /// Convenience init for SF Symbol buttons. Pass `action:` labeled to avoid
    /// trailing-closure ambiguity with the generic `content` parameter.
    init(
        symbol: String,
        tone: KeycapTone = .matte,
        variant: KeycapVariant = .square,
        size: CGFloat = 48,
        isActive: Bool = false,
        isDisabled: Bool = false,
        demoted: Bool = false,
        iconTint: Color? = nil,
        glowTint: Color? = nil,
        action: (() -> Void)? = nil
    ) {
        self.tone = tone
        self.variant = variant
        self.size = size
        self.isActive = isActive
        self.isDisabled = isDisabled
        self.demoted = demoted
        self.iconTint = iconTint
        self.glowTint = glowTint
        self.action = action
        let s = size
        self.content = { KeycapSymbol(symbol: symbol, size: s) }
    }
}

// MARK: - Segmented pair

/// Two SF-symbol caps under a single shared bezel — a segmented "rocker" used
/// for paired ± controls (e.g. Font −/+). Each half presses and animates
/// independently; the bezel stays continuous to read as one control.
struct KeycapSegmentedPair: View {
    var tone: KeycapTone = .matte
    var size: CGFloat = 48
    let leftSymbol: String
    let rightSymbol: String
    let leftLabel: String
    let rightLabel: String
    let leftAction: () -> Void
    let rightAction: () -> Void
    /// Optional long-press handlers — if set, taps shorter than 0.35s fire the
    /// regular action and longer ones fire `onLongPress`. Mirrors KeycapButton.
    var leftLongPress: (() -> Void)? = nil
    var rightLongPress: (() -> Void)? = nil
    /// Optional theme-follow override. When set, both segment icons render in
    /// this color instead of the tone's default. Mirrors `KeycapButton.iconTint`.
    var iconTint: Color? = nil

    @GestureState private var leftPressing = false
    @GestureState private var rightPressing = false
    @State private var leftPressBegan: Date?
    @State private var rightPressBegan: Date?
    @State private var leftHovered = false
    @State private var rightHovered = false
    @FocusState private var leftFocused: Bool
    @FocusState private var rightFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let bezelPad: CGFloat = 5
    private let dividerWidth: CGFloat = 2
    private let travel: CGFloat = 3

    private var bezelWidth: CGFloat { size * 2 + 14 }

    var body: some View {
        let p = tone.palette
        let bw = bezelWidth
        let capH = size - bezelPad * 2
        let segW = (bw - bezelPad * 2 - dividerWidth) / 2
        let stateAnim: Animation? = reduceMotion ? nil : .easeOut(duration: 0.12)

        ZStack {
            Capsule(style: .continuous)
                .fill(LinearGradient(
                    colors: [p.bezelTop, p.bezelBottom],
                    startPoint: .top, endPoint: .bottom
                ))
                .shadow(color: .black.opacity(0.45), radius: 10, y: 8)
                .shadow(color: .black.opacity(0.15), radius: 2, y: 1)

            HStack(spacing: dividerWidth) {
                segment(symbol: leftSymbol, palette: p, segW: segW, capH: capH, pressing: leftPressing, hovered: leftHovered)
                    .overlay(focusRing(capH: capH, focused: leftFocused, animation: stateAnim))
                    .contentShape(Rectangle())
                    .onHover { leftHovered = $0 }
                    .focusable(true)
                    .focused($leftFocused)
                    .onKeyPress(.space) { leftAction(); return .handled }
                    .onKeyPress(.return) { leftAction(); return .handled }
                    .gesture(pressGesture(state: $leftPressing, began: $leftPressBegan, action: leftAction, longPress: leftLongPress))
                    .help(leftLabel)
                    .accessibilityElement()
                    .accessibilityLabel(leftLabel)
                    .accessibilityAddTraits(.isButton)

                segment(symbol: rightSymbol, palette: p, segW: segW, capH: capH, pressing: rightPressing, hovered: rightHovered)
                    .overlay(focusRing(capH: capH, focused: rightFocused, animation: stateAnim))
                    .contentShape(Rectangle())
                    .onHover { rightHovered = $0 }
                    .focusable(true)
                    .focused($rightFocused)
                    .onKeyPress(.space) { rightAction(); return .handled }
                    .onKeyPress(.return) { rightAction(); return .handled }
                    .gesture(pressGesture(state: $rightPressing, began: $rightPressBegan, action: rightAction, longPress: rightLongPress))
                    .help(rightLabel)
                    .accessibilityElement()
                    .accessibilityLabel(rightLabel)
                    .accessibilityAddTraits(.isButton)
            }
            .frame(width: bw - bezelPad * 2, height: capH)
        }
        .frame(width: bw, height: size)
    }

    @ViewBuilder
    private func segment(symbol: String, palette p: KeycapTone.Palette, segW: CGFloat, capH: CGFloat, pressing: Bool, hovered: Bool) -> some View {
        let capShape = RoundedRectangle(cornerRadius: capH / 2, style: .continuous)
        let stateAnim: Animation? = reduceMotion ? nil : .easeOut(duration: 0.12)

        ZStack {
            capShape
                .fill(LinearGradient(
                    colors: [p.capTop, p.capMid, p.capBottom],
                    startPoint: .top, endPoint: .bottom
                ))

            capShape
                .fill(LinearGradient(
                    colors: [p.rimLight, .clear, .clear, p.rimDark],
                    startPoint: .top, endPoint: .bottom
                ))
                .allowsHitTesting(false)

            // Hover edge highlight — mirrors the KeycapButton treatment.
            capShape
                .fill(LinearGradient(
                    colors: [p.rimLight, .clear],
                    startPoint: .top, endPoint: .center
                ))
                .blendMode(.screen)
                .opacity(hovered && !pressing ? 1.0 : 0.0)
                .animation(stateAnim, value: hovered)
                .allowsHitTesting(false)

            capShape
                .fill(Color.black.opacity(p.grainOpacity * 0.5))
                .blendMode(p.grainBlendMode)
                .allowsHitTesting(false)

            capShape
                .fill(RadialGradient(
                    colors: [Color.white.opacity(p.sheenOpacity), .clear],
                    center: UnitPoint(x: 0.3, y: 0.15),
                    startRadius: 0, endRadius: capH
                ))
                .blendMode(.softLight)
                .allowsHitTesting(false)

            if pressing {
                capShape
                    .fill(LinearGradient(
                        colors: [Color.black.opacity(0.28), .clear],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .allowsHitTesting(false)
            }

            KeycapSymbol(symbol: symbol, size: size)
                .foregroundStyle(iconTint ?? p.iconColor)
        }
        .frame(width: segW, height: capH)
        .clipShape(capShape)
        .offset(y: pressing ? 0 : -travel)
        .animation(reduceMotion ? nil : .spring(response: 0.06, dampingFraction: 0.68), value: pressing)
    }

    @ViewBuilder
    private func focusRing(capH: CGFloat, focused: Bool, animation: Animation?) -> some View {
        RoundedRectangle(cornerRadius: capH / 2, style: .continuous)
            .stroke(Color.accentColor.opacity(0.85), lineWidth: 2)
            .padding(-2)
            .opacity(focused ? 1 : 0)
            .animation(animation, value: focused)
            .allowsHitTesting(false)
    }

    private func pressGesture(
        state: GestureState<Bool>,
        began: Binding<Date?>,
        action: @escaping () -> Void,
        longPress: (() -> Void)?
    ) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating(state) { _, s, _ in s = true }
            .onChanged { _ in if began.wrappedValue == nil { began.wrappedValue = Date() } }
            .onEnded { _ in
                let held = Date().timeIntervalSince(began.wrappedValue ?? Date())
                began.wrappedValue = nil
                if let longPress, held >= 0.35 {
                    longPress()
                } else {
                    action()
                }
            }
    }
}

// MARK: - Generic slider popover

/// Compact slider popover for live-adjust keycaps (Speed, Font). Renders a
/// large numeric display, a single Slider, and a low/high label pair.
struct KeycapSliderPopover: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double = 1
    let displayLabel: (Double) -> String
    let lowLabel: String
    let highLabel: String
    let onActivity: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Text(displayLabel(value))
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .frame(minWidth: 72)

            Slider(
                value: Binding(
                    get: { value },
                    set: {
                        value = min(range.upperBound, max(range.lowerBound, $0))
                        onActivity()
                    }
                ),
                in: range,
                step: step
            )
            .frame(width: 150)

            HStack {
                Text(lowLabel).font(.caption2).foregroundStyle(.tertiary)
                Spacer()
                Text(highLabel).font(.caption2).foregroundStyle(.tertiary)
            }
            .frame(width: 150)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

/// Thin wrapper that prevents trailing-closure confusion when supplying an action
/// to the SF-Symbol convenience path.
func KeycapBtn(
    symbol: String,
    tone: KeycapTone = .matte,
    variant: KeycapVariant = .square,
    size: CGFloat = 48,
    isActive: Bool = false,
    isDisabled: Bool = false,
    demoted: Bool = false,
    iconTint: Color? = nil,
    glowTint: Color? = nil,
    onLongPress: (() -> Void)? = nil,
    action: @escaping () -> Void
) -> KeycapButton<KeycapSymbol> {
    var btn = KeycapButton(
        symbol: symbol, tone: tone, variant: variant,
        size: size, isActive: isActive, isDisabled: isDisabled,
        demoted: demoted, iconTint: iconTint, glowTint: glowTint, action: action
    )
    btn.onLongPress = onLongPress
    return btn
}
