import Foundation

/// Lets a generic property wrapper detect an `Optional` `Value` at runtime so it
/// can *remove* a key (rather than store `nil`) when assigned `nil`.
public protocol AnyOptional {
    /// `true` when the wrapped value is `.none`.
    var isNil: Bool { get }
}

extension Optional: AnyOptional {
    public var isNil: Bool { self == nil }
}
