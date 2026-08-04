import Foundation
import Combine

/// A `Codable`-backed `UserDefaults` property wrapper that **publishes changes**
/// through a Combine `CurrentValueSubject`, giving `@Published`-like behavior for
/// values that live in `UserDefaults`.
///
/// Unlike a plain wrapper, it also observes `UserDefaults.didChangeNotification`,
/// so it emits even when the underlying value is changed by **another part of the
/// app** (or another `UserDefaults`-backed wrapper on the same key).
///
/// Use its projected value (`$`) to subscribe:
///
/// ```swift
/// final class SettingsStore {
///     @ObservableUserDefault(key: "fontScale", defaultValue: 1.0)
///     var fontScale: Double
/// }
///
/// let store = SettingsStore()
/// let cancellable = store.$fontScale.sink { print("now:", $0) }
/// store.fontScale = 1.5   // prints "now: 1.5"
/// ```
///
/// In SwiftUI, subscribe with `.onReceive(store.$fontScale) { … }`.
@propertyWrapper
public final class ObservableUserDefault<Value: Codable & Equatable> {

    private let key: String
    private let defaultValue: Value
    private let store: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let lock = NSRecursiveLock()
    private let subject: CurrentValueSubject<Value, Never>
    private var observer: NSObjectProtocol?

    public init(key: String, defaultValue: Value, store: UserDefaults = .standard) {
        self.key = key
        self.defaultValue = defaultValue
        self.store = store
        self.subject = CurrentValueSubject(
            ObservableUserDefault.read(key: key, store: store, decoder: decoder, default: defaultValue)
        )

        // React to writes made anywhere else in the process.
        observer = NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification,
            object: store,
            queue: nil
        ) { [weak self] _ in
            self?.reloadFromStore()
        }
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    public var wrappedValue: Value {
        get {
            lock.lock(); defer { lock.unlock() }
            return ObservableUserDefault.read(key: key, store: store, decoder: decoder, default: defaultValue)
        }
        set {
            lock.lock()
            if let data = try? encoder.encode(newValue) {
                store.set(data, forKey: key)
            }
            lock.unlock()
            // `store.set` may synchronously post `didChangeNotification`, which
            // already emits via `reloadFromStore`. `emit` de-duplicates so a
            // write produces exactly one downstream value.
            emit(newValue)
        }
    }

    /// The Combine publisher of value changes (starts with the current value).
    public var projectedValue: AnyPublisher<Value, Never> {
        subject.eraseToAnyPublisher()
    }

    // MARK: - Internals

    private func reloadFromStore() {
        lock.lock()
        let latest = ObservableUserDefault.read(key: key, store: store, decoder: decoder, default: defaultValue)
        lock.unlock()
        emit(latest)
    }

    /// Publishes `value` only if it differs from the last emitted value, so
    /// neither writes nor spurious `didChangeNotification`s produce duplicates.
    private func emit(_ value: Value) {
        lock.lock()
        let shouldSend = value != subject.value
        lock.unlock()
        if shouldSend {
            subject.send(value)
        }
    }

    private static func read(
        key: String,
        store: UserDefaults,
        decoder: JSONDecoder,
        default defaultValue: Value
    ) -> Value {
        guard let data = store.data(forKey: key) else { return defaultValue }
        return (try? decoder.decode(Value.self, from: data)) ?? defaultValue
    }
}
