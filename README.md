# Morsel

iOS meal logger — photograph a plate, estimate macros **on device**, save forever for **$5 once**.

## Stack

- SwiftUI (iOS 18+)
- StoreKit 2 non-consumable `com.watermelonweb.morsel.unlock`
- Sign in with Apple + CloudKit (private DB) with local SwiftData fallback
- Vision image classification → local USDA-style `Foods.json` match
- No cloud vision API

## Screens

Today macros · Snap + estimate review · Log history · Goals · $5 lifetime paywall · Account (SIWA)

## Run locally

1. Open `Morsel.xcodeproj` in Xcode 16+ / 27.
2. Select an iPhone Simulator (tested: **iPhone 17**, iOS 27.2).
3. Team: `V9P69VXGY9` (Automatic signing).
4. Scheme **Morsel** uses `Morsel/Resources/Products.storekit` for the $5 unlock.
5. Run (⌘R).

Camera is unavailable on Simulator — use **Library** on the Snap tab, or the Camera button (falls back to photo library).

### Simulator demo helpers (Debug)

Deep links: `morsel://today|snap|log|goals|account|paywall|seed`

Or write `Documents/morsel-debug.json` in the app container:

```json
{"tab":"snap"}
{"paywall":true}
{"seed":true}
```

Debug builds auto-seed three sample meals and unlock StoreKit for demos.

## Accuracy limits

On-device Vision labels are mapped to a curated nutrition library with plate-portion heuristics. Expect rough estimates — always review name, grams, and macros before saving. Mixed plates and unusual foods often fall back to a generic mixed-plate estimate.

## CloudKit / SIWA

Create the `iCloud.com.watermelonweb.morsel` container and enable Sign in with Apple on the App ID in the Apple Developer portal for device/iCloud sync. Simulator runs locally when iCloud isn’t signed in.
