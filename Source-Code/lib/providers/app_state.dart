import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';
import '../services/analyzer_service.dart';
import '../services/local_storage_service.dart';
import '../services/ocr_service.dart';

class AppState extends ChangeNotifier {
  AppState({
    this._storage,
    this.analyzer = const AnalyzerService(),
    OcrService? ocrService,
  }) : ocrService = ocrService ?? OcrService();

  final LocalStorageService? _storage;
  final AnalyzerService analyzer;
  final OcrService ocrService;

  final List<PetProfile> _pets = [];
  final List<ScanRecord> _scans = [];
  final List<String> _compareIds = [];
  AppSettings _settings = const AppSettings();
  bool _initialized = false;

  bool get initialized => _initialized;
  List<PetProfile> get pets => List.unmodifiable(_pets);
  List<ScanRecord> get scans => List.unmodifiable(_scans);
  List<String> get compareIds => List.unmodifiable(_compareIds);
  AppSettings get settings => _settings;
  String get currencySymbol => _settings.currencySymbol;

  ThemeMode get themeMode {
    return switch (_settings.themeModeName) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  PetProfile? get activePet {
    if (_pets.isEmpty) return null;
    return _pets.firstWhere((p) => p.isActive, orElse: () => _pets.first);
  }

  List<ScanRecord> get compareScans {
    return _compareIds
        .map((id) => _scans.where((s) => s.id == id).firstOrNull)
        .whereType<ScanRecord>()
        .toList();
  }

  Future<void> load() async {
    final storage = _storage;
    if (storage != null) {
      _pets
        ..clear()
        ..addAll(storage.loadPets());
      _scans
        ..clear()
        ..addAll(storage.loadScans());
      _compareIds
        ..clear()
        ..addAll(storage.loadCompareIds());
      _settings = storage.loadSettings();
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeModeName: mode.name);
    await _storage?.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> cycleThemeMode() async {
    final next = switch (themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await setThemeMode(next);
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _settings = _settings.copyWith(currencySymbol: symbol);
    await _storage?.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> upsertPet(PetProfile pet) async {
    final idx = _pets.indexWhere((p) => p.id == pet.id);
    final shouldBeActive = pet.isActive || _pets.isEmpty;
    if (shouldBeActive) {
      for (var i = 0; i < _pets.length; i++) {
        _pets[i] = _pets[i].copyWith(isActive: false);
      }
    }
    final normalized = pet.copyWith(isActive: shouldBeActive);
    if (idx >= 0) {
      _pets[idx] = normalized;
    } else {
      _pets.add(normalized);
    }
    await _storage?.savePets(_pets);
    notifyListeners();
  }

  Future<void> setActivePet(String petId) async {
    for (var i = 0; i < _pets.length; i++) {
      _pets[i] = _pets[i].copyWith(isActive: _pets[i].id == petId);
    }
    await _storage?.savePets(_pets);
    notifyListeners();
  }

  Future<void> deletePet(String petId) async {
    _pets.removeWhere((p) => p.id == petId);
    if (_pets.isNotEmpty && !_pets.any((p) => p.isActive)) {
      _pets[0] = _pets[0].copyWith(isActive: true);
    }
    await _storage?.savePets(_pets);
    notifyListeners();
  }

  Future<void> addScan(ScanRecord record) async {
    _scans.insert(0, record);
    _scans.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    await _storage?.saveScans(_scans);
    notifyListeners();
  }

  Future<void> updateScan(ScanRecord updated) async {
    final idx = _scans.indexWhere((s) => s.id == updated.id);
    if (idx < 0) return;
    _scans[idx] = updated;
    await _storage?.saveScans(_scans);
    notifyListeners();
  }

  List<ScanRecord> queryScans({
    String? query,
    Species? species,
    SuitabilityVerdict? verdict,
    bool favoritesOnly = false,
    String? petId,
  }) {
    final q = query?.trim().toLowerCase() ?? '';
    return _scans.where((scan) {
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

  String? exportBackupJson() => _storage?.exportBackupJson();

  Future<void> clearAllData() async {
    _pets.clear();
    _scans.clear();
    _compareIds.clear();
    await _storage?.clearAllData();
    notifyListeners();
  }

  Future<void> toggleFavorite(String scanId) async {
    final idx = _scans.indexWhere((s) => s.id == scanId);
    if (idx < 0) return;
    _scans[idx] = _scans[idx].copyWith(isFavorite: !_scans[idx].isFavorite);
    await _storage?.saveScans(_scans);
    notifyListeners();
  }

  Future<void> deleteScan(String scanId) async {
    _scans.removeWhere((s) => s.id == scanId);
    _compareIds.remove(scanId);
    await _storage?.saveScans(_scans);
    await _storage?.saveCompareIds(_compareIds);
    notifyListeners();
  }

  Future<void> clearScans() async {
    _scans.clear();
    _compareIds.clear();
    await _storage?.saveScans(_scans);
    await _storage?.saveCompareIds(_compareIds);
    notifyListeners();
  }

  bool isInCompare(String scanId) => _compareIds.contains(scanId);

  Future<bool> toggleCompare(String scanId) async {
    if (_compareIds.contains(scanId)) {
      _compareIds.remove(scanId);
      await _storage?.saveCompareIds(_compareIds);
      notifyListeners();
      return true;
    }
    if (_compareIds.length >= AppConstants.maxCompareItems) {
      return false;
    }
    _compareIds.add(scanId);
    await _storage?.saveCompareIds(_compareIds);
    notifyListeners();
    return true;
  }

  Future<void> clearCompare() async {
    _compareIds.clear();
    await _storage?.saveCompareIds(_compareIds);
    notifyListeners();
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
