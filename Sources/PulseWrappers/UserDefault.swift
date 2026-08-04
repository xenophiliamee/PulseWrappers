import Foundation

/// A property wrapper backing a value in `UserDefaults` with a fallback default.
///
/// Works with the property-list types `UserDefaults` natively supports
/// (`Bool`, `Int`, `Double`, `Float`, `String`, `Data`, `Date`, `URL`, and
/// arrays/dictionaries of those). For `Codable` structs/enums use
/// ``CodableUserDefault``; for reactive updates use ``ObservableUserDefault``.
///
/// ```swift
/// enum Settings {
///     @UserDefault(key: "hasOnboarded", defaultValue: false)
///     static var hasOnboarded: Bool
/// }
/// Settings.hasOnboarded = true
/// ```
///
/// Assigning `nil` to an `Optional` value removes the key entirely.
@propertyWrapper
public struct UserDefault<Value> {
    private let key: String
    private let defaultValue: Value
    private let store: UserDefaults
    private let lock = NSLock()

    public init(key: String, defaultValue: Value, store: UserDefaults = .standard) {
        self.key = key
        self.defaultValue = defaultValue
        self.store = store
    }

    public var wrappedValue: Value {
        get {
            lock.lock(); defer { lock.unlock() }
            // URL needs its dedicated accessor.
            if Value.self == URL.self || Value.self == Optional<URL>.self {
                return (store.url(forKey: key) as? Value) ?? defaultValue
            }
            return (store.object(forKey: key) as? Value) ?? defaultValue
        }
        set {
            lock.lock(); defer { lock.unlock() }
            if let optional = newValue as? AnyOptional, optional.isNil {
                store.removeObject(forKey: key)
            } else if let url = newValue as? URL {
                store.set(url, forKey: key)
            } else {
                store.set(newValue, forKey: key)
            }
        }
    }
}

public extension UserDefault where Value: ExpressibleByNilLiteral {
    /// Convenience initializer for optional values, defaulting to `nil`.
    init(key: String, store: UserDefaults = .standard) {
        self.init(key: key, defaultValue: nil, store: store)
    }
}
