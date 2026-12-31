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
        currencySymbol:
            json['currencySymbol'] as String? ?? AppConstants.defaultCurrencySymbol,
      );
}

/// Offline-first local database backed by SharedPreferences JSON collections.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  List<PetProfile> loadPets() {
    final raw = _prefs.getString(AppConstants.petsStorageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => PetProfile.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> savePets(List<PetProfile> pets) async {
    final encoded = jsonEncode(pets.map((e) => e.toJson()).toList());
    await _prefs.setString(AppConstants.petsStorageKey, encoded);
  }

  List<ScanRecord> loadScans() {
    final raw = _prefs.getString(AppConstants.scansStorageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => ScanRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveScans(List<ScanRecord> scans) async {
    final encoded = jsonEncode(scans.map((e) => e.toJson()).toList());
    await _prefs.setString(AppConstants.scansStorageKey, encoded);
  }

  List<String> loadCompareIds() {
    final raw = _prefs.getString(AppConstants.compareIdsStorageKey);
    if (raw == null || raw.isEmpty) return [];
    return (jsonDecode(raw) as List<dynamic>).map((e) => e.toString()).toList();
  }

  Future<void> saveCompareIds(List<String> ids) async {
    await _prefs.setString(AppConstants.compareIdsStorageKey, jsonEncode(ids));
  }

  AppSettings loadSettings() {
    final raw = _prefs.getString(AppConstants.settingsStorageKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(
      AppConstants.settingsStorageKey,
      jsonEncode(settings.toJson()),
    );
  }

  Future<void> clearAllData() async {
    await _prefs.remove(AppConstants.petsStorageKey);
    await _prefs.remove(AppConstants.scansStorageKey);
    await _prefs.remove(AppConstants.compareIdsStorageKey);
  }
}
