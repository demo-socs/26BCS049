# IMPLEMENTATION_PLAN.md — PawScan (Pet Food Scanner)

## 1. Goal

**App Name (Proposed):** PawScan — Pet Food Scanner  
**Statement:** An offline-first Flutter Android app (with Chrome web preview support) for dog and cat owners that scans pet food ingredient labels and guaranteed-analysis panels using on-device OCR, flags toxic/allergen/filler ingredients, evaluates suitability against each pet's profile and age/life stage, and compares protein quality and cost-efficiency across products.  
**Outcome:** Opening the app lands on a clean Material 3 dashboard showing the active pet profile, quick scan action, recent scan safety summaries, and bottom navigation across core workflows. Users can create dog/cat profiles, scan or paste label text offline, inspect color-coded ingredient warnings and suitability scores, compare protein and price metrics side by side, and browse/filter saved scan history — all persisted locally with zero login or backend required.

---

## 2. Screens & Navigation

### Bottom Navigation Bar (4 destinations, matching existing `IndexedStack` + `NavigationBar` shell)
1. **Home** (`DashboardScreen`) — Active pet selector, quick "Scan Food Label" hero CTA, summary metrics (scans count, warnings flagged, best value product), recent scans list, and theme toggle shortcut.
2. **Scan** (`ScanScreen`) — Capture label photo (camera/gallery) for on-device OCR or paste/edit label text manually; input bag weight, price, and optional guaranteed analysis fields; run analysis and save to history.
3. **Compare** (`CompareScreen`) — Select 2–3 scanned/saved products to compare side by side on crude protein %, dry-matter protein %, fat/fiber/moisture, price per kg, price per 100g of protein, and safety rating.
4. **Pets** (`PetsScreen`) — Manage dog and cat profiles (add/edit/delete/set active) with species, breed (optional), age/life stage, weight, and known allergies/sensitivities.

### Secondary / Pushed Screens
- **History** (`HistoryScreen`, accessed from Home "View all" or AppBar action) — Full searchable, filterable scan history (by species, pet profile, safety status, favorites) with delete/clear actions.
- **Scan Result Detail** (`ScanResultScreen`) — Overall suitability score & badge, life-stage/age match, species mismatch alert, categorized ingredient warnings (Toxic / Avoid / Caution / Info), guaranteed-analysis breakdown (as-fed vs. dry-matter protein), price metrics, and "Re-check for another pet" selector.
- **Ingredient Warning Guide** (`GuideScreen`, accessed from Home/Result info icon) — Searchable offline reference of common dog & cat toxic ingredients, allergens, fillers, and AAFCO life-stage basics.
- **Add / Edit Pet Form** (`PetFormScreen`) — Validated form for creating or editing a dog/cat profile with multi-select allergy chips and automatic life-stage calculation from age.
- **Settings Sheet / Screen** (`SettingsScreen`, optional modal/screen) — Theme mode (System / Light / Dark), currency symbol (default `₹` / configurable), and clear local data with confirmation.

---

## 3. Data Model & Offline-First Persistence

### Core Models (`lib/models/`)
- **`PetProfile`**: `id`, `name`, `species` (`dog` | `cat`), `breed`, `ageMonths`, `weightKg`, `lifeStage` (computed: `puppy`/`kitten`, `adult`, `senior`), `allergies` (`List<String>`), `healthNotes`, `isActive`, `createdAt`.
- **`IngredientRule`**: `id`, `name`, `aliases` (`List<String>`), `category` (`toxic` | `allergen` | `additive` | `filler` | `beneficial`), `severity` (`critical` | `high` | `medium` | `low` | `info`), `appliesTo` (`both` | `dog` | `cat`), `summary`, `recommendation`.
- **`IngredientFlag`**: `matchedTerm`, `rule` (`IngredientRule`), `isPetAllergyMatch` (`bool`).
- **`NutritionMetrics`**: `crudeProteinPct`, `crudeFatPct`, `crudeFiberPct`, `moisturePct`, `dryMatterProteinPct` (computed: `crudeProtein / (100 - moisture) * 100`), `dryMatterFatPct` (computed).
- **`PriceMetrics`**: `price`, `currency`, `weightKg`, `pricePerKg` (computed), `pricePer100gProtein` (computed when protein % and weight/price are provided).
- **`ScanRecord`**: `id`, `productName`, `brand`, `targetSpecies` (`dog` | `cat` | `unknown`), `targetLifeStage` (`puppy_kitten` | `adult` | `senior` | `all_stages` | `unknown`), `rawLabelText`, `parsedIngredients` (`List<String>`), `flags` (`List<IngredientFlag>`), `nutrition` (`NutritionMetrics`), `price` (`PriceMetrics?`), `suitabilityScore` (`0–100`), `suitabilityVerdict` (`Suitable` | `Caution` | `Not Recommended` | `Unsafe`), `evaluatedPetId` (`String?`), `isFavorite` (`bool`), `scannedAt`.

### Offline-First Storage Approach
- Use `shared_preferences` (already declared in `Source-Code/pubspec.yaml`) behind a clean `LocalStorageService` abstraction (`lib/services/local_storage_service.dart`):
  - `pawscan_pets_v1` — JSON list of `PetProfile`
  - `pawscan_scans_v1` — JSON list of `ScanRecord`
  - `pawscan_compare_ids_v1` — JSON list of selected `ScanRecord` IDs (max 3)
  - `pawscan_settings_v1` — JSON object (`themeMode`, `currencySymbol`, `defaultWeightUnit`)
- **Offline Ingredient Knowledge Base**: Bundled statically in Dart (`lib/core/ingredient_rules.dart`) — 50+ curated rules covering dog/cat toxic ingredients (xylitol, chocolate, onion, garlic, grapes/raisins, macadamia, propylene glycol, etc.), common allergens (chicken, beef, dairy, wheat, soy, corn), artificial additives/preservatives (BHA, BHT, ethoxyquin, artificial colors), and fillers vs. quality protein indicators.
- **On-Device OCR**: `google_mlkit_text_recognition` + `image_picker` (runs 100% on-device on Android with no API key or internet). Includes a **Manual Paste / Edit Text** flow so scanning also works seamlessly in Chrome web preview (`flutter run -d chrome`), emulators without a camera, or when lighting is poor.
- **No login, no cloud backend, no network dependency** for core features.

---

## 4. Theme & Folder Structure

### Material 3 Theme (`lib/theme/app_theme.dart`)
- **Light & Dark modes** (`ThemeMode.system` default, user toggleable).
- Seed color: warm teal/emerald (`#177B86`, preserving existing template seed) paired with semantic safety colors:
  - Safe / Suitable: green (`#2E7D32`)
  - Caution: amber (`#ED6C02`)
  - Avoid / High Risk: deep orange/red (`#D84315`)
  - Toxic / Critical: crimson (`#B71C1C`)
- Rounded Material 3 cards (`borderRadius: 20`), generous spacing, accessible contrast, and clear status badges/chips (never color-only — always paired with icon + text label).

### `Source-Code/lib/` Folder Structure (preserving existing template layout)
```text
Source-Code/lib/
├── main.dart                         # App entry point, initializes storage/state
├── app.dart                          # MaterialApp, ThemeMode, IndexedStack + NavigationBar
├── core/
│   ├── constants.dart                # Storage keys, defaults, thresholds, AAFCO minimums
│   └── ingredient_rules.dart         # Curated offline dog/cat ingredient warning rules
├── models/
│   ├── pet_profile.dart              # PetProfile + Species + LifeStage enums
│   ├── ingredient_flag.dart          # IngredientRule + IngredientFlag models
│   ├── nutrition_metrics.dart        # NutritionMetrics + PriceMetrics models
│   └── scan_record.dart              # ScanRecord + SuitabilityVerdict
├── services/
│   ├── local_storage_service.dart    # SharedPreferences JSON CRUD
│   ├── ocr_service.dart              # On-device ML Kit OCR wrapper + web fallback
│   ├── label_parser_service.dart     # Parses ingredients, protein/fat/fiber/moisture, species/stage
│   └── analyzer_service.dart         # Ingredient matching, allergy check, age/suitability scoring
├── providers/
│   └── app_state.dart                # ChangeNotifier managing pets, scans, compare list, settings
├── routes/
│   └── app_routes.dart               # Named route helpers / modal navigation helpers
├── theme/
│   └── app_theme.dart                # Material 3 light & dark ThemeData + semantic status colors
├── utils/
│   ├── formatters.dart               # Currency, weight, %, date formatting helpers
│   └── sample_data.dart              # Optional sample label texts & seed demo scans
├── widgets/
│   ├── safety_badge.dart             # Icon + label suitability/severity pill
│   ├── pet_avatar_chip.dart          # Active pet selector chip
│   ├── metric_tile.dart              # Compact stat/nutrition metric card
│   ├── ingredient_flag_tile.dart     # Expandable warning explanation row
│   └── empty_state.dart              # Consistent empty state placeholder
└── screens/
    ├── dashboard_screen.dart         # Home tab
    ├── scan_screen.dart              # Scan/OCR + manual entry tab
    ├── scan_result_screen.dart       # Detailed analysis & re-check screen
    ├── compare_screen.dart           # Protein & price comparison tab
    ├── pets_screen.dart              # Pet profiles tab
    ├── pet_form_screen.dart          # Add/edit pet profile form
    ├── history_screen.dart           # Searchable/filterable scan history
    └── guide_screen.dart             # Offline ingredient warning guide
```

---

## 5. Planned Dependencies (`Source-Code/pubspec.yaml`)

- **Already present:** `material_ui: ^1.14.0`, `shared_preferences: ^2.5.3`, `flutter_lints: ^6.0.0`, `flutter_launcher_icons: ^0.14.3`
- **To add (when approved in M2/M3):**
  - `image_picker` — camera/gallery photo selection on Android
  - `google_mlkit_text_recognition` — offline on-device OCR on Android (wrapped with graceful fallback on web)
  - `provider` (optional) — or use built-in `ChangeNotifier` + `ListenableBuilder` to keep dependencies minimal
- **Android permissions (`AndroidManifest.xml`):** `CAMERA` permission (runtime handled by `image_picker`).

---

## 6. Milestones (M1 – M6)

| Milestone | Scope / Deliverables | Screenshot | Verification |
|---|---|---|---|
| **M1 — Foundation, Models & Offline Storage** | Core constants, enums, models (`PetProfile`, `ScanRecord`, `IngredientFlag`, `NutritionMetrics`, `PriceMetrics`), `ingredient_rules.dart`, `LocalStorageService`, `AppState`, semantic theme tokens, and updated 4-tab shell (`Home`, `Scan`, `Compare`, `Pets`). | `assets/screenshots/01-home-shell.png` | `flutter analyze` (0 errors), unit tests for JSON serialization & life-stage calculation. |
| **M2 — Pet Profiles & Age/Life-Stage Logic** | `PetsScreen` + `PetFormScreen`: add/edit/delete dog & cat profiles, allergy chips, automatic life-stage calculation (Puppy/Kitten, Adult, Senior), set active pet, persist offline, reflect active pet on Home. | `assets/screenshots/02-pet-profiles.png` | `flutter analyze`, widget/unit tests for profile CRUD & active-pet persistence. |
| **M3 — Label Parser, Warning Engine & Suitability Scoring** | `LabelParserService` (extracts ingredients, guaranteed analysis %, target species/stage) and `AnalyzerService` (toxic/allergen/additive/filler detection, species mismatch, pet allergy match, age suitability score 0–100). Include `GuideScreen` offline reference. | `assets/screenshots/03-ingredient-guide.png` | `flutter analyze`, thorough unit tests covering toxic ingredients, cat taurine/species mismatch, allergy flags, dry-matter protein math. |
| **M4 — OCR Scan Flow & Result Detail Screen** | `OcrService` (Android camera/gallery via `image_picker` + `google_mlkit_text_recognition`, clean manual paste/edit fallback for web), `ScanScreen` form (bag weight, price, nutrition overrides, sample label loader), and `ScanResultScreen` with color-coded warnings, breakdown, and "Re-check for another pet". | `assets/screenshots/04-scan-and-result.png` | `flutter analyze`, widget tests for scan form validation, sample scan analysis, and result rendering. |
| **M5 — Protein & Price Comparison** | `CompareScreen`: pick 2–3 saved products side by side, highlight best dry-matter protein %, lowest price/kg, lowest price per 100g protein, and safest match for the active pet; persist shortlist offline. | `assets/screenshots/05-protein-price-compare.png` | `flutter analyze`, unit tests for price/protein comparison math & tie/missing-value handling, widget test for comparison matrix. |
| **M6 — History, Filters, Theme Polish & Final QA** | `HistoryScreen` with search, species/verdict/favorite filters, swipe/button delete, clear all confirmation; light/dark theme toggle + currency setting; Home dashboard summary stats; end-to-end polish. | `assets/screenshots/06-history-and-darkmode.png` | `flutter analyze` (0 errors), full `flutter test` suite passing, release APK/AAB readiness check (Step 5). |

---

## 7. Verification Strategy

At every milestone:
1. Run `flutter analyze` inside `Source-Code/` — must report **0 errors**.
2. Run `flutter test` inside `Source-Code/` — all unit and widget tests must pass.
3. Run app in Chrome (`flutter run -d chrome --web-port=8080`) and capture one real screenshot into `assets/screenshots/NN-short-name.png`.
4. List changed files and pause for commit checkpoint approval (`Commit these files?`).

---

## 8. Risks & Open Questions

1. **Template project name / package ID**: `Source-Code/` is currently named `rainwater_calculator` (`com.example.rainwater_calculator`). Should we keep the existing package name to preserve template configuration, or rename it to `petfood_scanner` / `com.example.petfood_scanner`?
2. **Android OCR vs. Web preview**: `google_mlkit_text_recognition` works offline on **Android/iOS only** — it cannot run in Chrome web. The plan handles this with a graceful web fallback (manual paste/edit + sample label loader) while keeping full camera/gallery OCR on Android.
3. **Rule-based nutrition/safety disclaimer**: Ingredient rules and suitability scores are **informational heuristics** based on common veterinary/AAFCO references, not veterinary medical advice. UI will include a brief disclaimer in the result screen and guide.
4. **Guaranteed analysis variations**: Some pet food labels omit moisture % or price/weight. Dry-matter protein defaults moisture to typical ranges (10% dry / 78% wet) **only when flagged as estimated**, or shows "N/A" when unavailable.
5. **Repo setup items from Step 1**:
   - Unresolved merge conflicts in `setup/AGENTS.md`, `setup/COMMIT_COMMAND.md`, and `setup/README.md` should be resolved before running automated commits.
   - Python is not currently callable (Windows Store alias), so `update_changelog.py` cannot run until Python is installed or changelog updates are done manually.
   - Keep working inside `DEMOAPP/greatest/` (its own Git repo with `origin` configured).
