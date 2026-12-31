import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/pet_profile.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class PetFormScreen extends StatefulWidget {
  const PetFormScreen({
    super.key,
    required this.appState,
    this.existingPet,
  });

  final AppState appState;
  final PetProfile? existingPet;

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _breedCtrl;
  late final TextEditingController _ageMonthsCtrl;
  late final TextEditingController _weightKgCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _customSensitivityCtrl;
  late Species _species;
  late Set<String> _allergies;
  late bool _isActive;

  bool get _isEditing => widget.existingPet != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingPet;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _breedCtrl = TextEditingController(text: p?.breed ?? '');
    _ageMonthsCtrl = TextEditingController(text: (p?.ageMonths ?? 18).toString());
    _weightKgCtrl = TextEditingController(
      text: p != null ? p.weightKg.toString() : '5',
    );
    _notesCtrl = TextEditingController(text: p?.healthNotes ?? '');
    _customSensitivityCtrl = TextEditingController();
    _species = p?.species ?? Species.dog;
    _allergies = {...?p?.allergies};
    _isActive = p?.isActive ?? widget.appState.pets.isEmpty;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _ageMonthsCtrl.dispose();
    _weightKgCtrl.dispose();
    _notesCtrl.dispose();
    _customSensitivityCtrl.dispose();
    super.dispose();
  }

  void _addCustomSensitivity() {
    final text = _customSensitivityCtrl.text.trim();
    if (text.isEmpty) return;
    final normalized = text[0].toUpperCase() + text.substring(1);
    setState(() {
      _allergies.add(normalized);
      _customSensitivityCtrl.clear();
    });
  }

  PetProfile _buildPreviewPet() {
    final months = int.tryParse(_ageMonthsCtrl.text.trim()) ?? 12;
    final weight = double.tryParse(_weightKgCtrl.text.trim()) ?? 5.0;
    return PetProfile(
      id: widget.existingPet?.id ?? widget.appState.newId(),
      name: _nameCtrl.text.trim(),
      species: _species,
      breed: _breedCtrl.text.trim(),
      ageMonths: months.clamp(1, 300),
      weightKg: weight > 0 ? weight : 1.0,
      allergies: _allergies.toList()..sort(),
      healthNotes: _notesCtrl.text.trim(),
      isActive: _isActive,
      createdAt: widget.existingPet?.createdAt ?? DateTime.now(),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.appState.upsertPet(_buildPreviewPet());
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final preview = _buildPreviewPet();
    final speciesColor =
        _species == Species.cat ? AppTheme.catColor : AppTheme.dogColor;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit pet profile' : 'Add pet')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Species',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SegmentedButton<Species>(
                  segments: const [
                    ButtonSegment(
                      value: Species.dog,
                      icon: Icon(Icons.pets_outlined),
                      label: Text('Dog'),
                    ),
                    ButtonSegment(
                      value: Species.cat,
                      icon: Icon(Icons.pets),
                      label: Text('Cat'),
                    ),
                  ],
                  selected: {_species},
                  onSelectionChanged: (selection) =>
                      setState(() => _species = selection.first),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Pet name *',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a pet name' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _breedCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Breed (optional)',
                    prefixIcon: Icon(Icons.info_outline),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ageMonthsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Age (months) *',
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          final n = int.tryParse(v?.trim() ?? '');
                          if (n == null || n < 1 || n > 300) {
                            return 'Enter 1–300';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _weightKgCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Weight (kg) *',
                          prefixIcon: Icon(Icons.monitor_weight_outlined),
                        ),
                        validator: (v) {
                          final n = double.tryParse(v?.trim() ?? '');
                          if (n == null || n <= 0 || n > 120) {
                            return 'Enter > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    avatar: Icon(Icons.auto_awesome, size: 16, color: speciesColor),
                    label: Text(
                      'Detected life stage: '
                      '${preview.lifeStage.labelForSpecies(_species)} '
                      '(${preview.formattedAge})',
                      style: TextStyle(
                        color: speciesColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Owner-reported ingredient sensitivities',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: {
                    ...AppConstants.commonAllergens,
                    ..._allergies,
                  }.map((allergen) {
                    final selected = _allergies.contains(allergen);
                    return FilterChip(
                      label: Text(allergen),
                      selected: selected,
                      onSelected: (value) {
                        setState(() {
                          if (value) {
                            _allergies.add(allergen);
                          } else {
                            _allergies.remove(allergen);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customSensitivityCtrl,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addCustomSensitivity(),
                        decoration: const InputDecoration(
                          labelText: 'Add custom sensitivity',
                          hintText: 'e.g. Pea protein, Turkey, Red 40',
                          prefixIcon: Icon(Icons.add_alert_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      onPressed: _addCustomSensitivity,
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Health notes (optional)',
                    hintText: 'e.g. sensitive stomach, weight management',
                    prefixIcon: Icon(Icons.note_alt_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Set as active pet'),
                  subtitle: const Text(
                    'New scans are automatically evaluated for this pet.',
                  ),
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_isEditing ? 'Save changes' : 'Create profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
