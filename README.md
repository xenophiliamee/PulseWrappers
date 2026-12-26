# PulseWrappers

Custom Swift **property wrappers for reactive local storage**. Store values in `UserDefaults` with almost no boilerplate — and get **Combine publishers** so your SwiftUI views update automatically, even when the value changes from a different part of the app.

Zero third-party dependencies. SPM-installable.

[![Swift](https://img.shields.io/badge/Swift-5.9%2B-orange.svg)](https://swift.org)
[![Platforms](https://img.shields.io/badge/Platforms-iOS%2015%2B%20|%20macOS%2012%2B-blue.svg)]()
[![Tests](https://img.shields.io/badge/tests-14%20passing-brightgreen.svg)]()

---

## The three wrappers

| Wrapper | Use for | Reactive? |
|---------|---------|-----------|
| `@UserDefault` | Primitives & plist types (`Bool`, `Int`, `Double`, `String`, `Data`, `Date`, `URL`, arrays) | No |
| `@CodableUserDefault` | `Codable` structs & enums (JSON-encoded) | No |
| `@ObservableUserDefault` | Any `Codable & Equatable` value you want to observe | ✅ Combine publisher |

All three are **thread-safe**.

---

## Before / after

**Before — manual `UserDefaults`:**

```swift
enum Settings {
    static var hasOnboarded: Bool {
        get { UserDefaults.standard.bool(forKey: "hasOnboarded") }
        set { UserDefaults.standard.set(newValue, forKey: "hasOnboarded") }
    }

    static var theme: Theme {
        get {
            guard let data = UserDefaults.standard.data(forKey: "theme"),
                  let value = try? JSONDecoder().decode(Theme.self, from: data)
            else { return .default }
            return value
        }
        set {
            let data = try? JSONEncoder().encode(newValue)
            UserDefaults.standard.set(data, forKey: "theme")
        }
    }
}
```

**After — PulseWrappers:**

```swift
enum Settings {
    @UserDefault(key: "hasOnboarded", defaultValue: false)
    static var hasOnboarded: Bool

    @CodableUserDefault(key: "theme", defaultValue: .default)
    static var theme: Theme
}
```

Two stringly-typed getter/setter pairs (~20 lines) collapse to two declarations.

---

## Reactive storage with `@ObservableUserDefault`

The interesting one. It publishes changes through a Combine `CurrentValueSubject` **and** observes `UserDefaults.didChangeNotification`, so it emits even when another screen writes the same key.

```swift
final class SettingsStore {
    @ObservableUserDefault(key: "fontScale", defaultValue: 1.0)
    var fontScale: Double
}

let store = SettingsStore()

// `$` gives you the publisher (starts with the current value).
let c = store.$fontScale.sink { print("font scale is now", $0) }

store.fontScale = 1.5   // prints "font scale is now 1.5"
```

In SwiftUI:

```swift
struct SettingsView: View {
    let store: SettingsStore
    @State private var scale = 1.0

    var body: some View {
        Slider(value: $scale, in: 0.5...2.0)
            .onReceive(store.$fontScale) { scale = $0 }   // auto-updates
    }
}
```

Because it listens to `didChangeNotification`, a write made **anywhere** — another view model, an app extension writing to a shared suite, a debug menu — flows straight back into the UI. Emissions are de-duplicated, so an unchanged value never triggers a redundant update.

---

## Installation (SPM)

```swift
dependencies: [
    .package(url: "https://github.com/xenophiliamee/PulseWrappers.git", from: "1.0.0")
]
```

---

## Supported value types

- **Primitives / plist** via `@UserDefault`: `Bool`, `Int`, `Double`, `Float`, `String`, `Data`, `Date`, `URL`, and arrays/dictionaries of those. Assigning `nil` to an optional removes the key.
- **Structs & enums** via `@CodableUserDefault` / `@ObservableUserDefault`: anything `Codable` (`Equatable` too, for the observable one), including `RawRepresentable` enums and arrays of structs.

---

## Thread safety

Reads and writes are guarded by a lock (`NSRecursiveLock` for the observable wrapper, since a synchronous `didChangeNotification` can re-enter). The concurrency test hammers a single key from 500 concurrent tasks without data races or crashes.

---

## Demo app

`Example/` contains a SwiftUI app demonstrating live updates: two independent screens bound to the same `@ObservableUserDefault` key — changing the value on one screen instantly updates the other. Open it in Xcode (see `Example/README.md`).

---

## Tests

```bash
swift test
# Executed 14 tests, with 0 failures
```

Covers: default fallback, primitive/URL persistence, optional-nil removal, Codable round-tripping (struct, enum, array), publisher emit-on-subscribe, emit-on-write, emit on external change, no-duplicate-on-unchanged, and concurrent-write safety.

---

## License

MIT. Portfolio/demo project — use it as a reference.
