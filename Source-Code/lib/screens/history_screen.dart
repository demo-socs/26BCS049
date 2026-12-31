import 'package:material_ui/material_ui.dart';

import '../models/pet_profile.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/safety_badge.dart';
import 'scan_result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.appState});

  final AppState? appState;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchCtrl = TextEditingController();
  Species? _speciesFilter;
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmClearAll(AppState state) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all scan history?'),
        content: const Text(
          'This removes every saved scan and clears the comparison shortlist.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.toxicColor),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.clearScans();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    if (state == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Scan history')),
        body: const EmptyState(
          icon: Icons.history_outlined,
          title: 'No saved calculations',
          message: 'Scanned pet foods are saved offline here automatically.',
        ),
      );
    }

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final filtered = state.queryScans(
          query: _searchCtrl.text,
          species: _speciesFilter,
          favoritesOnly: _favoritesOnly,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Scan history'),
            actions: [
              if (state.scans.isNotEmpty)
                IconButton(
                  tooltip: 'Clear all history',
                  onPressed: () => _confirmClearAll(state),
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Column(
                      children: [
                        TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search product, brand, or ingredient...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchCtrl.text.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.clear),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              FilterChip(
                                label: const Text('All'),
                                selected: _speciesFilter == null && !_favoritesOnly,
                                onSelected: (_) => setState(() {
                                  _speciesFilter = null;
                                  _favoritesOnly = false;
                                }),
                              ),
                              const SizedBox(width: 8),
                              FilterChip(
                                label: const Text('Dogs'),
                                selected: _speciesFilter == Species.dog,
                                onSelected: (v) => setState(
                                  () => _speciesFilter = v ? Species.dog : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilterChip(
                                label: const Text('Cats'),
                                selected: _speciesFilter == Species.cat,
                                onSelected: (v) => setState(
                                  () => _speciesFilter = v ? Species.cat : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilterChip(
                                avatar: const Icon(Icons.favorite, size: 16),
                                label: const Text('Favorites'),
                                selected: _favoritesOnly,
                                onSelected: (v) =>
                                    setState(() => _favoritesOnly = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? EmptyState(
                            icon: Icons.history_outlined,
                            title: state.scans.isEmpty
                                ? 'No saved scans yet'
                                : 'No matching scans',
                            message: state.scans.isEmpty
                                ? 'Scanned pet foods are saved offline here automatically.'
                                : 'Try clearing your search or filter chips.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final scan = filtered[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  onTap: () => AppRoutes.push(
                                    context,
                                    ScanResultScreen(
                                      appState: state,
                                      record: scan,
                                    ),
                                  ),
                                  title: Text(
                                    scan.productName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${scan.suitabilityScore}/100 • '
                                    '${scan.warningCount} warning(s) • '
                                    '${AppFormatters.shortDate(scan.scannedAt)}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SafetyBadge.forVerdict(
                                        scan.suitabilityVerdict,
                                        compact: true,
                                      ),
                                      IconButton(
                                        tooltip: 'Delete scan',
                                        onPressed: () =>
                                            state.deleteScan(scan.id),
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
