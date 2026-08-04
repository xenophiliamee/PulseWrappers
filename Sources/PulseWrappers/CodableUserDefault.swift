import Foundation

/// A property wrapper that stores any `Codable` value in `UserDefaults` by
/// JSON-encoding it to `Data`.
///
/// Use this for structs and enums (including those with associated values) that
/// `UserDefaults` cannot store directly.
///
/// ```swift
/// struct Theme: Codable { var accent: String; var isDark: Bool }
///
/// enum Prefs {
///     @CodableUserDefault(key: "theme", defaultValue: Theme(accent: "blue", isDark: false))
///     static var theme: Theme
/// }
/// ```
@propertyWrapper
public struct CodableUserDefault<Value: Codable> {
    private let key: String
    private let defaultValue: Value
    private let store: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private let lock = NSLock()

    public init(
        key: String,
        defaultValue: Value,
        store: UserDefaults = .standard,
        encoder: JSONEncoder = JSONEncoder(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.key = key
        self.defaultValue = defaultValue
        self.store = store
        self.encoder = encoder
        self.decoder = decoder
    }

    public var wrappedValue: Value {
        get {
            lock.lock(); defer { lock.unlock() }
            guard let data = store.data(forKey: key) else { return defaultValue }
            return (try? decoder.decode(Value.self, from: data)) ?? defaultValue
        }
        set {
            lock.lock(); defer { lock.unlock() }
            if let optional = newValue as? AnyOptional, optional.isNil {
                store.removeObject(forKey: key)
            } else if let data = try? encoder.encode(newValue) {
                store.set(data, forKey: key)
            }
        }
    }
}
