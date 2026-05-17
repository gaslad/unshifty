import Foundation

@MainActor
final class LicenseManager: ObservableObject {
    @Published private(set) var isUnlocked: Bool
    @Published private(set) var trialDaysRemaining: Int
    @Published var isActivating = false
    @Published var activationError: String?

    static let checkoutURL = URL(
        string: "https://unshifty.lemonsqueezy.com/checkout/buy/e4294980-74f7-45a4-aad8-8299ecbdeffb"
    )!

    private enum Keys {
        static let trialStartDate = "license.trialStartDate"
        static let licenseKey     = "license.key"
    }
    private static let trialDays = 3

    var isTrialExpired: Bool { !isUnlocked && trialDaysRemaining == 0 }

    init() {
        isUnlocked          = UserDefaults.standard.string(forKey: Keys.licenseKey) != nil
        trialDaysRemaining  = Self.computeDaysRemaining()
    }

    /// Sets the trial start date on the first play session. Subsequent calls are
    /// no-ops so the clock only starts once.
    func recordFirstPlay() {
        guard UserDefaults.standard.object(forKey: Keys.trialStartDate) == nil else { return }
        UserDefaults.standard.set(Date(), forKey: Keys.trialStartDate)
        trialDaysRemaining = Self.computeDaysRemaining()
    }

    func activateLicense(_ key: String) async {
        let trimmed = key.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        isActivating  = true
        activationError = nil

        do {
            if try await callActivateAPI(key: trimmed) {
                Persistence.write(trimmed, forKey: Keys.licenseKey)
                isUnlocked = true
            } else {
                activationError = "License key not found. Check your receipt email."
            }
        } catch {
            activationError = "Could not connect. Check your internet and try again."
        }

        isActivating = false
    }

    // MARK: - Private

    private func callActivateAPI(key: String) async throws -> Bool {
        var request = URLRequest(url: URL(string: "https://api.lemonsqueezy.com/v1/licenses/activate")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "license_key":   key,
            "instance_name": Host.current().localizedName ?? "Mac",
        ])

        let (data, _) = try await URLSession.shared.data(for: request)

        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let activated = json["activated"] as? Bool {
            return activated
        }
        return false
    }

    private static func computeDaysRemaining() -> Int {
        guard let start = UserDefaults.standard.object(forKey: Keys.trialStartDate) as? Date else {
            return trialDays
        }
        let elapsed = Int(Date().timeIntervalSince(start) / 86_400)
        return max(0, trialDays - elapsed)
    }
}
