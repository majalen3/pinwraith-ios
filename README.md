# PinWraith iOS wrapper

A native WKWebView container for the live PinWraith PWA:

https://majalen3.github.io/arsenal-pro-bowling/

Bundle ID: `io.github.majalen3.pinwraith`

This repository lives **outside** the PWA repo. It does not copy, bundle, or rebuild the PWA, and it does not change the PWA's Content-Security-Policy or no-build-step rule. The wrapper is public so GitHub-hosted macOS runners stay free (private-repo macOS minutes would be billed after included amounts, and no spend was approved).

Capacitor was considered and not used: its JavaScript bridge would inject a third-party script into the page and conflict with `script-src 'self'`. This project follows the PWABuilder-style native container approach instead. See [docs/GUIDELINE_4_2.md](docs/GUIDELINE_4_2.md).

## What already works in CI

The `Unsigned iOS simulator build` workflow runs on `macos-15` and:

1. Builds `PinWraith.xcodeproj` for the iOS Simulator.
2. Sets `CODE_SIGNING_ALLOWED=NO`, so no Apple certificate or account is required.
3. Uploads the unsigned `PinWraith.app` as an artifact.

That proves the wrapper compiles without a local Mac. It is not a store IPA and cannot be installed on a physical iPhone.

## Native value already in the project

- Haptics on a received import, and a message-handler API for later in-app confirms.
- Files and share-sheet / Open In registration for CSV and PDF, queued on device.
- App-bound domains so the PWA service worker can persist for offline use after the first load.

A first-party bridge example lives at `bridge/native-bridge.js`. It is not in the live PWA yet.

## What the owner must do later

See [docs/GUIDELINE_4_2.md](docs/GUIDELINE_4_2.md) for the Apple Developer Program fee (99 USD/year), certificates, secrets, TestFlight, and review notes. None of those steps have been started.
