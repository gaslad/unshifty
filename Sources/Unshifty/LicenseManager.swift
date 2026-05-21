import Foundation

@MainActor
final class LicenseManager: ObservableObject {
    @Published private(set) var isUnlocked: Bool
    @Published private(set) var trialDaysRemaining: Int
    @Published var isActivating = false
    @Published var activationError: String?

    static let checkoutURL = URL(
        string: "https://unshifty.lemonsqueezy.com/checkout/buy/71a4afdc-212f-492b-9562-59dfb93c05e0"
    )!

    typealias RequestPerformer = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    private enum Keys {
        static let trialStartDate = "license.trialStartDate"
        static let licenseKey     = "license.key"
    }

    enum ActivationResult: Equatable {
        case activated
        case invalid
        case activationLimit
    }

    private struct ActivationResponse: Decodable {
        let activated: Bool?
        let error: String?
    }

    private static let trialDays = 3
    private let requestPerformer: RequestPerformer

    var isTrialExpired: Bool { !isUnlocked && trialDaysRemaining == 0 }

    init(requestPerformer: @escaping RequestPerformer = { request in
        try await URLSession.shared.data(for: request)
    }) {
        self.requestPerformer = requestPerformer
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
            switch try await callActivateAPI(key: trimmed) {
            case .activated:
                Persistence.write(trimmed, forKey: Keys.licenseKey)
                isUnlocked = true
            case .invalid:
                activationError = "License key not found. Check your receipt email."
            case .activationLimit:
                activationError = "This license key has reached its activation limit."
            }
        } catch {
            activationError = "Could not connect. Check your internet and try again."
        }

        isActivating = false
    }

    // MARK: - Private

    func callActivateAPI(key: String) async throws -> ActivationResult {
        var request = URLRequest(url: URL(string: "https://api.lemonsqueezy.com/v1/licenses/activate")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Self.formBody(
            licenseKey: key,
            instanceName: Host.current().localizedName ?? "Mac"
        )

        let (data, response) = try await requestPerformer(request)
        let httpResponse = response as? HTTPURLResponse
        let payload = try? JSONDecoder().decode(ActivationResponse.self, from: data)

        if payload?.activated == true {
            return .activated
        }

        let errorText = payload?.error?.lowercased()
        if errorText?.contains("activation limit") == true {
            return .activationLimit
        }

        if payload?.activated == false {
            return .invalid
        }

        if let statusCode = httpResponse?.statusCode, [400, 404, 422].contains(statusCode) {
            return .invalid
        }

        throw URLError(.badServerResponse)
    }

    private static func formBody(licenseKey: String, instanceName: String) -> Data? {
        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "license_key", value: licenseKey),
            URLQueryItem(name: "instance_name", value: instanceName),
        ]
        return components.percentEncodedQuery?.data(using: .utf8)
    }

    private static func computeDaysRemaining() -> Int {
        guard let start = UserDefaults.standard.object(forKey: Keys.trialStartDate) as? Date else {
            return trialDays
        }
        let elapsed = Int(Date().timeIntervalSince(start) / 86_400)
        return max(0, trialDays - elapsed)
    }
}
