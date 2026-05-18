import XCTest
@testable import Unshifty

@MainActor
final class LicenseManagerTests: XCTestCase {
    override func setUp() async throws {
        try await super.setUp()
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys {
            defaults.removeObject(forKey: key)
        }
    }

    func testActivationLimitMapsToSpecificErrorMessage() async {
        let manager = LicenseManager { request in
            XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"), "application/json")
            XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/x-www-form-urlencoded")

            let body = String(data: request.httpBody ?? Data(), encoding: .utf8) ?? ""
            XCTAssertTrue(body.contains("license_key=test-key"))
            XCTAssertTrue(body.contains("instance_name="))

            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 422,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            let data = Data(#"{"activated":false,"error":"License key has reached its activation limit"}"#.utf8)
            return (data, response)
        }

        await manager.activateLicense("test-key")

        XCTAssertEqual(manager.activationError, "This license key has reached its activation limit.")
        XCTAssertFalse(manager.isUnlocked)
    }

    func testInvalidKeyMapsToReceiptMessage() async {
        let manager = LicenseManager { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 404,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            let data = Data(#"{"activated":false,"error":"License key not found"}"#.utf8)
            return (data, response)
        }

        await manager.activateLicense("missing-key")

        XCTAssertEqual(manager.activationError, "License key not found. Check your receipt email.")
        XCTAssertFalse(manager.isUnlocked)
    }

    func testSuccessfulActivationUnlocksAndStoresKey() async {
        let manager = LicenseManager { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            let data = Data(#"{"activated":true}"#.utf8)
            return (data, response)
        }

        await manager.activateLicense("real-key")

        XCTAssertNil(manager.activationError)
        XCTAssertTrue(manager.isUnlocked)
        XCTAssertEqual(UserDefaults.standard.string(forKey: "license.key"), "real-key")
    }
}
