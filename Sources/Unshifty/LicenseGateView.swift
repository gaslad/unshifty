import SwiftUI
import AppKit

struct LicenseGateView: View {
    @EnvironmentObject private var license: LicenseManager
    @Environment(\.theme) private var theme
    @State private var keyInput = ""
    @State private var showKeyEntry = false

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                Divider()
                actions
                if showKeyEntry {
                    Divider()
                    keyEntrySection
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .frame(width: 400)
            .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.28), radius: 32, x: 0, y: 10)
        }
        .animation(.easeOut(duration: 0.18), value: showKeyEntry)
    }

    // MARK: - Sections

    private var header: some View {
        VStack(spacing: 12) {
            Image(systemName: "hourglass.tophalf.filled")
                .font(.system(size: 38))
                .foregroundStyle(theme.primary)

            Text("Your trial has ended")
                .font(.title2.weight(.bold))

            Text("Unlock Unshifty for $29 — one time, no subscription.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
        .padding(.top, 36)
        .padding(.bottom, 28)
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button {
                NSWorkspace.shared.open(LicenseManager.checkoutURL)
            } label: {
                Text("Buy Now — $29")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .tint(theme.primary)
            .controlSize(.large)

            if !showKeyEntry {
                Button("I already bought it") {
                    withAnimation { showKeyEntry = true }
                }
                .buttonStyle(.plain)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 24)
    }

    private var keyEntrySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Enter your license key")
                .font(.headline)

            Text("Check the receipt email from Lemon Squeezy.")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField("XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX", text: $keyInput)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(.body, design: .monospaced))
                    .disabled(license.isActivating)

                Button("Activate") {
                    Task { await license.activateLicense(keyInput) }
                }
                .disabled(keyInput.isEmpty || license.isActivating)
                .buttonStyle(.borderedProminent)
                .tint(theme.primary)
            }

            if license.isActivating {
                HStack(spacing: 6) {
                    ProgressView().scaleEffect(0.75)
                    Text("Checking…").font(.caption).foregroundStyle(.secondary)
                }
            }

            if let error = license.activationError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 20)
        .padding(.bottom, 28)
    }
}
