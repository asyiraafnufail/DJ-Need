import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../harmonic_lab/domain/camelot_math.dart';
import '../data/vault_repository.dart';
import '../domain/json_backup_service.dart';

class VaultScreen extends ConsumerStatefulWidget {
  const VaultScreen({super.key});

  @override
  ConsumerState<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends ConsumerState<VaultScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _keyFilter;
  _BpmFilterPreset _bpmPreset = _BpmFilterPreset.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportBackup() async {
    try {
      final pairs = await ref.read(vaultRepositoryProvider).getAllPairs();
      await JsonBackupService.exportAndShare(pairs);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported ${pairs.length} mashup pair(s) to JSON.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _importBackup() async {
    try {
      final imported = await JsonBackupService.pickAndImport();
      if (imported == null) return;

      await ref.read(vaultRepositoryProvider).mergePairs(imported);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported ${imported.length} mashup pair(s).')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }

  Future<void> _openPairEditor({MashupPair? existing}) async {
    final result = await showModalBottomSheet<MashupPair>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => _PairEditorSheet(existing: existing),
    );
    if (result != null) {
      await ref.read(vaultRepositoryProvider).upsertPair(result);
    }
  }

  Future<void> _confirmDelete(MashupPair pair) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text('Delete Mashup Pair?'),
        content: Text(
          'Remove "${pair.trackATitle} × ${pair.trackBTitle}" from your local Vault?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCoral),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(vaultRepositoryProvider).deletePair(pair.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pairsAsync = ref.watch(mashupPairsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DJNeed · Vault'),
        actions: [
          IconButton(
            tooltip: 'Import JSON backup',
            onPressed: _importBackup,
            icon: const Icon(Icons.file_upload_outlined),
          ),
          IconButton(
            tooltip: 'Export JSON backup',
            onPressed: _exportBackup,
            icon: const Icon(Icons.file_download_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accentCyan,
        foregroundColor: const Color(0xFF001A1F),
        onPressed: () => _openPairEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Pair', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search track title, key, or notes...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final preset in _BpmFilterPreset.values) ...[
                        ChoiceChip(
                          label: Text(preset.label),
                          selected: _bpmPreset == preset,
                          onSelected: (_) => setState(() => _bpmPreset = preset),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (_keyFilter != null)
                        InputChip(
                          label: Text('Key: $_keyFilter'),
                          selected: true,
                          onDeleted: () => setState(() => _keyFilter = null),
                        )
                      else
                        ActionChip(
                          avatar: const Icon(Icons.music_note_rounded, size: 15),
                          label: const Text('Filter Key'),
                          onPressed: _pickKeyFilter,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: pairsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text('Error loading vault: $err'),
              ),
              data: (allPairs) {
                final filtered = VaultRepository.filterPairs(
                  allPairs,
                  query: _searchQuery,
                  keyFilter: _keyFilter,
                  minBpm: _bpmPreset.minBpm,
                  maxBpm: _bpmPreset.maxBpm,
                );

                if (allPairs.isEmpty) {
                  return const _EmptyVaultState(
                    title: 'Vault is Empty',
                    subtitle: 'Save mashup pairs with target BPM, pitch shift, and transition notes.',
                  );
                }
                if (filtered.isEmpty) {
                  return const _EmptyVaultState(
                    title: 'No Matching Pairs',
                    subtitle: 'Try adjusting your search query, key, or BPM filter.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final pair = filtered[index];
                    return _MashupPairCard(
                      pair: pair,
                      onEdit: () => _openPairEditor(existing: pair),
                      onDelete: () => _confirmDelete(pair),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickKeyFilter() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text('Filter by Camelot Key'),
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: CamelotMath.allKeys
                .map(
                  (k) => ActionChip(
                    label: Text(k.camelot),
                    onPressed: () => Navigator.pop(ctx, k.camelot),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
    if (selected != null) {
      setState(() => _keyFilter = selected);
    }
  }
}

enum _BpmFilterPreset {
  all('All BPM', null, null),
  slow('68–109', 68, 109.99),
  house('110–132', 110, 132.99),
  fast('133+', 133, null);

  const _BpmFilterPreset(this.label, this.minBpm, this.maxBpm);
  final String label;
  final double? minBpm;
  final double? maxBpm;
}

class _EmptyVaultState extends StatelessWidget {
  const _EmptyVaultState({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 46, color: AppTheme.textMuted),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _MashupPairCard extends StatelessWidget {
  const _MashupPairCard({
    required this.pair,
    required this.onEdit,
    required this.onDelete,
  });

  final MashupPair pair;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final shiftSign = pair.pitchShiftSemitones > 0 ? '+' : '';
    final shiftText =
        '$shiftSign${pair.pitchShiftSemitones.toStringAsFixed(0)} st ($shiftSign${pair.pitchShiftCents.toStringAsFixed(0)} ¢)';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pair.trackATitle,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${pair.trackAKey} · ${pair.trackABpm.toStringAsFixed(1)} BPM',
                          style: AppTheme.monoReadout.copyWith(
                            fontSize: 11.5,
                            color: AppTheme.accentCyan,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          pair.trackBTitle,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${pair.trackBKey} · ${pair.trackBBpm.toStringAsFixed(1)} BPM',
                          style: AppTheme.monoReadout.copyWith(
                            fontSize: 11.5,
                            color: AppTheme.accentViolet,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete pair',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.textMuted, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (pair.targetBpm != null)
                    _TagChip(
                      label: 'Target ${pair.targetBpm!.toStringAsFixed(1)} BPM',
                      color: AppTheme.accentEmerald,
                    ),
                  _TagChip(
                    label: 'Shift $shiftText',
                    color: AppTheme.accentAmber,
                  ),
                ],
              ),
              if (pair.notes.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  pair.notes,
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary, height: 1.35),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}

class _PairEditorSheet extends StatefulWidget {
  const _PairEditorSheet({this.existing});
  final MashupPair? existing;

  @override
  State<_PairEditorSheet> createState() => _PairEditorSheetState();
}

class _PairEditorSheetState extends State<_PairEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _aTitle;
  late final TextEditingController _aBpm;
  late final TextEditingController _bTitle;
  late final TextEditingController _bBpm;
  late final TextEditingController _targetBpm;
  late final TextEditingController _notes;
  late MusicalKey _aKey;
  late MusicalKey _bKey;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _aTitle = TextEditingController(text: e?.trackATitle ?? '');
    _aBpm = TextEditingController(text: e != null ? e.trackABpm.toStringAsFixed(1) : '124.0');
    _bTitle = TextEditingController(text: e?.trackBTitle ?? '');
    _bBpm = TextEditingController(text: e != null ? e.trackBBpm.toStringAsFixed(1) : '126.0');
    _targetBpm = TextEditingController(
      text: e?.targetBpm != null ? e!.targetBpm!.toStringAsFixed(1) : '',
    );
    _notes = TextEditingController(text: e?.notes ?? '');
    _aKey = (e != null ? CamelotMath.fromCamelot(e.trackAKey) : null) ??
        CamelotMath.fromCamelot('9A')!;
    _bKey = (e != null ? CamelotMath.fromCamelot(e.trackBKey) : null) ??
        CamelotMath.fromCamelot('10A')!;
  }

  @override
  void dispose() {
    _aTitle.dispose();
    _aBpm.dispose();
    _bTitle.dispose();
    _bBpm.dispose();
    _targetBpm.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final shift = CamelotMath.calculateShortestPitchShift(_aKey, _bKey);
    final rawTarget = _targetBpm.text.trim();
    final target = rawTarget.isEmpty ? null : double.tryParse(rawTarget);

    final pair = MashupPair(
      id: widget.existing?.id ?? const Uuid().v4(),
      trackATitle: _aTitle.text.trim(),
      trackAKey: _aKey.camelot,
      trackABpm: double.parse(_aBpm.text.trim()),
      trackBTitle: _bTitle.text.trim(),
      trackBKey: _bKey.camelot,
      trackBBpm: double.parse(_bBpm.text.trim()),
      targetBpm: target,
      pitchShiftSemitones: shift.semitones.toDouble(),
      pitchShiftCents: shift.cents.toDouble(),
      notes: _notes.text.trim(),
      createdAt: widget.existing?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
    );
    Navigator.pop(context, pair);
  }

  @override
  Widget build(BuildContext context) {
    final shift = CamelotMath.calculateShortestPitchShift(_aKey, _bKey);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null ? 'New Mashup Pair' : 'Edit Mashup Pair',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _aTitle,
                decoration: const InputDecoration(labelText: 'Track A Title'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<MusicalKey>(
                      initialValue: _aKey,
                      decoration: const InputDecoration(labelText: 'Key A'),
                      dropdownColor: AppTheme.bgElevated,
                      items: CamelotMath.allKeys
                          .map((k) => DropdownMenuItem(value: k, child: Text(k.displayLabel)))
                          .toList(),
                      onChanged: (k) {
                        if (k != null) setState(() => _aKey = k);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _aBpm,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Track A BPM'),
                      validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _bTitle,
                decoration: const InputDecoration(labelText: 'Track B Title'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<MusicalKey>(
                      initialValue: _bKey,
                      decoration: const InputDecoration(labelText: 'Key B'),
                      dropdownColor: AppTheme.bgElevated,
                      items: CamelotMath.allKeys
                          .map((k) => DropdownMenuItem(value: k, child: Text(k.displayLabel)))
                          .toList(),
                      onChanged: (k) {
                        if (k != null) setState(() => _bKey = k);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _bBpm,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Track B BPM'),
                      validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _targetBpm,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Target BPM (optional)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.bgElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Text(
                      '${shift.formattedSemitones} (${shift.formattedCents})',
                      style: AppTheme.monoReadout.copyWith(fontSize: 12, color: AppTheme.accentAmber),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Transition Notes / Timestamps',
                  hintText: 'e.g. Swap bass at 01:45, loop vocal 02:10',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.accentCyan,
                  foregroundColor: const Color(0xFF001A1F),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _save,
                child: const Text('Save Mashup Pair', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
