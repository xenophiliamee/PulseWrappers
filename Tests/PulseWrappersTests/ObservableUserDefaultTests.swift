import XCTest
import Combine
@testable import PulseWrappers

final class ObservableUserDefaultTests: XCTestCase {

    private var suiteName: String!
    private var defaults: UserDefaults!
    private var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        suiteName = "ObservableUserDefaultTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        cancellables = []
    }

    override func tearDown() {
        cancellables = nil
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    func testPublisherEmitsCurrentValueOnSubscribe() {
        let wrapper = ObservableUserDefault(key: "scale", defaultValue: 1.0, store: defaults)
        var received: Double?
        wrapper.projectedValue
            .sink { received = $0 }
            .store(in: &cancellables)
        XCTAssertEqual(received, 1.0)
    }

    func testPublisherEmitsOnWrite() {
        let wrapper = ObservableUserDefault(key: "scale", defaultValue: 1.0, store: defaults)
        var values: [Double] = []
        wrapper.projectedValue
            .sink { values.append($0) }
            .store(in: &cancellables)

        wrapper.wrappedValue = 2.0
        wrapper.wrappedValue = 3.0

        XCTAssertEqual(values, [1.0, 2.0, 3.0]) // current + two writes
        XCTAssertEqual(wrapper.wrappedValue, 3.0)
    }

    func testEmitsWhenChangedFromAnotherPartOfTheApp() {
        // Two wrappers on the SAME key/store simulate two screens sharing state.
        let screenA = ObservableUserDefault(key: "count", defaultValue: 0, store: defaults)
        let screenB = ObservableUserDefault(key: "count", defaultValue: 0, store: defaults)

        var receivedByA: [Int] = []
        screenA.projectedValue
            .sink { receivedByA.append($0) }
            .store(in: &cancellables)

        // Screen B writes; screen A must observe the external change.
        screenB.wrappedValue = 7
        NotificationCenter.default.post(name: UserDefaults.didChangeNotification, object: defaults)

        XCTAssertEqual(screenA.wrappedValue, 7)
        XCTAssertEqual(receivedByA, [0, 7])
    }

    func testDoesNotReemitWhenUnchanged() {
        let wrapper = ObservableUserDefault(key: "count", defaultValue: 0, store: defaults)
        var values: [Int] = []
        wrapper.projectedValue
            .sink { values.append($0) }
            .store(in: &cancellables)

        // A store notification with no actual change must not produce a duplicate.
        NotificationCenter.default.post(name: UserDefaults.didChangeNotification, object: defaults)
        XCTAssertEqual(values, [0])
    }

    func testConcurrentWritesAreThreadSafe() {
        let wrapper = ObservableUserDefault(key: "counter", defaultValue: 0, store: defaults)
        let iterations = 500
        let group = DispatchGroup()

        for i in 0..<iterations {
            group.enter()
            DispatchQueue.global().async {
                wrapper.wrappedValue = i
                _ = wrapper.wrappedValue
                group.leave()
            }
        }
        let result = group.wait(timeout: .now() + 5)
        XCTAssertEqual(result, .success)
        // Value is one of the written values — the point is no crash / data race.
        XCTAssertTrue((0..<iterations).contains(wrapper.wrappedValue))
    }
}
