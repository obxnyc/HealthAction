# HealthAction

A personal fitness accountability app for an aggressive cut — 215 → 196 lbs.
Native **SwiftUI + HealthKit**, dark scoreboard aesthetic, everything stored
locally on device.

Built for iPhone (iOS 17+). No account, no server — your data lives in a JSON
file in the app's Documents directory and persists across launches.

---

## Open & run it (5 minutes, needs a Mac)

1. On your Mac, install **Xcode 16** or newer from the App Store.
2. Clone this branch and open the project:
   ```bash
   git clone <this repo> && cd HealthAction
   open HealthAction.xcodeproj
   ```
3. In Xcode, select the **HealthAction** scheme, then in
   **Signing & Capabilities**:
   - Set **Team** to your personal Apple ID (Xcode ▸ Settings ▸ Accounts ▸ add
     your Apple ID if needed). A free account is fine for running on your own
     phone.
   - The bundle id defaults to `com.obxnyc.HealthAction`. If Xcode says it's
     taken, change it to anything unique (e.g. `com.<yourname>.HealthAction`).
   - **HealthKit** is already declared in `HealthAction.entitlements`. If the
     capability shows a warning, click **+ Capability** and add **HealthKit**.
4. Plug in your iPhone, pick it as the run destination, and press **⌘R**.
   - First run on a device: on the iPhone, trust the developer profile under
     **Settings ▸ General ▸ VPN & Device Management**.
5. On launch the app asks for Health access — allow **Steps** (read) and
   **Weight** (read/write). Steps and your latest weight sync automatically. If
   you deny, everything still works with manual entry.

> HealthKit only returns real step/weight data on a **physical iPhone**, not the
> Simulator. The rest of the app runs fine in the Simulator for a quick look.

---

## What's in it

| Area | Where |
|------|-------|
| Weigh-in hero (current vs 196, lbs to go, % there, progress bar) | `Views/DashboardView.swift`, `Views/WeighInSheet.swift` |
| Daily check-in (workout + 4 habits + note) | `Views/DashboardView.swift` |
| Food & macro log (targets, remaining, bars) | `Views/FoodLogView.swift` |
| Add food: saved library, Open Food Facts search, **barcode scan**, custom | `Views/AddFoodView.swift`, `Views/BarcodeScannerView.swift`, `Store/FoodDatabase.swift` |
| Steps ring vs 10k goal | `Views/DashboardView.swift` |
| Streaks + scoreboard | `Store/AppStore.swift` |
| Weight trend chart with 196 goal line | `Views/TrendView.swift` |
| History log + tap-to-edit any day | `Views/HistoryView.swift`, `Views/DayEditorView.swift` |
| Mifflin-St Jeor estimator + editable targets | `Views/SettingsView.swift`, `Models/Estimator.swift` |
| HealthKit sync (steps read, weight read/write) | `Store/HealthKitManager.swift` |
| Local persistence (JSON in Documents) | `Store/AppStore.swift` |

The estimator reproduces the plan's numbers exactly: at 215 lb / 32 / 6'0.5" /
moderately active with a 1.5 lb/week pace it yields ~3,055 maintenance → 2,300
cal, 215 g protein, 190 g carbs, 75 g fat. Change any stat to recompute, and
every target stays hand-editable in **Profile & Targets** (gear icon on Today).

---

## Project layout

```
HealthAction/
├─ HealthActionApp.swift        App entry, dark chrome, dependency injection
├─ Models/                      Value types: DayRecord, Profile, Food, Estimator…
├─ Store/                       AppStore (persistence + scoreboard), HealthKit, FoodDatabase
├─ Theme/                       Colors, fonts, card styling
├─ Views/                       All screens + reusable components
├─ Assets.xcassets/            App icon slot + gold accent color
└─ HealthAction.entitlements    HealthKit entitlement
```

The Xcode project uses **synchronized file groups** (Xcode 16+), so any Swift
file you drop into `HealthAction/` is picked up automatically — no need to fiddle
with `project.pbxproj`.

### Add an app icon
Drop a 1024×1024 PNG onto the **AppIcon** slot in `Assets.xcassets` in Xcode.
Until then it builds with a blank icon (just a warning).
