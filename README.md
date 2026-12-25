# PinWraith iOS Wrapper

Native iOS container for the live PinWraith web app:

- **Live Web App:** https://majalen3.github.io/arsenal-pro-bowling/
- **Bundle ID:** `io.github.majalen3.pinwraith`
- **Tagline:** *Predicted approaches. Known breakpoints.*
- **Signature:** *No Frames Unfinished.*

One web codebase serves Web/PWA and iOS. This repository stays public so GitHub-hosted `macos-15` runners remain free ($0 spend, no local Mac required).

## Native Capabilities Included

- **Two-Way Apple HealthKit Plugin (`PinWraithHealthPlugin.swift`):**
  - Exposed to the live web app as `window.Capacitor.Plugins.PinWraithHealth` (`isAvailable`, `requestPermissions`, `readSessionWindow`, `writeBowlingWorkout`).
  - Strictly opt-in via `Me › Apple Health` (never prompts on first run).
  - **READ (automatic after one-time opt-in):** Per-type optional permissions for active calories, heart rate, steps, and workouts; denied/empty reads return `null` cleanly (renders `"No Apple Health data"` with zero errors and zero re-prompt loops); heart-rate line omitted when no Apple Watch is present.
  - **WRITE (automatic on End night):** Saves finished bowling nights as `HKWorkoutActivityType.bowling` workouts with duration and calories (Watch calories or labelled estimate), automatically skipping if an overlapping Watch Bowling workout already exists.
  - **Entitlement & Usage Strings:** `PinWraith/App.entitlements` (`com.apple.developer.healthkit`) + `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription` in `PinWraith/Info.plist`.
- **Wraith-Mode Launch Screen & Opaque App Icon:** `PinWraith/LaunchScreen.storyboard` (`#0B0F0D` + *Predicted approaches. Known breakpoints.*) and opaque 1024×1024 RGB `AppIcon-1024.png`.
- **Haptics & CSV/PDF Import Queue:** `Haptics.swift`, `ImportStore.swift`, and `WKAppBoundDomains` for persistent offline service worker storage.

## CI & TestFlight Pipeline (`.github/workflows/ios-testflight.yml`)

1. **Unsigned compile check (runs on every push & PR):** Builds `PinWraith.xcodeproj` on `macos-15` with `CODE_SIGNING_ALLOWED=NO` to verify Swift, HealthKit, and LaunchScreen compile cleanly without a Mac.
2. **Signed Archive & TestFlight upload (manual `workflow_dispatch` or GitHub Release):** Archives a signed `Release` IPA and uploads to TestFlight using the 7 GitHub Actions secrets documented in [docs/APP_STORE_CONNECT_KIT.md](docs/APP_STORE_CONNECT_KIT.md).

## App Store Connect Submission Kit

See [docs/APP_STORE_CONNECT_KIT.md](docs/APP_STORE_CONNECT_KIT.md) for locked-brand listing copy, App Privacy & HealthKit declarations, age-rating answers, App Review notes, fresh live iPhone screenshots, and the exact GitHub Actions secrets checklist.
