# Guideline 4.2 plan (native value)

Apple's App Store Review Guideline 4.2 (Minimum Functionality), last updated 16 October 2026, requires features that elevate an app beyond a repackaged website. Approval is not knowable in advance. This wrapper is built so a later review submission can describe real native work, not a bare web view.

This document is a plan plus the code already in this repo. It is not a claim that App Review will accept the app.

## Why this is not a Capacitor JS runtime

The live PWA ships `Content-Security-Policy` with `script-src 'self'` and no build step. Capacitor's usual bridge injects a JavaScript runtime into the web view. That injection is a third-party script and would violate that policy, or force a CSP change, both of which are off limits.

This project is a PWABuilder-style native WKWebView container. It loads the live URL `https://majalen3.github.io/arsenal-pro-bowling/` and keeps the PWA's own origin, service worker, and CSP. Native features talk to the page only if the PWA later ships a first-party, same-origin `js/native-bridge.js` (example in `bridge/native-bridge.js`). Until that PWA pull request exists, native file import still works: files are queued on device, and a haptic fires when one arrives.

## Native features in this wrapper

1. **Haptics.** `Haptics.swift` plays impact or notification feedback. The native side triggers success feedback when a file is received. After the same-origin bridge ships, scoring confirms and other commit actions in the PWA can call `PinWraithNative.haptic('confirm')` without adding anything to the scoring pad layout.
2. **Files and share-sheet import.** The app registers as a viewer for CSV/text and PDF (`CFBundleDocumentTypes`). Opening or sharing a Ruby CSV or a LaneTrax PDF into PinWraith copies the file into the app's Documents/Imports folder and keeps it on the device. The future bridge exposes `pollImport` and `readImport`.
3. **Offline after first launch.** The web view uses the default website data store and `WKAppBoundDomains` (`majalen3.github.io` and the existing API host) with `limitsNavigationsToAppBoundDomains` so the PWA service worker and IndexedDB can persist. After the first successful load, a later open with no network should reuse the cached PWA, the same as the home-screen install. This still needs a real-iPhone check; it is not proven by the simulator compile.

## What a later PWA pull request must add

- Copy `bridge/native-bridge.js` to `js/native-bridge.js` in `majalen3/arsenal-pro-bowling`.
- Include it with a classic script tag (CSP-safe, no third-party host).
- Precache it and bump the service worker cache name.
- Call `PinWraithNative.haptic('confirm')` on scoring confirms and other commit actions, without adding UI to the live scoring pad.
- On Me › Import, also poll `PinWraithNative.pollImport()` and feed queued files through the existing Ruby CSV and LaneTrax PDF importers.

Do not loosen `script-src 'self'`. Do not add a build step to the PWA.

## What the owner must do before TestFlight or App Review

None of this has been started, and nothing is paid for.

1. Approve the Apple Developer Program fee (**99 USD per year**, from Apple's Program enrollment page, checked 29 November 2026) and choose individual or organization. Organization enrollment needs a legal entity, binding authority, a work email, a real website, and a D-U-N-S Number. Individuals use their legal name as the seller. Sole proprietors enroll as individuals.
2. Enroll yourself after that OK. This bot does not create the account.
3. In Apple Developer, create an App ID for `io.github.majalen3.pinwraith`, a distribution certificate, and an App Store provisioning profile.
4. Add GitHub Actions secrets later (never commit these, never paste them into chat):
   - `APP_STORE_CONNECT_KEY_ID`
   - `APP_STORE_CONNECT_ISSUER_ID`
   - `APP_STORE_CONNECT_API_KEY` (the `.p8` contents)
   - `IOS_DISTRIBUTION_CERTIFICATE_P12` (base64) and `IOS_DISTRIBUTION_CERTIFICATE_PASSWORD`
   - `IOS_PROVISIONING_PROFILE_BASE64`
5. Extend the workflow from an unsigned simulator build to a signed archive and upload to App Store Connect. A signed IPA is not produced by the current workflow, because there is no enrollment and no certificate.
6. Install a TestFlight build on a real iPhone. Confirm offline reopen, haptics, and Files / share-sheet import of a Ruby CSV and a LaneTrax PDF after the PWA bridge has shipped.
7. Submit for App Review only when you say go. Review notes should describe the three native features above, not "a website wrapper." Approval is not assumed.

No Mac is required. Signed builds would use the same public-repo GitHub-hosted macOS runners, which are free and unlimited on public repositories. If this repo were made private, macOS minutes would be billed after the plan's included amount.
