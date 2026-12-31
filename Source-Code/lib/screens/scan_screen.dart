import 'package:material_ui/material_ui.dart';

import '../models/nutrition_metrics.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../utils/sample_data.dart';
import '../widgets/pet_avatar_chip.dart';
import 'pets_screen.dart';
import 'scan_result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _labelCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _moistureCtrl = TextEditingController();
  bool _isWetFood = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _labelCtrl.dispose();
    _priceCtrl.dispose();
    _weightCtrl.dispose();
    _proteinCtrl.dispose();
    _moistureCtrl.dispose();
    super.dispose();
  }

  void _loadSample(String name, String brand, String text, String price, String kg, {bool wet = false}) {
    setState(() {
      _nameCtrl.text = name;
      _brandCtrl.text = brand;
      _labelCtrl.text = text;
      _priceCtrl.text = price;
      _weightCtrl.text = kg;
      _proteinCtrl.clear();
      _moistureCtrl.clear();
      _isWetFood = wet;
    });
  }

  Future<void> _analyzeAndSave() async {
    final raw = _labelCtrl.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paste or enter ingredient label text first.'),
        ),
      );
      return;
    }

    final priceVal = double.tryParse(_priceCtrl.text.trim());
    final weightVal = double.tryParse(_weightCtrl.text.trim());
    final priceMetrics = (priceVal != null &&
            priceVal > 0 &&
            weightVal != null &&
            weightVal > 0)
        ? PriceMetrics(
            price: priceVal,
            weightKg: weightVal,
            currency: widget.appState.currencySymbol,
          )
        : null;

    final proteinOverride = double.tryParse(_proteinCtrl.text.trim());
    final moistureOverride = double.tryParse(_moistureCtrl.text.trim());
    final parsed = widget.appState.analyzer.parser.parse(raw, isWetFood: _isWetFood);
    final nutrition = (proteinOverride != null || moistureOverride != null)
        ? NutritionMetrics(
            crudeProteinPct: proteinOverride ?? parsed.nutrition.crudeProteinPct,
            crudeFatPct: parsed.nutrition.crudeFatPct,
            crudeFiberPct: parsed.nutrition.crudeFiberPct,
            moisturePct: moistureOverride ?? parsed.nutrition.moisturePct,
            isWetFood: _isWetFood,
          )
        : null;

    final record = widget.appState.analyzer.analyze(
      id: widget.appState.newId(),
      productName: _nameCtrl.text.trim(),
      brand: _brandCtrl.text.trim(),
      rawLabelText: raw,
      pet: widget.appState.activePet,
      nutritionOverride: nutrition,
      price: priceMetrics,
      isWetFood: _isWetFood,
    );

    await widget.appState.addScan(record);
    if (!mounted) return;
    await AppRoutes.push(
      context,
      ScanResultScreen(appState: widget.appState, record: record),
    );
  }

  void _showOcrStatus() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.appState.ocrService.isCameraOcrAvailable
              ? 'Camera OCR ready.'
              : 'Camera OCR runs on Android builds. Use paste/edit text or sample labels here.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = widget.appState.currencySymbol;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan food label')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  PetAvatarChip(
                    pet: widget.appState.activePet,
                    onTap: () => AppRoutes.push(
                      context,
                      PetsScreen(appState: widget.appState),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _showOcrStatus,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Camera OCR'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Quick-load sample labels',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.verified_outlined, size: 16),
                    label: const Text('Dog Premium'),
                    onPressed: () => _loadSample(
                      'Gold Adult Dog',
                      'PawPure',
                      SampleLabels.dogPremiumLabel,
                      '1600',
                      '3',
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.warning_amber_rounded, size: 16),
                    label: const Text('Dog Warning'),
                    onPressed: () => _loadSample(
                      'Value Bites Dog',
                      'BudgetPet',
                      SampleLabels.dogWarningLabel,
                      '650',
                      '3',
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.pets, size: 16),
                    label: const Text('Kitten Food'),
                    onPressed: () => _loadSample(
                      'Salmon Kitten Growth',
                      'MeowCare',
                      SampleLabels.catKittenLabel,
                      '1450',
                      '2',
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.dangerous_outlined, size: 16),
                    label: const Text('Cat Wet Warning'),
                    onPressed: () => _loadSample(
                      'Gravy Pouch Adult',
                      'QuickFeed',
                      SampleLabels.catWetWarningLabel,
                      '45',
                      '0.085',
                      wet: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Product name',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _brandCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Brand (optional)',
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _labelCtrl,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: 'Ingredient & guaranteed analysis text *',
                  hintText: 'Paste OCR text or type ingredients and % values...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _priceCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Pack price ($currency)',
                        prefixIcon: const Icon(Icons.payments_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Pack weight (kg)',
                        prefixIcon: Icon(Icons.scale_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _proteinCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Protein % (override)',
                        prefixIcon: Icon(Icons.fitness_center_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _moistureCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Moisture % (override)',
                        prefixIcon: Icon(Icons.water_drop_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Wet / gravy food'),
                subtitle: const Text(
                  'Uses typical 78% moisture estimate if omitted from label.',
                ),
                value: _isWetFood,
                onChanged: (v) => setState(() => _isWetFood = v),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _analyzeAndSave,
                icon: const Icon(Icons.analytics_outlined),
                label: const Text('Analyze & save offline'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
