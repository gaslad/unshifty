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
    var action: (() -> Void)?
    /// Fired on press ≥ 0.35s. When set, taps shorter than that fire `action`,
    /// longer presses fire `onLongPress`. When `nil`, every press fires `action`.
    var onLongPress: (() -> Void)? = nil
    @ViewBuilder let content: () -> Content

    @GestureState private var pressing = false
    @State private var pressBegan: Date?

    private let bezelPad: CGFloat = 5
    private let travel: CGFloat = 3

    private var buttonWidth: CGFloat {
        variant == .wide ? size * 2 + 12 : size
    }

    var body: some View {
        let p = tone.palette
        let bw = buttonWidth
        let capW = bw - bezelPad * 2
        let capH = size - bezelPad * 2
        let bShape = keycapShape(variant: variant, size: size)
        let cShape = keycapShape(variant: variant, size: capH)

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
                    .foregroundStyle(p.iconColor)
            }
            .frame(width: capW, height: capH)
            .clipShape(cShape)
            .offset(y: pressing ? 0 : -travel)
            .animation(.spring(response: 0.06, dampingFraction: 0.68), value: pressing)
        }
        .frame(width: bw, height: size)
        .shadow(color: isActive ? p.glowColor.opacity(0.55) : .clear, radius: isActive ? 14 : 0)
        .opacity(isDisabled ? 0.5 : 1.0)
        .contentShape(Rectangle())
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
        action: (() -> Void)? = nil
    ) {
        self.tone = tone
        self.variant = variant
        self.size = size
        self.isActive = isActive
        self.isDisabled = isDisabled
        self.action = action
        let s = size
        self.content = { KeycapSymbol(symbol: symbol, size: s) }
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
    onLongPress: (() -> Void)? = nil,
    action: @escaping () -> Void
) -> KeycapButton<KeycapSymbol> {
    var btn = KeycapButton(
        symbol: symbol, tone: tone, variant: variant,
        size: size, isActive: isActive, isDisabled: isDisabled,
        action: action
    )
    btn.onLongPress = onLongPress
    return btn
}
