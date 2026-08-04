import XCTest
@testable import PulseWrappers

private struct Theme: Codable, Equatable {
    var accent: String
    var isDark: Bool
}

private enum Tier: String, Codable, Equatable {
    case free, pro, enterprise
}

final class CodableUserDefaultTests: XCTestCase {

    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "CodableUserDefaultTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    func testReturnsDefaultWhenUnset() {
        let theme = CodableUserDefault(
            key: "theme",
            defaultValue: Theme(accent: "blue", isDark: false),
            store: defaults
        )
        XCTAssertEqual(theme.wrappedValue, Theme(accent: "blue", isDark: false))
    }

    func testRoundTripsStruct() {
        var theme = CodableUserDefault(
            key: "theme",
            defaultValue: Theme(accent: "blue", isDark: false),
            store: defaults
        )
        theme.wrappedValue = Theme(accent: "red", isDark: true)
        XCTAssertEqual(theme.wrappedValue, Theme(accent: "red", isDark: true))
    }

    func testRoundTripsEnum() {
        var tier = CodableUserDefault(key: "tier", defaultValue: Tier.free, store: defaults)
        tier.wrappedValue = .pro
        XCTAssertEqual(tier.wrappedValue, .pro)
    }

    func testRoundTripsArrayOfStructs() {
        var themes = CodableUserDefault(key: "themes", defaultValue: [Theme](), store: defaults)
        let value = [Theme(accent: "a", isDark: false), Theme(accent: "b", isDark: true)]
        themes.wrappedValue = value
        XCTAssertEqual(themes.wrappedValue, value)
    }
}
