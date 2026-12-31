abstract final class AppConstants {
  static const appName = 'PawScan';
  static const appTagline = 'Pet food scanner for dogs & cats';

  // Local storage keys (SharedPreferences)
  static const storageSchemaVersionKey = 'pawscan_schema_version';
  static const storageSchemaVersion = 1;
  static const petsStorageKey = 'pawscan_pets_v1';
  static const scansStorageKey = 'pawscan_scans_v1';
  static const compareIdsStorageKey = 'pawscan_compare_ids_v1';
  static const settingsStorageKey = 'pawscan_settings_v1';

  static const maxCompareItems = 3;
  static const defaultCurrencySymbol = '₹';

  // Assumed moisture % only when omitted from label and marked estimated
  static const typicalDryMoisturePct = 10.0;
  static const typicalWetMoisturePct = 78.0;

  // Approximate AAFCO dry-matter minimum crude protein % thresholds
  static const dogAdultMinProteinDm = 18.0;
  static const dogPuppyMinProteinDm = 22.5;
  static const catAdultMinProteinDm = 26.0;
  static const catKittenMinProteinDm = 30.0;

  // Approximate AAFCO dry-matter minimum crude fat % thresholds
  static const dogAdultMinFatDm = 5.5;
  static const dogPuppyMinFatDm = 8.5;
  static const catMinFatDm = 9.0;

  // Common allergen chip suggestions for pet profiles
  static const commonAllergens = <String>[
    'Chicken',
    'Beef',
    'Dairy',
    'Wheat',
    'Soy',
    'Corn',
    'Egg',
    'Fish',
    'Lamb',
    'Pork',
  ];

  static const currencyOptions = <String>['₹', r'$', '€', '£'];
}
