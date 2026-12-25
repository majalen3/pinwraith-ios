# PinWraith — App Store Connect Submission Kit (iOS)

- **App Name:** PinWraith
- **Bundle ID:** `io.github.majalen3.pinwraith`
- **SKU:** `pinwraith-ios`
- **Primary Language:** English (U.S.)
- **Primary Category:** Sports
- **Secondary Category:** Health & Fitness *(optional)*
- **Price:** Free ($0.00, no in-app purchases, no ads, no paywalls)
- **Live Web App URL:** https://majalen3.github.io/arsenal-pro-bowling/
- **Support URL:** https://majalen3.github.io/arsenal-pro-bowling/about.html
- **Privacy Policy URL:** https://majalen3.github.io/arsenal-pro-bowling/privacy.html
- **Terms of Use URL:** https://majalen3.github.io/arsenal-pro-bowling/terms.html
- **Contact Email:** pinwraithbowling@gmail.com

---

## 1. Store Listing Copy (Locked Branding)

### App Name (max 30 chars)
`PinWraith`

### Subtitle (max 30 chars)
`Bowling Arsenal & Scoring`

### Promotional Text (max 170 chars — editable without new binary)
`Predicted approaches. Known breakpoints. Fast frame-by-frame bowling scoring, bag & arsenal tracking, lane-ready warm-ups, and optional on-device Apple Health sync.`

### Keywords (max 100 chars, comma-separated, no spaces after commas)
`bowling,arsenal,scoring,league,ball,bag,lane,spares,splits,strikes,stats,bowler,pins,average,health`

### Description
```
Predicted approaches. Known breakpoints.

PinWraith is a fast, offline-first bowling arsenal, game scoring, and league-night companion built for bowlers who want clean numbers without clutter or subscriptions.

KEY FEATURES
• Fast Frame-by-Frame Scoring — Tap pins standing or quick-tap Strike, Spare, and Miss with Wraith Mode (one-tap low-glare dark scoring header) for bright or dark alleys.
• Smart Arsenal & Bag Management — Track every ball you own (specs, coverstock, core, drilling, and surface), pack your 3-ball league bag or 6-ball tournament bag, and get clear ball-swap cues as lanes transition.
• Bowler Card & Leave Table — See your real-game average, strike %, spare %, single-pin conversion, full leave table, and private Trophy Case Marks.
• Lane-Ready Fitness (Optional) — 2-minute dynamic pre-game warm-up cards, session-based warm-up streaks (never daily guilt), 60-second between-games reset, sore-spot log, and estimated league-night activity.
• Optional Apple Health Integration — After a one-time opt-in in Me › Apple Health, PinWraith automatically reads active calories, heart rate (when an Apple Watch is worn), and steps for your bowling sessions and automatically records finished nights as Bowling workouts in Apple Health (skipping duplicates if your Watch already logged one). All Health data stays strictly on your device.
• Offline-First & Private — Works with zero signal inside any bowling center. No account required to score or track your bag, zero ads, and full JSON/CSV backup export anytime.

No Frames Unfinished.
```

### What's New in Version 1.0.0
```
Initial iOS release of PinWraith:
• Frame-by-frame scoring with one-tap Wraith Mode dark header
• Arsenal, bag packing, and ball-swap recommendations
• Bowler Card, leave table, and private Trophy Case Marks
• Optional Lane-Ready Warm-Up, session streaks, and estimated activity summary
• Optional on-device Apple Health two-way sync (reads active calories, heart rate, and steps; writes finished nights as Bowling workouts)
```

---

## 2. iPhone Screenshots (Captured from Live `v144`)

All 6 screens are captured fresh from live `v144` at both App Store required dimensions:
- **6.9" Display (`1320×2868`):** `docs/screenshots/6.9/`
- **6.7" Display (`1290×2796`):** `docs/screenshots/6.7/`
- **6.5" Display (`1242×2688`):** `docs/screenshots/6.5/`

| # | Screen | Filename | Caption |
|---|---|---|---|
| 1 | Welcome (Heritage) | `01-welcome.png` | Predicted approaches. Known breakpoints. |
| 2 | Bowl + Wraith Mode | `02-bowl-wraith.png` | One-tap Wraith Mode for low-glare lane scoring |
| 3 | Lane-Ready Warm-Up | `03-warmup.png` | 2-minute dynamic warm-up before frame 1 |
| 4 | Bag & Arsenal | `04-bag.png` | Pack your league bag and compare ball motion |
| 5 | Bowler Card (Splits + Activity) | `05-card.png` | Real-game averages, leave table, Marks & activity |
| 6 | Night Recap | `06-recap.png` | Instant night recap with activity & optional Apple Health |

---

## 3. App Privacy & HealthKit Declarations (App Store Connect)

### Does this app collect data from this app?
- **Yes** *(only if the user optionally creates an account or sends feedback; offline local use collects nothing)*.

### Data Types Collected (Optional Account / Feedback Only)
| Category | Data Type | Linked to User? | Used for Tracking? | Purpose |
|---|---|---|---|---|
| Contact Info | Email Address | Yes (only if user creates an optional account) | No | App Functionality (account sign-in & sync) |
| User Content | Other User Content (bowling event log, optional feedback notes) | Yes (only if user opts into account sync) | No | App Functionality |
| Diagnostics | Crash Data *(optional, OFF by default in Me › Privacy)* | No | No | App Functionality |

### Health & Fitness (Apple HealthKit — Apple Guideline 5.1.3)
- **Is Health & Fitness data collected (sent off-device)?** **No.**
- **Data Types Accessed On-Device (Optional, User Opt-In Only):**
  - **Read:** Active Energy Burned (`activeEnergyBurned`), Heart Rate (`heartRate`), Steps (`stepCount`), Workouts (`HKWorkoutType`) — read strictly for the active bowling session's time window to display alongside bowling stats on Night Recap and Bowler Card.
  - **Write:** Workouts (`HKWorkoutActivityType.bowling`) and Active Energy Burned (`activeEnergyBurned`) — automatically writes finished bowling nights as Bowling workouts after one-time opt-in (skipping if an overlapping Bowling workout already exists).
- **Storage & Sharing:** 100% on-device. Never transmitted to PinWraith servers, never included in account sync or backup files, never shared with third parties, and never used for advertising, marketing, or analytics.
- **Privacy Policy Alignment:** Documented in Section 1a of https://majalen3.github.io/arsenal-pro-bowling/privacy.html.
- **Info.plist Usage Strings:**
  - `NSHealthShareUsageDescription`: *"PinWraith reads your active calories, heart rate, and steps during your bowling sessions to display them alongside your games on your Night Recap and Bowler Card. Health data stays on your device."*
  - `NSHealthUpdateUsageDescription`: *"PinWraith saves completed bowling nights as Bowling workouts with duration and calories in Apple Health so your league and practice sessions count toward your activity."*

---

## 4. Age Rating Questionnaire Answers

| Question | Answer |
|---|---|
| Cartoon or Fantasy Violence | None |
| Realistic Violence | None |
| Prolonged Graphic or Sadistic Realistic Violence | None |
| Profanity or Crude Humor | None |
| Mature / Suggestive Themes | None |
| Horror / Fear Themes | None |
| Medical / Treatment Information | None *(sore-spot log is explicitly labelled "For your own bowling log only — not medical advice")* |
| Alcohol, Tobacco, or Drug Use or References | None |
| Simulated Gambling | None |
| Sexual Content and Nudity | None |
| Graphic Sexual Content and Nudity | None |
| Contests | None |
| Unrestricted Web Access | No *(WKWebView restricted via `WKAppBoundDomains` to PinWraith origin; external links open in Safari)* |
| Gambling and Contests | No |
| **Resulting Rating** | **4+** |

---

## 5. App Review Notes (Paste into App Store Connect)

```
PinWraith is an offline-first bowling scoring, arsenal, and league-night app.

1. No Sign-In Required:
   Reviewers can use every core feature without creating an account. On first launch, tap "Skip setup" or pick a hand and optionally load the built-in Example Arsenal (all example balls and example sessions are clearly badged "Example" and excluded from real stats). Account sign-in under Me › Account is strictly optional for cross-device sync.

2. Native iOS Features & HealthKit (Optional):
   - Native haptics and Files/Share-sheet CSV & PDF import support.
   - Optional two-way Apple Health integration under Me › Apple Health (OFF by default; never prompts on first launch).
   - Reviewers can test HealthKit by opening Me › Apple Health, toggling "Apple Health sync" ON, selecting any combination of per-type READ permissions (Active calories, Heart rate, Steps, Workouts) and WRITE (Bowling workouts), scoring a quick game, and tapping "End night".
   - Graceful no-Watch & denied-read handling: if no Apple Watch is paired (no heart-rate data), the heart-rate line is omitted cleanly (never "0 bpm"). If read permissions are denied or empty, the app quietly displays "No Apple Health data" without errors or re-prompt loops, and calorie display falls back to a clearly labelled session estimate.
   - All HealthKit data remains strictly on-device and is never sent to PinWraith servers (see privacy.html Section 1a).
```

---

## 6. Exact GitHub Actions Secrets Checklist (for TestFlight Upload)

Add these **7 repository secrets** in GitHub under **`majalen3/pinwraith-ios` › Settings › Secrets and variables › Actions › New repository secret**:

| # | Exact Secret Name | What to Put In It | Where to Get It |
|---|---|---|---|
| 1 | `APPLE_TEAM_ID` | Your 10-character Apple Team ID (e.g. `A1B2C3D4E5`) | Apple Developer Portal › Membership details |
| 2 | `APP_STORE_CONNECT_API_KEY_ID` | 10-character Key ID (e.g. `2X9R4HXF34`) | App Store Connect › Users and Access › Integrations › App Store Connect API › Create Key (**App Manager** role) |
| 3 | `APP_STORE_CONNECT_API_ISSUER_ID` | Issuer ID UUID (e.g. `57246542-96fe-1a63-e053-0824d011072a`) | Top of the same App Store Connect API keys page |
| 4 | `APP_STORE_CONNECT_API_PRIVATE_KEY` | Full contents of the downloaded `AuthKey_XXXX.p8` file (including `-----BEGIN PRIVATE KEY-----` and `-----END PRIVATE KEY-----`) | Downloaded once when creating the API key above |
| 5 | `IOS_DISTRIBUTION_CERT_BASE64` | Base64-encoded `.p12` Apple Distribution certificate (`base64 -i dist.p12 \| tr -d '\n'`) | Apple Developer Portal › Certificates › Create **Apple Distribution** certificate (export as `.p12`) |
| 6 | `IOS_DISTRIBUTION_CERT_PASSWORD` | Password used when exporting `dist.p12` | Chosen when creating the `.p12` export |
| 7 | `IOS_PROVISIONING_PROFILE_BASE64` | Base64-encoded `.mobileprovision` App Store Distribution profile for `io.github.majalen3.pinwraith` with **HealthKit** enabled | Apple Developer Portal › Identifiers (register `io.github.majalen3.pinwraith` + enable **HealthKit**) › Profiles › Create **App Store Connect** Distribution profile |

### How to Trigger Your First TestFlight Build (Once Secrets Are Added)
1. Register App ID `io.github.majalen3.pinwraith` with **HealthKit** capability in Apple Developer Portal and create the app record **PinWraith** in App Store Connect.
2. Add the 7 secrets above to `majalen3/pinwraith-ios`.
3. In GitHub, open **Actions › iOS Build & TestFlight › Run workflow**, set **`upload_to_testflight` = `true`**, and click **Run workflow**.
4. Once uploaded, open **App Store Connect › TestFlight**, invite your family testers, and submit for App Store Review when you're ready.
