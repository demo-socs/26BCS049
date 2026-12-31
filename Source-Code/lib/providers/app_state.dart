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
  String? _lastError;

  bool get initialized => _initialized;
  String? get lastError => _lastError;
  List<PetProfile> get pets => List.unmodifiable(_pets);

  void clearError() {
    if (_lastError == null) return;
    _lastError = null;
    notifyListeners();
  }

  Future<bool> _runStorageOp(Future<void> Function() op, String label) async {
    try {
      await op();
      _lastError = null;
      return true;
    } catch (e) {
      _lastError = 'Local storage error while $label. Please try again.';
      notifyListeners();
      return false;
    }
  }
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
      try {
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
        _lastError = null;
      } catch (_) {
        _lastError =
            'Could not read local database. Starting safely without crashing.';
      }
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
    // Recalculate assessments for scans linked to this pet when its profile changes.
    final changedScans = _recalculateScansForPet(normalized);
    final storage = _storage;
    if (storage != null) {
      await _runStorageOp(() => storage.savePets(_pets), 'saving pet profile');
      if (changedScans) {
        await _runStorageOp(
          () => storage.saveScans(_scans),
          'updating linked scans',
        );
      }
    }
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
    // Recalculate any scans that referenced the deleted pet as general scans.
    var updatedAny = false;
    for (var i = 0; i < _scans.length; i++) {
      if (_scans[i].evaluatedPetId == petId) {
        _scans[i] = analyzer.reevaluateForPet(_scans[i], null);
        updatedAny = true;
      }
    }
    await _storage?.savePets(_pets);
    if (updatedAny) {
      await _storage?.saveScans(_scans);
    }
    notifyListeners();
  }

  bool _recalculateScansForPet(PetProfile pet) {
    var updatedAny = false;
    for (var i = 0; i < _scans.length; i++) {
      if (_scans[i].evaluatedPetId == pet.id) {
        _scans[i] = analyzer.reevaluateForPet(_scans[i], pet);
        updatedAny = true;
      }
    }
    return updatedAny;
  }

  /// Recalculates all saved scans against the latest ingredient rules and pet profiles.
  Future<void> recalculateAllScans() async {
    if (_scans.isEmpty) return;
    for (var i = 0; i < _scans.length; i++) {
      final scan = _scans[i];
      final pet = scan.evaluatedPetId == null
          ? null
          : _pets.where((p) => p.id == scan.evaluatedPetId).firstOrNull;
      _scans[i] = analyzer.reevaluateForPet(scan, pet);
    }
    await _storage?.saveScans(_scans);
    notifyListeners();
  }

  /// Rescans a single saved record using current rules and its linked (or active) pet.
  Future<ScanRecord?> rescanRecord(String scanId) async {
    final idx = _scans.indexWhere((s) => s.id == scanId);
    if (idx < 0) return null;
    final scan = _scans[idx];
    final pet = scan.evaluatedPetId != null
        ? _pets.where((p) => p.id == scan.evaluatedPetId).firstOrNull
        : activePet;
    final updated = analyzer
        .analyze(
          id: scan.id,
          productName: scan.productName,
          brand: scan.brand,
          rawLabelText: scan.rawLabelText,
          pet: pet,
          price: scan.price,
          isWetFood: scan.nutrition.isWetFood,
        )
        .copyWith(
          isFavorite: scan.isFavorite,
          scannedAt: DateTime.now(),
        );
    _scans[idx] = updated;
    _scans.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    await _storage?.saveScans(_scans);
    notifyListeners();
    return updated;
  }

  Future<void> addScan(ScanRecord record) async {
    _scans.insert(0, record);
    _scans.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    final storage = _storage;
    if (storage != null) {
      await _runStorageOp(() => storage.saveScans(_scans), 'saving scan');
    }
    notifyListeners();
  }

  Future<void> updateScan(ScanRecord updated) async {
    final idx = _scans.indexWhere((s) => s.id == updated.id);
    if (idx < 0) return;
    _scans[idx] = updated;
    final storage = _storage;
    if (storage != null) {
      await _runStorageOp(() => storage.saveScans(_scans), 'updating scan');
    }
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
