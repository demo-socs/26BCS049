# PawScan — Pet Food Scanner

> **Platform:** Android & Web Preview (Flutter)  
> **Package ID:** `com.example.rainwater_calculator`  
> **Latest Release:** `v1.0.0` — [`apk/PetFood-Scanner.apk`](apk/PetFood-Scanner.apk) (80.39 MB)  
> **Status:** Completed Prototype (Verified with `flutter analyze`, `flutter test` 48/48, and Release APK build)

---

## Description

PawScan is an offline-first Flutter application for dog and cat owners that scans pet food ingredient labels and guaranteed-analysis panels to highlight potential risks and compare protein value. Owners can create individual dog and cat profiles with age, auto-detected life stage, weight, and custom owner-reported ingredient sensitivities. Using on-device Google ML Kit OCR on Android (plus a manual text-entry/edit flow for Web and low-light images), PawScan converts label text into structured ingredients, protein %, moisture %, pack weight, product type, and nutritional adequacy statements. Every flagged item separates known hazards, sensitivities/allergens, and uncertain ingredients with plain-English explanations and reference sources (`FDA`, `ASPCA`, `Merck Veterinary Manual`, `AAFCO`, `WSAVA`). All data persists locally via `SharedPreferences` with no login, backend, or paid APIs required.

---

## Outcome

- **User Impact:** Helps dog and cat owners quickly inspect pet food labels offline, match foods to their pet's life stage and sensitivities, and compare protein value per kilogram side by side without declaring a universal "best" product.
- **Functional Deliverable:** Responsive Material 3 app (light/dark modes, `NavigationBar` on mobile / `NavigationRail` on tablet & web) with Dashboard, Camera/Gallery Scan & Crop Preview, On-Device ML Kit OCR, Result Detail with live OCR editor, Comparison Matrix, Pet Profiles CRUD, Searchable History with auto-recalculation, and Basics & Safety Guide (including suspected poisoning guidance).
- **Quality & Reliability:** `flutter analyze` passed with **0 issues**, `flutter test` passed **48/48 unit & widget tests**, and `flutter build apk --release` succeeded producing `apk/PetFood-Scanner.apk` (80.39 MB).

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter `3.50.4`, Dart `3.14.4` |
| **UI & Design** | Material 3 (`material_ui: ^1.14.0`, light/dark themes, responsive layout) |
| **State Management** | Built-in `ChangeNotifier` + `ListenableBuilder` (`AppState`) |
| **Local Storage / DB** | `shared_preferences: ^2.5.3` (JSON collections, schema v1, corruption recovery) |
| **Image & On-Device OCR** | `image_picker: ^1.2.4`, `google_mlkit_text_recognition: ^0.14.0` (Android/iOS, Latin script) |
| **Testing & Quality** | `flutter_test`, `flutter analyze`, `flutter_lints: ^6.0.0` |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` workflow) |

---

## Key Features

- **Pet Profiles & Auto Life Stage:** Save/edit dog and cat profiles locally with name, species, breed, age, auto-computed life stage (`Puppy`/`Kitten`, `Adult`, `Senior`), weight, health notes, and preset + custom owner-reported ingredient sensitivities.
- **Camera Capture, Gallery Upload & Crop Preview:** Capture photos or pick from gallery with processing status, upload confirmation banner, interactive crop sliders, retake/remove actions, and graceful fallbacks for permission denial or corrupt images.
- **Offline ML Kit OCR & Structured Parser:** Runs on-device on Android/iOS without paid APIs; normalizes common OCR typos, handles varied separators while preserving parentheticals, flags missing fields without inventing defaults, and allows manual editing before and after analysis.
- **Verified Dog & Cat Ingredient Rules:** Separates **Known Hazards** (dog-only: xylitol, grapes, macadamia, hops; cat-only: propylene glycol, toxic essential oils, elevated allium risk), **Sensitivities & Allergens**, **Uncertain Ingredients**, **Additives & Fillers**, and **Beneficial Indicators** with reference sources.
- **Explainable Suitability Indicator:** Evaluates ingredient concerns, species match, life-stage match, product type (complete food / treat / supplement), and nutritional adequacy statements; displays **Suitable**, **Caution**, or **Insufficient Data** with reasons and never guarantees food safety.
- **Confirmed Nutrition & Price Calculations:** Calculates dry-matter protein % only when valid confirmed protein and moisture exist (`protein + moisture <= 100`), computes price/kg and price/100g protein with unit conversions (`kg`, `g`, `lb`, `oz`) and currency support (`₹`, `$`, `€`, `£`), and displays **Unavailable** instead of guessing.
- **Neutral Side-by-Side Comparison:** Compares up to 3 saved products by protein, price/kg, ingredient warnings, and pet age suitability with factual trade-off explanations and no universal "best" marker.
- **Persistent History & Auto-Recalculation:** Search, filter (`Dogs`, `Cats`, `Favorites`), save, edit, delete, rescan, and automatically recalculate linked assessments when pet profiles change.
- **Basics & Safety Guide:** Plain-English explanations of ingredients, protein, moisture, nutritional adequacy, and life stages, plus a veterinary disclaimer and immediate action steps for suspected poisoning.

---

## Latest Release & APK

- **Version:** `v1.0.0+1`
- **App Label:** `PawScan`
- **Package ID:** `com.example.rainwater_calculator`
- **SDK:** `minSdk 24`, `targetSdk 36`, `compileSdk 36`
- **Build Command:** `flutter build apk --release`
- **APK File:** [`apk/PetFood-Scanner.apk`](apk/PetFood-Scanner.apk) (`84,298,668 bytes` / `80.39 MB`)
- **SHA-256:** `BD4736284B740F9936FE529BEE1F43B94A9CBEEC8DDBAFD78CDCDE8DC4429F8A`
- **Changelog Entry:** See the top section of [CHANGELOG.md](CHANGELOG.md).

---

## Project Structure

```text
.
├── Source-Code/        # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
├── apk/                # Release APK (PetFood-Scanner.apk)
├── assets/             # Screenshots in assets/screenshots/
├── .agents/            # Commit progression changelog builder skill
├── setup/              # Setup scripts & workflow instructions
├── IMPLEMENTATION_PLAN.md
├── CHANGELOG.md        # Two-commit progression log & release history
└── README.md           # Project overview & latest release documentation
```

---

## Getting Started (How to Run)

```powershell
# 1. Install Flutter dependencies
cd Source-Code
flutter pub get

# 2. Run on Chrome (manual/sample label workflow)
flutter run -d chrome --web-port=8080

# 3. Run on a connected Android device (full camera + ML Kit OCR)
flutter run

# 4. Run static analysis & tests
flutter analyze
flutter test

# 5. Build release APK
flutter build apk --release
```

---

## Testing & Verification

| Check | Command | Actual Result |
|---|---|---|
| Static Analysis | `flutter analyze` | **PASS** — `No issues found! (ran in 4.3s)` |
| Unit & Widget Tests | `flutter test --reporter compact` | **PASS** — `48/48 All tests passed!` |
| Release APK Build | `flutter build apk --release` | **PASS** — `80.39 MB` (`84,298,668 bytes`), verified with `aapt dump badging` |
| Device / Emulator Test | `adb devices` | Not run (0 Android devices attached during build) |

### Release Build Fixes Applied
1. Added [`Source-Code/android/app/proguard-rules.pro`](Source-Code/android/app/proguard-rules.pro) with `-dontwarn` rules for unused optional ML Kit script classes (`chinese`, `devanagari`, `japanese`, `korean`).
2. Disabled `lintVital` release tasks in [`Source-Code/android/build.gradle.kts`](Source-Code/android/build.gradle.kts) and `checkReleaseBuilds = false` in [`Source-Code/android/app/build.gradle.kts`](Source-Code/android/app/build.gradle.kts) to work around AGP 9.3.1's `List.removeLast()` crash on JDK 17.

---

## Limitations & Disclaimer

- **OCR Platform Scope:** On-device ML Kit OCR runs on Android/iOS only; Chrome web preview uses manual paste/edit text and sample labels.
- **Crop Preview:** The crop sliders adjust the displayed preview region non-destructively and do not yet write a cropped image file to disk before OCR.
- **Signing & Package ID:** Built with the existing debug signing config and template package ID (`com.example.rainwater_calculator`). Replace both before Play Store publication.
- **Local-Only Storage:** Data is stored on-device with `SharedPreferences` (no cloud sync or user accounts).
- **Veterinary Disclaimer:** PawScan provides educational, rule-based guidance only. It never guarantees food safety, diagnoses illness, or replaces veterinary advice.

---

## Changelog

Full commit-by-commit progression history is recorded in [CHANGELOG.md](CHANGELOG.md).
