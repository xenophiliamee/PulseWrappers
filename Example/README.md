# PulseWrappers — Example App

A tiny SwiftUI app that demonstrates **live, cross-screen updates** driven by `@ObservableUserDefault`.

Two screens are bound to the same UserDefaults key (`fontScale` / `isDarkMode`). Changing a value on one screen updates the other instantly — no manual wiring, no `NotificationCenter` glue in your app code.

## Run it

This folder holds a plain SwiftUI `App` you can drop into an Xcode project that depends on the `PulseWrappers` package:

1. Open the `PulseWrappers` package in Xcode (`File → Open…` → select `Package.swift`), **or** create a new iOS App target and add PulseWrappers as a local package dependency.
2. Add the files in this folder (`PulseWrappersDemoApp.swift`, `DemoView.swift`) to that app target.
3. Build & run on the iOS simulator.

> These files aren't part of the SPM library target (an SPM library can't declare an `@main` app entry point), so they live here as drop-in sources.
