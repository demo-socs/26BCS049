import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';

class AppSettings {
  const AppSettings({
    this.themeModeName = 'system',
    this.currencySymbol = AppConstants.defaultCurrencySymbol,
  });

  final String themeModeName;
  final String currencySymbol;

  AppSettings copyWith({String? themeModeName, String? currencySymbol}) =>
      AppSettings(
        themeModeName: themeModeName ?? this.themeModeName,
        currencySymbol: currencySymbol ?? this.currencySymbol,
      );

  Map<String, dynamic> toJson() => {
        'themeModeName': themeModeName,
        'currencySymbol': currencySymbol,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeModeName: json['themeModeName'] as String? ?? 'system',
        currencySymbol: json['currencySymbol'] as String? ??
            AppConstants.defaultCurrencySymbol,
      );
}

/// Offline-first local database backed by SharedPreferences JSON collections.
/// Persists pet profiles, scanned products, ingredients, guaranteed analysis
/// (protein/fat/fiber/moisture), price metrics, warnings, assessment results,
/// scan history, comparison shortlist, and app settings.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    final service = LocalStorageService(prefs);
    await service.ensureSchemaVersion();
    return service;
  }

  int get schemaVersion =>
      _prefs.getInt(AppConstants.storageSchemaVersionKey) ?? 0;

  Future<void> ensureSchemaVersion() async {
    if (schemaVersion < AppConstants.storageSchemaVersion) {
      await _prefs.setInt(
        AppConstants.storageSchemaVersionKey,
        AppConstants.storageSchemaVersion,
      );
    }
  }

  // --- Pet Profiles ---

  List<PetProfile> loadPets() {
    return _decodeList(AppConstants.petsStorageKey)
        .map(PetProfile.fromJson)
        .toList();
  }

  PetProfile? getPetById(String id) {
    for (final pet in loadPets()) {
      if (pet.id == id) return pet;
    }
    return null;
  }

  Future<void> savePets(List<PetProfile> pets) async {
    final encoded = jsonEncode(pets.map((e) => e.toJson()).toList());
    await _prefs.setString(AppConstants.petsStorageKey, encoded);
  }

  Future<List<PetProfile>> upsertPet(PetProfile pet) async {
    final pets = loadPets();
    final idx = pets.indexWhere((p) => p.id == pet.id);
    final shouldBeActive = pet.isActive || pets.isEmpty;
    if (shouldBeActive) {
      for (var i = 0; i < pets.length; i++) {
        pets[i] = pets[i].copyWith(isActive: false);
      }
    }
    final normalized = pet.copyWith(isActive: shouldBeActive);
    if (idx >= 0) {
      pets[idx] = normalized;
    } else {
      pets.add(normalized);
    }
    await savePets(pets);
    return pets;
  }

  Future<List<PetProfile>> deletePet(String id) async {
    final pets = loadPets()..removeWhere((p) => p.id == id);
    if (pets.isNotEmpty && !pets.any((p) => p.isActive)) {
      pets[0] = pets[0].copyWith(isActive: true);
    }
    await savePets(pets);
    return pets;
  }

  // --- Scanned Products, Warnings, Assessment Results & History ---

  List<ScanRecord> loadScans() {
    final scans = _decodeList(AppConstants.scansStorageKey)
        .map(ScanRecord.fromJson)
        .toList();
    scans.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return scans;
  }

  ScanRecord? getScanById(String id) {
    for (final scan in loadScans()) {
      if (scan.id == id) return scan;
    }
    return null;
  }

  Future<void> saveScans(List<ScanRecord> scans) async {
    final encoded = jsonEncode(scans.map((e) => e.toJson()).toList());
    await _prefs.setString(AppConstants.scansStorageKey, encoded);
  }

  Future<List<ScanRecord>> upsertScan(ScanRecord record) async {
    final scans = loadScans();
    final idx = scans.indexWhere((s) => s.id == record.id);
    if (idx >= 0) {
      scans[idx] = record;
    } else {
      scans.insert(0, record);
    }
    scans.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    await saveScans(scans);
    return scans;
  }

  Future<List<ScanRecord>> deleteScan(String id) async {
    final scans = loadScans()..removeWhere((s) => s.id == id);
    await saveScans(scans);
    final compareIds = loadCompareIds()..remove(id);
    await saveCompareIds(compareIds);
    return scans;
  }

  Future<void> clearScans() async {
    await _prefs.remove(AppConstants.scansStorageKey);
    await _prefs.remove(AppConstants.compareIdsStorageKey);
  }

  /// Queries offline scan history with optional filters.
  List<ScanRecord> queryScans({
    String? query,
    Species? species,
    SuitabilityVerdict? verdict,
    bool favoritesOnly = false,
    String? petId,
  }) {
    final q = query?.trim().toLowerCase() ?? '';
    return loadScans().where((scan) {
      if (favoritesOnly && !scan.isFavorite) return false;
      if (species != null && scan.targetSpecies != species) return false;
      if (verdict != null && scan.suitabilityVerdict != verdict) return false;
      if (petId != null && scan.evaluatedPetId != petId) return false;
      if (q.isNotEmpty) {
        final inName = scan.productName.toLowerCase().contains(q);
        final inBrand = scan.brand.toLowerCase().contains(q);
        final inIngredients =
            scan.parsedIngredients.any((i) => i.toLowerCase().contains(q));
        if (!inName && !inBrand && !inIngredients) return false;
      }
      return true;
    }).toList();
  }

  // --- Compare Shortlist ---

  List<String> loadCompareIds() {
    final raw = _prefs.getString(AppConstants.compareIdsStorageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCompareIds(List<String> ids) async {
    final capped = ids.take(AppConstants.maxCompareItems).toList();
    await _prefs.setString(
      AppConstants.compareIdsStorageKey,
      jsonEncode(capped),
    );
  }

  // --- Settings ---

  AppSettings loadSettings() {
    final map = _decodeMap(AppConstants.settingsStorageKey);
    if (map == null) return const AppSettings();
    return AppSettings.fromJson(map);
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(
      AppConstants.settingsStorageKey,
      jsonEncode(settings.toJson()),
    );
  }

  // --- Backup & Maintenance ---

  /// Exports all persisted offline records as a single JSON snapshot.
  String exportBackupJson() {
    return jsonEncode({
      'schemaVersion': AppConstants.storageSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'pets': loadPets().map((e) => e.toJson()).toList(),
      'scans': loadScans().map((e) => e.toJson()).toList(),
      'compareIds': loadCompareIds(),
      'settings': loadSettings().toJson(),
    });
  }

  Future<void> clearAllData() async {
    await _prefs.remove(AppConstants.petsStorageKey);
    await _prefs.remove(AppConstants.scansStorageKey);
    await _prefs.remove(AppConstants.compareIdsStorageKey);
  }

  // --- Safe JSON decoding helpers ---

  List<Map<String, dynamic>> _decodeList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return const [];
    }
  }

  Map<String, dynamic>? _decodeMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
