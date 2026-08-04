import XCTest
@testable import PulseWrappers

final class UserDefaultTests: XCTestCase {

    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "UserDefaultTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    func testReturnsDefaultWhenUnset() {
        let wrapper = UserDefault(key: "flag", defaultValue: true, store: defaults)
        XCTAssertTrue(wrapper.wrappedValue)
    }

    func testPersistsPrimitiveValues() {
        var count = UserDefault(key: "count", defaultValue: 0, store: defaults)
        count.wrappedValue = 42
        XCTAssertEqual(count.wrappedValue, 42)
        XCTAssertEqual(defaults.integer(forKey: "count"), 42)
    }

    func testPersistsStringAndDouble() {
        var name = UserDefault(key: "name", defaultValue: "", store: defaults)
        var scale = UserDefault(key: "scale", defaultValue: 1.0, store: defaults)
        name.wrappedValue = "Ada"
        scale.wrappedValue = 1.5
        XCTAssertEqual(name.wrappedValue, "Ada")
        XCTAssertEqual(scale.wrappedValue, 1.5, accuracy: 0.0001)
    }

    func testAssigningNilRemovesOptionalKey() {
        var token = UserDefault<String?>(key: "token", defaultValue: nil, store: defaults)
        token.wrappedValue = "abc"
        XCTAssertEqual(token.wrappedValue, "abc")
        token.wrappedValue = nil
        XCTAssertNil(token.wrappedValue)
        XCTAssertNil(defaults.object(forKey: "token"))
    }

    func testStoresURL() {
        var endpoint = UserDefault<URL?>(key: "endpoint", defaultValue: nil, store: defaults)
        let url = URL(string: "https://example.com")!
        endpoint.wrappedValue = url
        XCTAssertEqual(endpoint.wrappedValue, url)
    }
}
