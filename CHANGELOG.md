# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [Final Release v1.0.0] - 2026-12-31 15:57:14 IST

- **Progression**: `e9308bb` --> `383607f` --> `Final Release v1.0.0`
- **Old Commit Hash**: `383607f`
- **Timestamp (IST)**: `2026-12-31 15:57:14 IST`
- **Commit Message**: `release(v1.0.0): build PetFood-Scanner.apk, fix R8/lintVital, update README and CHANGELOG`

### Progression Summary
Built and verified the release Android APK (`flutter build apk --release`) saved at `apk/PetFood-Scanner.apk` (`84,298,668 bytes` / `80.39 MB`, SHA-256 `BD4736284B740F9936FE529BEE1F43B94A9CBEEC8DDBAFD78CDCDE8DC4429F8A`).
Added `Source-Code/android/app/proguard-rules.pro` (`-dontwarn` for unused optional ML Kit scripts) and disabled JDK-17-incompatible AGP 9.3.1 `lintVital` release tasks in `android/build.gradle.kts` and `android/app/build.gradle.kts`.
Verified APK metadata via `aapt dump badging` (`com.example.rainwater_calculator`, label `PawScan`, `minSdk 24`, `targetSdk 36`, `CAMERA` permission).
Updated `README.md` and `CHANGELOG.md` with actual build, analyze (0 issues), and test (48/48 passing) results.

### Keylogger Report
Five session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), `2026-12-31__14-09-49.log` (2,270 bytes), and `2026-12-31__15-00-54.log` (1,190 bytes).
Raw keylogger log contents were not read, displayed, or staged (excluded by `.gitignore` and privacy safeguards).

---

## [e9308bb] - 2026-12-31 15:38:24 IST

- **Progression**: `a89da69` --> `870b81e` --> `e9308bb`
- **Old Commit Hash**: `870b81e`
- **New Commit Hash**: `e9308bb`
- **Timestamp (IST)**: `2026-12-31 15:38:24 IST`
- **Commit Message**: `fix(qa): fix NavigationRail theme context, sample unit reset, and app labels`

### Progression Summary
Ran full `flutter analyze`, `flutter test`, and `flutter pub outdated` checks across the PawScan project.
Fixed `NavigationRail.leading` icon color in `lib/app.dart` to read the `MaterialApp` theme via `Builder` instead of the outer context.
Fixed `ScanScreen._loadSample` to reset `_weightUnit` to `WeightUnit.kg` and clear stale inline errors when loading sample labels.
Updated user-facing app labels in `AndroidManifest.xml`, `web/index.html`, and `web/manifest.json` from `rainwater_calculator` to `PawScan` while preserving the package ID.

### Keylogger Report
Five session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), `2026-12-31__14-09-49.log` (2,270 bytes), and `2026-12-31__15-00-54.log` (1,067 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [a89da69] - 2026-12-31 15:10:16 IST

- **Progression**: `e43e9c8` --> `d369acf` --> `a89da69`
- **Old Commit Hash**: `d369acf`
- **New Commit Hash**: `a89da69`
- **Timestamp (IST)**: `2026-12-31 15:10:16 IST`
- **Commit Message**: `test(nav): add end-to-end navigation flow widget test across all screens`

### Progression Summary
Added `test/navigation_flow_test.dart` exercising full navigation across `Home`, `Scan`, `Compare`, `Pets`, `Guide`, and `History`.
Executed the entire unit & widget test suite covering OCR parsing, ingredient warnings (dog & cat rules), age suitability, protein calculations, price per kg, error handling, storage, and navigation.
Verified `flutter analyze` (0 issues) and `flutter test --reporter expanded` (48/48 passing).

### Keylogger Report
Five session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), `2026-12-31__14-09-49.log` (2,270 bytes), and `2026-12-31__15-00-54.log` (428 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [e43e9c8] - 2026-12-31 15:07:34 IST

- **Progression**: `ff3c14e` --> `29373f5` --> `e43e9c8`
- **Old Commit Hash**: `29373f5`
- **New Commit Hash**: `e43e9c8`
- **Timestamp (IST)**: `2026-12-31 15:07:34 IST`
- **Commit Message**: `fix(resilience): handle camera denial, blurry/OCR failure, invalid inputs, and storage errors`

### Progression Summary
Added crash-proof local storage wrappers (`lastError`, `clearError`, `_runStorageOp`) in `AppState` and surfaced an inline database error banner in `ScanScreen`.
Handled camera/gallery permission denials, empty/corrupted images (`LabelImagePreview` `errorBuilder`), and blurry/unreadable OCR failures with an inline error card providing **Retry**, **Gallery**, and **Enter manually** actions.
Added strict validation for missing label text and invalid numeric inputs (negative price/weight, out-of-range protein/moisture %, `protein + moisture > 100`).
Added `test/error_handling_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (47/47 passing).

### Keylogger Report
Five session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), `2026-12-31__14-09-49.log` (2,270 bytes), and `2026-12-31__15-00-54.log` (390 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [ff3c14e] - 2026-12-31 15:02:03 IST

- **Progression**: `c400f06` --> `041ca91` --> `ff3c14e`
- **Old Commit Hash**: `041ca91`
- **New Commit Hash**: `ff3c14e`
- **Timestamp (IST)**: `2026-12-31 15:02:03 IST`
- **Commit Message**: `feat(guide): add nutrition basics, vet disclaimer, and suspected poisoning guidance`

### Progression Summary
Rebuilt `GuideScreen` into a two-tab offline learning hub: **Basics & Safety** and **Ingredient Rules**.
Added plain-English explanations for **Ingredients**, **Protein (Crude vs. Dry-Matter)**, **Moisture**, **Nutritional Adequacy**, and **Life Stages**.
Included a prominent **Veterinary advice disclaimer** and an emergency **Suspected poisoning? Act immediately** card.
Added `test/guide_screen_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (44/44 passing).

### Keylogger Report
Five session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), `2026-12-31__14-09-49.log` (2,270 bytes), and `2026-12-31__15-00-54.log` (35 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [c400f06] - 2026-12-31 14:59:54 IST

- **Progression**: `902ce37` --> `db7db9c` --> `c400f06`
- **Old Commit Hash**: `db7db9c`
- **New Commit Hash**: `c400f06`
- **Timestamp (IST)**: `2026-12-31 14:59:54 IST`
- **Commit Message**: `feat(history): add edit/rescan actions and auto-recalculate on pet profile changes`

### Progression Summary
Updated `AppState.upsertPet` and `AppState.deletePet` to automatically recalculate and persist assessments for any saved scans linked to the modified or deleted pet profile.
Added `recalculateAllScans()` and `rescanRecord(scanId)` to re-evaluate saved products against the latest ingredient rules and pet profiles.
Added a **Product actions** menu (**Save/Unsave**, **Edit name / brand**, **Rescan**, **Delete**) and a **Recalculate all** AppBar action in `HistoryScreen`.
Added `test/history_recalc_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (43/43 passing).

### Keylogger Report
Four session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), and `2026-12-31__14-09-49.log` (2,270 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [902ce37] - 2026-12-31 14:56:36 IST

- **Progression**: `ca7adb2` --> `fab4a26` --> `902ce37`
- **Old Commit Hash**: `fab4a26`
- **New Commit Hash**: `902ce37`
- **Timestamp (IST)**: `2026-12-31 14:56:36 IST`
- **Commit Message**: `feat(compare): compare protein, price/kg, warnings, and pet age with neutral trade-off summary`

### Progression Summary
Rebuilt `CompareScreen` to compare up to 3 saved foods side by side on assessment verdict, **pet age suitability**, suitability score, dry-matter/crude protein, moisture, price/kg, price per 100g protein, and ingredient warnings.
Removed `★` winner markers and added a **Key differences & trade-offs** explanation card summarizing protein, price/kg (respecting different currencies without guessing conversions), warning counts, and active pet age matches.
Added an explicit note that there is no universal best food.
Added `test/compare_screen_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (40/40 passing).

### Keylogger Report
Four session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), and `2026-12-31__14-09-49.log` (2,039 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [ca7adb2] - 2026-12-31 14:51:41 IST

- **Progression**: `7a71745` --> `9bba349` --> `ca7adb2`
- **Old Commit Hash**: `9bba349`
- **New Commit Hash**: `ca7adb2`
- **Timestamp (IST)**: `2026-12-31 14:51:41 IST`
- **Commit Message**: `feat(price): add WeightUnit conversions, currency picker, and Unavailable price states`

### Progression Summary
Added `WeightUnit` (`kg`, `g`, `lb`, `oz`) with exact `toKg` conversion, `PriceMetrics.fromUnit`, `isValid`, and JSON persistence for `originalWeight` and `originalUnit` alongside `currency`.
Added currency selector and weight-unit dropdowns to `ScanScreen` with live calculated price/kg preview showing **Unavailable** when price or weight is missing/invalid.
Updated `ScanResultScreen` to use each record's saved currency and display **Unavailable** instead of guessing missing price metrics.
Added `test/price_metrics_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (39/39 passing).

### Keylogger Report
Four session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), and `2026-12-31__14-09-49.log` (1,826 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [7a71745] - 2026-12-31 14:48:26 IST

- **Progression**: `d0ac3a8` --> `5204f28` --> `7a71745`
- **Old Commit Hash**: `5204f28`
- **New Commit Hash**: `7a71745`
- **Timestamp (IST)**: `2026-12-31 14:48:26 IST`
- **Commit Message**: `feat(nutrition): calculate dry-matter protein only from confirmed valid data and label missing fields`

### Progression Summary
Updated `NutritionMetrics` to stop inventing default moisture percentages; `dryMatterProteinPct` and `dryMatterFatPct` now compute strictly when confirmed valid protein/fat and moisture values exist (`0 <= moisture < 100`, `protein + moisture <= 100`).
Added `hasConfirmedProtein`, `hasConfirmedMoisture`, `hasValidDryMatterInputs`, and `missingNutritionFields` helpers.
Updated `ScanResultScreen` and `CompareScreen` to label every metric clearly as **Confirmed**, **Calculated**, or **Missing** (with a missing nutrition summary line when fields are absent).
Added `test/nutrition_metrics_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (36/36 passing).

### Keylogger Report
Four session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), and `2026-12-31__14-09-49.log` (1,705 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [d0ac3a8] - 2026-12-31 14:26:53 IST

- **Progression**: `9b0ca30` --> `6384769` --> `d0ac3a8`
- **Old Commit Hash**: `6384769`
- **New Commit Hash**: `d0ac3a8`
- **Timestamp (IST)**: `2026-12-31 14:26:53 IST`
- **Commit Message**: `feat(indicator): add explainable SuitabilityIndicator with reasons and safety disclaimer`

### Progression Summary
Created `SuitabilityIndicator` widget showing **Suitable**, **Caution** (with reason nuance), or **Insufficient Data** alongside structured pass/warn/fail/unknown checks for ingredient concerns, species match, life-stage match, and nutritional adequacy.
Used accessible `Text.rich` formatting and included an explicit disclaimer that the indicator never guarantees food safety.
Integrated `SuitabilityIndicator` into `ScanResultScreen` and added `test/suitability_indicator_test.dart`.
Verified `flutter analyze` (0 issues) and `flutter test` (33/33 passing).

### Keylogger Report
Four session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), and `2026-12-31__14-09-49.log` (748 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [9b0ca30] - 2026-12-31 13:30:07 IST

- **Progression**: `87085bd` --> `f3d95c9` --> `9b0ca30`
- **Old Commit Hash**: `f3d95c9`
- **New Commit Hash**: `9b0ca30`
- **Timestamp (IST)**: `2026-12-31 13:30:07 IST`
- **Commit Message**: `feat(suitability): classify complete food/treat/supplement, adequacy, and Unknown verdict`

### Progression Summary
Added `ProductType` (`completeFood`, `treat`, `supplement`, `unknown`), `NutritionalAdequacy` (`completeAndBalanced`, `intermittentOnly`, `unknown`), and `SuitabilityVerdict.unknown` to `ScanRecord`.
Updated `LabelParserService` and `AnalyzerService` to detect product types, AAFCO/intermittent adequacy statements, and return `Unknown` when critical label data is missing instead of guessing `Suitable`.
Displayed product type, adequacy badges, and extracted adequacy statement on `ScanResultScreen`.
Added `test/suitability_assessment_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (30/30 passing).

### Keylogger Report
Four session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), `2026-12-31__13-00-02.log` (933 bytes), and `2026-12-31__14-09-49.log` (291 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [87085bd] - 2026-12-31 13:25:44 IST

- **Progression**: `5133eee` --> `c51baa0` --> `87085bd`
- **Old Commit Hash**: `c51baa0`
- **New Commit Hash**: `87085bd`
- **Timestamp (IST)**: `2026-12-31 13:25:44 IST`
- **Commit Message**: `feat(rules): add verified dog/cat rules, uncertain flags, source citations, and grouped warnings`

### Progression Summary
Added `IngredientCategory.uncertain` and a `source` citation field to `IngredientRule` in `ingredient_flag.dart`.
Expanded `ingredient_rules.dart` with verified dog-specific hazards (`xylitol`, `grapes`, `macadamia`, `hops`), cat-specific hazards (`propylene glycol`, toxic essential oils, elevated allium risk), uncertain/ambiguous ingredients (`natural flavor`, unnamed `meat by-products`, unspecified `fish meal`, `modified food starch`), sensitivities/allergens, additives/fillers, and beneficial indicators — each citing its reference source.
Updated `IngredientFlagTile` to display source citations and grouped `ScanResultScreen` warnings separately into **Known hazards**, **Sensitivities & allergens**, **Uncertain ingredients**, **Additives & fillers**, and **Beneficial indicators**.
Added `test/ingredient_rules_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (26/26 passing).

### Keylogger Report
Three session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), and `2026-12-31__13-00-02.log` (845 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [5133eee] - 2026-12-31 13:21:56 IST

- **Progression**: `03eee3a` --> `5fed6c5` --> `5133eee`
- **Old Commit Hash**: `5fed6c5`
- **New Commit Hash**: `5133eee`
- **Timestamp (IST)**: `2026-12-31 13:21:56 IST`
- **Commit Message**: `feat(parser): normalize OCR typos, handle separators, flag missing fields, and allow manual review`

### Progression Summary
Added automatic OCR typo normalization (`_ocrTypos` dictionary) and separator handling (`,`, `;`, `•`, `·`, `|`, `/`, newlines) while preserving parenthetical sub-ingredients in `LabelParserService`.
Added explicit `missingFields`, `appliedCorrections`, and `correctedText` reporting in `ParsedLabel` without inventing missing values.
Added `ingredientsOverride` support to `AnalyzerService.analyze` and a live **Extract & review structured data** panel in `ScanScreen` for manual correction before analysis.
Expanded `test/ocr_parser_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (22/22 passing).

### Keylogger Report
Three session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), and `2026-12-31__13-00-02.log` (843 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [03eee3a] - 2026-12-31 13:17:45 IST

- **Progression**: `a4b2ff3` --> `21f5439` --> `03eee3a`
- **Old Commit Hash**: `21f5439`
- **New Commit Hash**: `03eee3a`
- **Timestamp (IST)**: `2026-12-31 13:17:45 IST`
- **Commit Message**: `feat(ocr): integrate offline ML Kit OCR and extract weight/life-stage without defaults`

### Progression Summary
Added free on-device `google_mlkit_text_recognition: ^0.14.0` using conditional imports (`ocr_engine_io.dart` for Android/iOS, `ocr_engine_stub.dart` for Web fallback) wired through `OcrService`.
Enhanced `LabelParserService` to extract pack weight (`kg`, `g`, `lb`, `oz` converted to kg) and raw life-stage text alongside ingredients, protein %, and moisture % — returning `null`/`unknown` when absent without inventing values.
Wired extracted OCR fields directly into `ScanScreen` (populating only empty fields and showing extraction count).
Added `test/ocr_parser_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (21/21 passing).

### Keylogger Report
Three session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), and `2026-12-31__13-00-02.log` (567 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [a4b2ff3] - 2026-12-31 13:14:42 IST

- **Progression**: `9ba7487` --> `2e2716c` --> `a4b2ff3`
- **Old Commit Hash**: `2e2716c`
- **New Commit Hash**: `a4b2ff3`
- **Timestamp (IST)**: `2026-12-31 13:14:42 IST`
- **Commit Message**: `feat(result): show moisture, age suitability, reasons, extracted ingredients, and OCR editor`

### Progression Summary
Enhanced `ScanResultScreen` to display product name, extracted ingredient chips, crude & dry-matter protein, moisture (with estimated indicator), pack price / price per kg / price per 100g protein, ingredient warnings, explicit age suitability match card, and transparent point-by-point assessment reasons.
Added stateful `_EditOcrTextDialog` so users can edit raw OCR/label text, re-run `AnalyzerService`, and persist updated results locally without disposal issues.
Fixed trailing-period trimming in `LabelParserService.extractIngredients` and increased metric tile grid height to avoid overflow.
Added `test/scan_result_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (16/16 passing).

### Keylogger Report
Three session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), and `2026-12-31__13-00-02.log` (457 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [9ba7487] - 2026-12-31 13:05:25 IST

- **Progression**: `045b9a0` --> `7993203` --> `9ba7487`
- **Old Commit Hash**: `7993203`
- **New Commit Hash**: `9ba7487`
- **Timestamp (IST)**: `2026-12-31 13:05:25 IST`
- **Commit Message**: `feat(scan): add camera/gallery upload, preview, crop, retake, and status UI`

### Progression Summary
Added free on-device `image_picker: ^1.2.4` dependency and Android `CAMERA` permission to `AndroidManifest.xml`.
Created `LabelImagePreview` widget with `Image.memory` preview (Android + Web compatible), interactive crop overlay + sliders (`Apply crop` / `Reset`), Retake/Gallery/Remove actions, processing progress indicator, and `Uploaded successfully` confirmation banner.
Wired camera capture and gallery upload into `ScanScreen` with decoupled OCR hook and injectable test callback.
Added `test/label_upload_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (15/15 passing).

### Keylogger Report
Three session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes), `2026-12-31__12-00-00.log` (2,790 bytes), and `2026-12-31__13-00-02.log` (34 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [045b9a0] - 2026-12-31 12:59:32 IST

- **Progression**: `33eb3aa` --> `15886d3` --> `045b9a0`
- **Old Commit Hash**: `15886d3`
- **New Commit Hash**: `045b9a0`
- **Timestamp (IST)**: `2026-12-31 12:59:32 IST`
- **Commit Message**: `feat(pets): add custom owner-reported sensitivities, notes display, and tests`

### Progression Summary
Added custom owner-reported ingredient sensitivity input + chip creation to `PetFormScreen`, so dog and cat owners can record any allergy or sensitivity beyond the preset list.
Updated `PetsScreen` to display owner-reported sensitivities and health notes clearly alongside name, species, auto-detected life stage, age, and weight.
Added `test/pet_profiles_test.dart` covering profile creation with custom sensitivities, local `SharedPreferences` persistence, and profile card rendering.
Verified `flutter analyze` (0 issues) and `flutter test` (14/14 passing).

### Keylogger Report
Two session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes) and `2026-12-31__12-00-00.log` (2,770 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [33eb3aa] - 2026-12-31 12:54:35 IST

- **Progression**: `62bdd23` --> `e0c2bbc` --> `33eb3aa`
- **Old Commit Hash**: `e0c2bbc`
- **New Commit Hash**: `33eb3aa`
- **Timestamp (IST)**: `2026-12-31 12:54:35 IST`
- **Commit Message**: `feat(dashboard): add pet strip, warnings, saved products, and quick access cards`

### Progression Summary
Upgraded `DashboardScreen` with dedicated sections for Scan Food (hero CTA), Comparison & History quick-access cards, interactive Pet Profiles strip (+ Add pet card), Warnings summary card, Saved Products (favorites), and Recent Scans.
Added clean modular private widgets (`_SectionHeader`, `_QuickAccessCard`, `_PetMiniCard`, `_ScanSummaryTile`) keeping the dashboard readable and responsive.
Verified `flutter analyze` (0 issues) and `flutter test` (12/12 passing).

### Keylogger Report
Two session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes) and `2026-12-31__12-00-00.log` (2,550 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [62bdd23] - 2026-12-31 12:51:58 IST

- **Progression**: `5883bb0` --> `3c89205` --> `62bdd23`
- **Old Commit Hash**: `3c89205`
- **New Commit Hash**: `62bdd23`
- **Timestamp (IST)**: `2026-12-31 12:51:58 IST`
- **Commit Message**: `feat(ui): build responsive Material 3 UI with all interactive PawScan screens`

### Progression Summary
Upgraded `AppTheme` to a pet-themed Material 3 palette (teal + warm amber accents, light/dark modes, 48dp accessible button targets, styled inputs/cards/chips/navigation).
Made `PawScanApp` responsive with bottom `NavigationBar` on compact screens and `NavigationRail` on wide screens (>= 720px).
Implemented full interactive screens: `DashboardScreen`, `PetsScreen` + `PetFormScreen`, `ScanScreen` + `ScanResultScreen`, `CompareScreen`, `HistoryScreen`, and searchable `GuideScreen`.
Fixed `MetricTile` layout overflow using fixed `mainAxisExtent`; verified `flutter analyze` (0 issues) and `flutter test` (12/12 passing).

### Keylogger Report
Two session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes) and `2026-12-31__12-00-00.log` (2,488 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [5883bb0] - 2026-12-31 12:47:20 IST

- **Progression**: `96a8f84` --> `8d448aa` --> `5883bb0`
- **Old Commit Hash**: `8d448aa`
- **New Commit Hash**: `5883bb0`
- **Timestamp (IST)**: `2026-12-31 12:47:20 IST`
- **Commit Message**: `feat(storage): add full offline CRUD, query filters, backup export, and tests`

### Progression Summary
Enhanced `LocalStorageService` with schema versioning, safe JSON decoding (corruption recovery), granular CRUD for pet profiles and scan records, compare shortlist pruning, and full JSON backup export.
Added `queryScans` filtering (text query, species, verdict, favorites, pet ID) and `updateScan` / `clearAllData` helpers in `AppState`.
Added `test/local_storage_test.dart` verifying offline persistence for pet profiles, ingredients, protein, moisture, price, warnings, assessment results, and history ordering/filtering.
Verified `flutter analyze` (0 issues) and `flutter test` (12/12 passing).

### Keylogger Report
Two session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes) and `2026-12-31__12-00-00.log` (2,323 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [96a8f84] - 2026-12-31 12:41:14 IST

- **Progression**: `3fa23e7` --> `32d499d` --> `96a8f84`
- **Old Commit Hash**: `32d499d`
- **New Commit Hash**: `96a8f84`
- **Timestamp (IST)**: `2026-12-31 12:41:14 IST`
- **Commit Message**: `feat(arch): build modular PawScan models, services, OCR, rules, and UI shell`

### Progression Summary
Created modular Flutter architecture under `Source-Code/lib/` covering `core/`, `models/`, `services/`, `providers/`, `routes/`, `theme/`, `utils/`, `widgets/`, and `screens/`.
Added curated offline dog/cat `ingredient_rules.dart`, `LocalStorageService` (`shared_preferences`), decoupled `OcrService`, `LabelParserService`, and `AnalyzerService`.
Wired `PawScanApp` with 4-tab navigation (`Home`, `Scan`, `Compare`, `Pets`), semantic safety widgets, and offline ingredient warning guide.
Verified `flutter analyze` (0 issues) and `flutter test` (7/7 passing covering models, dry-matter protein/price math, and analyzer rules).

### Keylogger Report
Two session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes) and `2026-12-31__12-00-00.log` (1,966 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [3fa23e7] - 2026-12-31 12:31:45 IST

- **Progression**: `61bcc7b` --> `6d21cf8` --> `50284e6` --> `3fa23e7`
- **Old Commit Hash**: `50284e6`
- **New Commit Hash**: `3fa23e7`
- **Timestamp (IST)**: `2026-12-31 12:31:45 IST`
- **Commit Message**: `chore(deps): resolve and lock compatible Flutter dependencies`

### Progression Summary
Verified Flutter 3.50.4, Dart 3.14.4, OpenJDK 17.0.21.1, Android SDK (platforms 34–36, build-tools 35.0.0/36.0.0), Gradle 9.5.0, and Git 2.56.1.
Ran `flutter pub get` in `Source-Code/`, updating `pubspec.lock` with compatible versions (`cli_util 0.4.2`, `jni_util 1.0.0`, `flutter_launcher_icons 0.14.4`).
Confirmed zero paid APIs and preserved existing project configuration; `flutter analyze` reported 0 issues and `flutter test` passed (1/1).

### Keylogger Report
Two session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes) and `2026-12-31__12-00-00.log` (1,539 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [61bcc7b] - 2026-12-31 12:17:47 IST

- **Progression**: `91e572a` --> `87745dd` --> `61bcc7b`
- **Old Commit Hash**: `91e572a`
- **New Commit Hash**: `61bcc7b`
- **Timestamp (IST)**: `2026-12-31 12:17:47 IST`
- **Commit Message**: `fix(setup): resolve merge conflicts and ignore local logs/properties`

### Progression Summary
Resolved unresolved Git merge conflicts in `setup/AGENTS.md`, `setup/COMMIT_COMMAND.md`, and `setup/README.md`, aligning them with the active `.agents/skills/commit-progression-changelog-builder/SKILL.md` workflow and `opencode.json`.
Updated root `.gitignore` to ignore `*.log` and `Source-Code/android/local.properties`.
Removed trailing spaces from the `origin` remote URL so pushes target `https://github.com/demo-socs/26BCS049.git`.

### Keylogger Report
Two session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes) and `2026-12-31__12-00-00.log` (1,351 bytes).
Log contents were not read or displayed and remain excluded from this commit.

---

## [91e572a] - 2026-12-31 12:14:27 IST

- **Progression**: `2fc2793` --> `91e572a`
- **Old Commit Hash**: `2fc2793`
- **New Commit Hash**: `91e572a`
- **Timestamp (IST)**: `2026-12-31 12:14:27 IST`
- **Commit Message**: `docs(plan): add PawScan pet food scanner implementation plan`

### Progression Summary
Added `IMPLEMENTATION_PLAN.md` at the repository root outlining the PawScan dog and cat food scanner app.
Documented screens, 4-tab bottom navigation, offline-first `shared_preferences` data model, and Material 3 light/dark theme.
Defined milestones M1–M6 covering pet profiles, ingredient warnings, on-device OCR with web fallback, protein/price comparison, and history.
Preserved existing `Source-Code/` template layout and recorded open questions on package renaming, OCR dependencies, and doc merge conflicts.

### Keylogger Report
Two session log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__11-11-16.log` (3,144 bytes) and `2026-12-31__12-00-00.log` (1,064 bytes).
Per repository safety guidance, keylogger log contents were not read or displayed.
Both log files remain uncommitted and excluded from this commit.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
