import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/studio_components.dart';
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
          SnackBar(content: Text('Exported ${pairs.length} pair(s) to JSON.')),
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
          SnackBar(content: Text('Imported ${imported.length} pair(s).')),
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
    HapticFeedback.selectionClick();
    final result = await showModalBottomSheet<MashupPair>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
        title: const Text(
          'Delete pair?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Remove "${pair.trackATitle} × ${pair.trackBTitle}" from Vault?',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentDanger,
              foregroundColor: AppTheme.textPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(vaultRepositoryProvider).deletePair(pair.id);
    }
  }

  Future<void> _pickKeyFilter() async {
    final current = _keyFilter != null ? CamelotMath.fromCamelot(_keyFilter!) : null;
    final selected = await showCamelotKeyPicker(
      context,
      initialKey: current,
      title: 'Filter by Key',
    );
    if (selected != null) {
      setState(() => _keyFilter = selected.camelot);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pairsAsync = ref.watch(mashupPairsStreamProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Column(
            children: [
              MinimalHeader(
                title: 'Vault',
                actions: [
                  MinimalIconButton(
                    icon: Icons.file_upload_outlined,
                    tooltip: 'Import JSON',
                    onTap: _importBackup,
                  ),
                  const SizedBox(width: 8),
                  MinimalIconButton(
                    icon: Icons.file_download_outlined,
                    tooltip: 'Export JSON',
                    onTap: _exportBackup,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pagePadding,
                  4,
                  AppTheme.pagePadding,
                  AppTheme.elementGap,
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search tracks, keys, or notes',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 19,
                          color: AppTheme.textMuted,
                        ),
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
                    const SizedBox(height: AppTheme.gridGap),
                    Row(
                      children: [
                        Expanded(
                          child: PillSegmentedControl<_BpmFilterPreset>(
                            values: _BpmFilterPreset.values,
                            selected: _bpmPreset,
                            labelBuilder: (p) => p.label,
                            onSelected: (p) => setState(() => _bpmPreset = p),
                          ),
                        ),
                        const SizedBox(width: AppTheme.gridGap),
                        _KeyFilterButton(
                          keyFilter: _keyFilter,
                          onTap: () {
                            if (_keyFilter != null) {
                              setState(() => _keyFilter = null);
                            } else {
                              _pickKeyFilter();
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: pairsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading vault: $err')),
                  data: (allPairs) {
                    final filtered = VaultRepository.filterPairs(
                      allPairs,
                      query: _searchQuery,
                      keyFilter: _keyFilter,
                      minBpm: _bpmPreset.minBpm,
                      maxBpm: _bpmPreset.maxBpm,
                    );

                    if (allPairs.isEmpty) {
                      return _EmptyVaultState(
                        title: 'No pairs saved',
                        subtitle:
                            'Save Track A and Track B pairs with target BPM, pitch shift, and transition notes.',
                        onAction: () => _openPairEditor(),
                      );
                    }
                    if (filtered.isEmpty) {
                      return const _EmptyVaultState(
                        title: 'No matches',
                        subtitle: 'Try adjusting your search or filter.',
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppTheme.pagePadding,
                        2,
                        AppTheme.pagePadding,
                        152,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppTheme.sectionGap),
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
          if (pairsAsync.valueOrNull?.isNotEmpty == true)
            Positioned(
              right: AppTheme.pagePadding,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 80),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.textPrimary,
                      foregroundColor: AppTheme.bgScaffold,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                      ),
                    ),
                    onPressed: () => _openPairEditor(),
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text(
                      'New Pair',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KeyFilterButton extends StatelessWidget {
  const _KeyFilterButton({
    required this.keyFilter,
    required this.onTap,
  });

  final String? keyFilter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = keyFilter != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 43,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? AppTheme.bgPillActive : AppTheme.bgElevated,
          borderRadius: BorderRadius.circular(AppTheme.radiusControl),
          border: Border.all(
            color: isActive ? AppTheme.textSecondary : AppTheme.border,
          ),
        ),
        child: Text(
          isActive ? '$keyFilter ×' : 'Key',
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive ? AppTheme.textPrimary : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

enum _BpmFilterPreset {
  all('All', null, null),
  slow('68–109', 68, 109.99),
  house('110–132', 110, 132.99),
  fast('133+', 133, null);

  const _BpmFilterPreset(this.label, this.minBpm, this.maxBpm);
  final String label;
  final double? minBpm;
  final double? maxBpm;
}

class _EmptyVaultState extends StatelessWidget {
  const _EmptyVaultState({
    required this.title,
    required this.subtitle,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.bgElevated,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.layers_rounded,
                size: 26,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            if (onAction != null) ...[
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.textPrimary,
                  foregroundColor: AppTheme.bgScaffold,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: onAction,
                child: const Text(
                  'Add Pair',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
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
    final shiftLabel =
        '$shiftSign${pair.pitchShiftSemitones.toStringAsFixed(0)} st ($shiftSign${pair.pitchShiftCents.toStringAsFixed(0)}¢)';

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onEdit,
      child: SurfaceCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pair.trackATitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${pair.trackAKey} · ${pair.trackABpm.toStringAsFixed(1)} BPM',
                        style: AppTheme.monoReadout.copyWith(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Delete pair',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.textMuted,
                    size: 19,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            InsetBox(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              borderRadius: 12,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (pair.targetBpm != null)
                    MinimalTag(
                      label: 'Target ${pair.targetBpm!.toStringAsFixed(1)} BPM',
                      color: AppTheme.accentSage,
                    ),
                  MinimalTag(
                    label: 'Shift $shiftLabel',
                    color: AppTheme.accentSand,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pair.trackBTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  '${pair.trackBKey} · ${pair.trackBBpm.toStringAsFixed(1)} BPM',
                  style: AppTheme.monoReadout.copyWith(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            if (pair.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 10),
              Text(
                pair.notes,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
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
      padding: EdgeInsets.fromLTRB(
        AppTheme.pagePadding,
        12,
        AppTheme.pagePadding,
        16 + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  widget.existing == null ? 'New Pair' : 'Edit Pair',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _aTitle,
                decoration: const InputDecoration(labelText: 'Track A Title'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppTheme.gridGap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 5,
                    child: MinimalKeyButton(
                      label: 'Key A',
                      selectedKey: _aKey,
                      onSelected: (k) => setState(() => _aKey = k),
                    ),
                  ),
                  const SizedBox(width: AppTheme.gridGap),
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: AppTheme.keyButtonHeight,
                      child: TextFormField(
                        controller: _aBpm,
                        expands: true,
                        maxLines: null,
                        textAlignVertical: TextAlignVertical.center,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: AppTheme.monoReadout.copyWith(fontSize: 16),
                        decoration: const InputDecoration(labelText: 'BPM A'),
                        validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid' : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.elementGap),
              TextFormField(
                controller: _bTitle,
                decoration: const InputDecoration(labelText: 'Track B Title'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppTheme.gridGap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 5,
                    child: MinimalKeyButton(
                      label: 'Key B',
                      selectedKey: _bKey,
                      onSelected: (k) => setState(() => _bKey = k),
                    ),
                  ),
                  const SizedBox(width: AppTheme.gridGap),
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: AppTheme.keyButtonHeight,
                      child: TextFormField(
                        controller: _bBpm,
                        expands: true,
                        maxLines: null,
                        textAlignVertical: TextAlignVertical.center,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: AppTheme.monoReadout.copyWith(fontSize: 16),
                        decoration: const InputDecoration(labelText: 'BPM B'),
                        validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid' : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.elementGap),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _targetBpm,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: AppTheme.monoReadout.copyWith(fontSize: 15),
                      decoration: const InputDecoration(labelText: 'Target BPM (optional)'),
                    ),
                  ),
                  const SizedBox(width: AppTheme.gridGap),
                  InsetBox(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Text(
                      '${shift.formattedSemitones} · ${shift.formattedCents}',
                      style: AppTheme.monoReadout.copyWith(
                        fontSize: 12.5,
                        color: AppTheme.accentSand,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.elementGap),
              TextFormField(
                controller: _notes,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Transition Notes',
                  hintText: 'Swap bass at 01:45, loop vocal 02:10',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: AppTheme.controlHeight,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.textPrimary,
                    foregroundColor: AppTheme.bgScaffold,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                    ),
                  ),
                  onPressed: _save,
                  child: const Text(
                    'Save Pair',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
