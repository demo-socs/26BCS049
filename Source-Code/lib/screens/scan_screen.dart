import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/nutrition_metrics.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../services/label_parser_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/sample_data.dart';
import '../widgets/label_image_preview.dart';
import '../widgets/pet_avatar_chip.dart';
import 'pets_screen.dart';
import 'scan_result_screen.dart';

class PickedLabelImage {
  const PickedLabelImage({required this.bytes, required this.name, this.path = ''});

  final Uint8List bytes;
  final String name;
  final String path;
}

typedef LabelImagePickerCallback = Future<PickedLabelImage?> Function(
  ImageSource source,
);

class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    required this.appState,
    this.imagePickerOverride,
  });

  final AppState appState;
  final LabelImagePickerCallback? imagePickerOverride;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _picker = ImagePicker();
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _labelCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _moistureCtrl = TextEditingController();
  final _ingredientsOverrideCtrl = TextEditingController();
  WeightUnit _weightUnit = WeightUnit.kg;
  bool _isWetFood = false;
  ParsedLabel? _previewParsed;

  Uint8List? _imageBytes;
  String _imageName = '';
  bool _isProcessing = false;
  String _processingStatus = '';
  bool _uploadedSuccessfully = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _labelCtrl.dispose();
    _priceCtrl.dispose();
    _weightCtrl.dispose();
    _proteinCtrl.dispose();
    _moistureCtrl.dispose();
    _ingredientsOverrideCtrl.dispose();
    super.dispose();
  }

  void _refreshParsedPreview() {
    final raw = _labelCtrl.text.trim();
    if (raw.isEmpty) {
      setState(() => _previewParsed = null);
      return;
    }
    final parsed =
        widget.appState.analyzer.parser.parse(raw, isWetFood: _isWetFood);
    setState(() {
      _previewParsed = parsed;
      _ingredientsOverrideCtrl.text = parsed.ingredients.join(', ');
      if (_weightCtrl.text.trim().isEmpty && parsed.detectedWeightKg != null) {
        _weightCtrl.text = parsed.detectedWeightKg!.toStringAsFixed(
          parsed.detectedWeightKg! < 1 ? 3 : 2,
        );
      }
      if (_proteinCtrl.text.trim().isEmpty &&
          parsed.nutrition.crudeProteinPct != null) {
        _proteinCtrl.text = parsed.nutrition.crudeProteinPct!.toString();
      }
      if (_moistureCtrl.text.trim().isEmpty &&
          parsed.nutrition.moisturePct != null) {
        _moistureCtrl.text = parsed.nutrition.moisturePct!.toString();
      }
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() {
      _isProcessing = true;
      _uploadedSuccessfully = false;
      _processingStatus = source == ImageSource.camera
          ? 'Capturing label image...'
          : 'Uploading image from gallery...';
    });

    try {
      PickedLabelImage? picked;
      final override = widget.imagePickerOverride;
      if (override != null) {
        picked = await override(source);
      } else {
        final file = await _picker.pickImage(
          source: source,
          imageQuality: 90,
          maxWidth: 2048,
        );
        if (file != null) {
          picked = PickedLabelImage(
            bytes: await file.readAsBytes(),
            name: file.name,
            path: file.path,
          );
        }
      }

      if (!mounted) return;
      if (picked == null) {
        setState(() {
          _isProcessing = false;
          _processingStatus = '';
        });
        return;
      }

      setState(() {
        _imageBytes = picked!.bytes;
        _imageName = picked.name;
        _processingStatus = widget.appState.ocrService.isCameraOcrAvailable
            ? 'Running on-device ML Kit OCR...'
            : 'Processing image for label preview...';
      });

      // Attempt decoupled on-device OCR engine extraction when supported
      String ocrNote = '';
      if (picked.path.isNotEmpty &&
          widget.appState.ocrService.isCameraOcrAvailable) {
        final ocrResult =
            await widget.appState.ocrService.extractTextFromImage(picked.path);
        if (ocrResult.isSuccess && ocrResult.text.trim().isNotEmpty) {
          final text = ocrResult.text.trim();
          _labelCtrl.text = text;
          final parsed =
              widget.appState.analyzer.parser.parse(text, isWetFood: _isWetFood);
          if (_weightCtrl.text.trim().isEmpty &&
              parsed.detectedWeightKg != null) {
            _weightCtrl.text = parsed.detectedWeightKg!.toStringAsFixed(
              parsed.detectedWeightKg! < 1 ? 3 : 2,
            );
          }
          if (_proteinCtrl.text.trim().isEmpty &&
              parsed.nutrition.crudeProteinPct != null) {
            _proteinCtrl.text = parsed.nutrition.crudeProteinPct!.toString();
          }
          if (_moistureCtrl.text.trim().isEmpty &&
              parsed.nutrition.moisturePct != null) {
            _moistureCtrl.text = parsed.nutrition.moisturePct!.toString();
          }
          ocrNote = 'Extracted ${parsed.ingredients.length} ingredient(s).';
        } else if (ocrResult.errorMessage != null) {
          ocrNote = ocrResult.errorMessage!;
        }
      }

      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _processingStatus = '';
        _uploadedSuccessfully = true;
      });
      if (ocrNote.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ocrNote)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _processingStatus = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Camera unavailable on this device. Try Gallery upload or paste text.'
                : 'Could not load image: $e',
          ),
        ),
      );
    }
  }

  void _removeImage() {
    setState(() {
      _imageBytes = null;
      _imageName = '';
      _isProcessing = false;
      _processingStatus = '';
      _uploadedSuccessfully = false;
    });
  }

  void _loadSample(
    String name,
    String brand,
    String text,
    String price,
    String kg, {
    bool wet = false,
  }) {
    setState(() {
      _nameCtrl.text = name;
      _brandCtrl.text = brand;
      _labelCtrl.text = text;
      _priceCtrl.text = price;
      _weightCtrl.text = kg;
      _proteinCtrl.clear();
      _moistureCtrl.clear();
      _ingredientsOverrideCtrl.clear();
      _isWetFood = wet;
      _previewParsed = null;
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
    final parsed =
        widget.appState.analyzer.parser.parse(raw, isWetFood: _isWetFood);
    final rawWeightInput = double.tryParse(_weightCtrl.text.trim());
    final priceMetrics = (priceVal != null &&
            priceVal > 0 &&
            rawWeightInput != null &&
            rawWeightInput > 0)
        ? PriceMetrics.fromUnit(
            price: priceVal,
            weight: rawWeightInput,
            unit: _weightUnit,
            currency: widget.appState.currencySymbol,
          )
        : (priceVal != null &&
                priceVal > 0 &&
                parsed.detectedWeightKg != null &&
                parsed.detectedWeightKg! > 0)
            ? PriceMetrics(
                price: priceVal,
                weightKg: parsed.detectedWeightKg!,
                currency: widget.appState.currencySymbol,
              )
            : null;

    final proteinOverride = double.tryParse(_proteinCtrl.text.trim());
    final moistureOverride = double.tryParse(_moistureCtrl.text.trim());
    final nutrition = (proteinOverride != null || moistureOverride != null)
        ? NutritionMetrics(
            crudeProteinPct: proteinOverride ?? parsed.nutrition.crudeProteinPct,
            crudeFatPct: parsed.nutrition.crudeFatPct,
            crudeFiberPct: parsed.nutrition.crudeFiberPct,
            moisturePct: moistureOverride ?? parsed.nutrition.moisturePct,
            isWetFood: _isWetFood,
          )
        : null;

    final overrideText = _ingredientsOverrideCtrl.text.trim();
    final ingredientsOverride = overrideText.isNotEmpty
        ? widget.appState.analyzer.parser.extractIngredients(overrideText)
        : null;

    final record = widget.appState.analyzer.analyze(
      id: widget.appState.newId(),
      productName: _nameCtrl.text.trim(),
      brand: _brandCtrl.text.trim(),
      rawLabelText: raw,
      pet: widget.appState.activePet,
      nutritionOverride: nutrition,
      ingredientsOverride: ingredientsOverride,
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

  @override
  Widget build(BuildContext context) {
    final currency = widget.appState.currencySymbol;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Scan food label')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // Active pet selector
              Align(
                alignment: Alignment.centerLeft,
                child: PetAvatarChip(
                  pet: widget.appState.activePet,
                  onTap: () => AppRoutes.push(
                    context,
                    PetsScreen(appState: widget.appState),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Camera capture & gallery upload card or preview
              if (_imageBytes != null)
                LabelImagePreview(
                  imageBytes: _imageBytes!,
                  fileName: _imageName,
                  isProcessing: _isProcessing,
                  processingStatus: _processingStatus,
                  uploadedSuccessfully: _uploadedSuccessfully,
                  onRetakeCamera: () => _pickImage(ImageSource.camera),
                  onPickGallery: () => _pickImage(ImageSource.gallery),
                  onRemove: _removeImage,
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colors.primaryContainer,
                              child: Icon(
                                Icons.add_a_photo_outlined,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Label photo capture',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    'Capture with camera or upload from gallery, then crop around the ingredient list.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (_isProcessing) ...[
                          const SizedBox(height: 14),
                          const LinearProgressIndicator(),
                          const SizedBox(height: 8),
                          Text(
                            _processingStatus,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: const Text('Capture photo'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Upload from gallery'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Quick sample labels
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
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _refreshParsedPreview,
                  icon: const Icon(Icons.auto_fix_high_outlined),
                  label: const Text('Extract & review structured data'),
                ),
              ),
              if (_previewParsed != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Structured OCR preview (${_previewParsed!.ingredients.length} ingredients)',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        if (_previewParsed!.appliedCorrections.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Auto-corrected OCR typos: ${_previewParsed!.appliedCorrections.join(', ')}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.safeColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (_previewParsed!.missingFields.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _previewParsed!.missingFields
                                .map(
                                  (f) => Chip(
                                    visualDensity: VisualDensity.compact,
                                    avatar: const Icon(
                                      Icons.info_outline,
                                      size: 14,
                                      color: AppTheme.cautionColor,
                                    ),
                                    label: Text('Missing: $f'),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: 10),
                        TextField(
                          controller: _ingredientsOverrideCtrl,
                          minLines: 2,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Corrected ingredients (comma-separated)',
                            helperText:
                                'Fix spelling errors or missing separators before analysis.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _priceCtrl,
                      onChanged: (_) => setState(() {}),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Pack price ($currency)',
                        prefixIcon: const Icon(Icons.payments_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: currency,
                      decoration: const InputDecoration(labelText: 'Currency'),
                      items: AppConstants.currencyOptions
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          widget.appState.setCurrencySymbol(val);
                          setState(() {});
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _weightCtrl,
                      onChanged: (_) => setState(() {}),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Pack weight (${_weightUnit.label})',
                        prefixIcon: const Icon(Icons.scale_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<WeightUnit>(
                      initialValue: _weightUnit,
                      decoration: const InputDecoration(labelText: 'Unit'),
                      items: WeightUnit.values
                          .map((u) => DropdownMenuItem(value: u, child: Text(u.label)))
                          .toList(),
                      onChanged: (unit) {
                        if (unit != null) setState(() => _weightUnit = unit);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Builder(
                builder: (_) {
                  final p = double.tryParse(_priceCtrl.text.trim());
                  final w = double.tryParse(_weightCtrl.text.trim());
                  final previewPrice = (p != null && p > 0 && w != null && w > 0)
                      ? PriceMetrics.fromUnit(
                          price: p,
                          weight: w,
                          unit: _weightUnit,
                          currency: currency,
                        )
                      : null;
                  final perKg = previewPrice?.pricePerKg;
                  return Text(
                    perKg != null
                        ? 'Calculated price/kg: ${AppFormatters.currency(perKg, symbol: currency)} / kg'
                        : 'Price/kg: Unavailable (enter confirmed pack price & weight)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: perKg != null
                              ? AppTheme.safeColor
                              : colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  );
                },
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
