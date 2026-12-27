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

/// Opens the quick song editor bottom sheet used by Library, Camelot, and BPM.
Future<TrackIdea?> showTrackIdeaEditor(
  BuildContext context, {
  TrackIdea? existing,
  MusicalKey? initialKey,
  double? initialBpm,
}) {
  return showModalBottomSheet<TrackIdea>(
    context: context,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
    isScrollControlled: true,
    backgroundColor: AppTheme.bgCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _IdeaEditorSheet(
      existing: existing,
      initialKey: initialKey,
      initialBpm: initialBpm,
    ),
  );
}

enum _StatusFilter {
  all('All', null),
  toAdd('To Add', false),
  added('Added', true);

  const _StatusFilter(this.label, this.doneValue);
  final String label;
  final bool? doneValue;
}

class _VaultScreenState extends ConsumerState<VaultScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _StatusFilter _statusFilter = _StatusFilter.all;
  String? _tagFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportBackup() async {
    try {
      final ideas = await ref.read(vaultRepositoryProvider).getAllIdeas();
      await JsonBackupService.exportAndShare(ideas);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported ${ideas.length} song(s) to JSON.')),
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

      await ref.read(vaultRepositoryProvider).mergeIdeas(imported);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported ${imported.length} song(s).')),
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

  Future<void> _openEditor({TrackIdea? existing}) async {
    HapticFeedback.selectionClick();
    final result = await showTrackIdeaEditor(context, existing: existing);
    if (result != null) {
      await ref.read(vaultRepositoryProvider).upsertIdea(result);
    }
  }

  Future<void> _confirmDelete(TrackIdea idea) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Remove song?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Remove "${idea.title}" from Library?',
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusControl),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(vaultRepositoryProvider).deleteIdea(idea.id);
    }
  }

  Future<void> _pickTagFilter() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pagePadding,
              12,
              AppTheme.pagePadding,
              16,
            ),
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
                const Center(
                  child: Text(
                    'Filter by Tag',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: AppTheme.gridGap,
                  runSpacing: AppTheme.gridGap,
                  alignment: WrapAlignment.center,
                  children: kIdeaTags.map((tag) {
                    final active = _tagFilter == tag;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.pop(ctx, tag);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: active ? AppTheme.bgPillActive : AppTheme.bgElevated,
                          borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                          border: Border.all(
                            color: active ? AppTheme.textSecondary : AppTheme.border,
                          ),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                            color: active ? AppTheme.textPrimary : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (selected != null) {
      setState(() => _tagFilter = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ideasAsync = ref.watch(trackIdeasStreamProvider);

    final topPad = MinimalHeader.topClearance(context);
    final bottomPad = MinimalHeader.bottomNavClearance(context);
    final hPad = AppTheme.responsiveHorizontalPadding(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: topPad),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  hPad.left,
                  0,
                  hPad.right,
                  AppTheme.elementGap,
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search songs, artists, or notes',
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
                          child: PillSegmentedControl<_StatusFilter>(
                            values: _StatusFilter.values,
                            selected: _statusFilter,
                            labelBuilder: (s) => s.label,
                            onSelected: (s) => setState(() => _statusFilter = s),
                          ),
                        ),
                        const SizedBox(width: AppTheme.gridGap),
                        _TagFilterButton(
                          tagFilter: _tagFilter,
                          onTap: () {
                            if (_tagFilter != null) {
                              setState(() => _tagFilter = null);
                            } else {
                              _pickTagFilter();
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ideasAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading vault: $err')),
                  data: (allIdeas) {
                    final filtered = VaultRepository.filterIdeas(
                      allIdeas,
                      query: _searchQuery,
                      tagFilter: _tagFilter,
                      doneFilter: _statusFilter.doneValue,
                    );

                    if (allIdeas.isEmpty) {
                      return _EmptyVaultState(
                        title: 'No songs yet',
                        subtitle:
                            'Save songs you hear so you can add them to your DJ app later.',
                        onAction: () => _openEditor(),
                      );
                    }
                    if (filtered.isEmpty) {
                      return const _EmptyVaultState(
                        title: 'No matches',
                        subtitle: 'Try adjusting your search or filter.',
                      );
                    }

                    return ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        hPad.left,
                        0,
                        hPad.right,
                        bottomPad + 60,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppTheme.gridGap),
                      itemBuilder: (context, index) {
                        final idea = filtered[index];
                        return _IdeaCard(
                          idea: idea,
                          onToggleDone: () {
                            HapticFeedback.selectionClick();
                            ref.read(vaultRepositoryProvider).toggleDone(idea);
                          },
                          onEdit: () => _openEditor(existing: idea),
                          onDelete: () => _confirmDelete(idea),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: MinimalHeader(
              title: 'Library',
              actions: [
                MinimalIconButton(
                  icon: Icons.file_upload_outlined,
                  tooltip: 'Import JSON',
                  isCircular: true,
                  onTap: _importBackup,
                ),
                const SizedBox(width: 6),
                MinimalIconButton(
                  icon: Icons.file_download_outlined,
                  tooltip: 'Export JSON',
                  isCircular: true,
                  onTap: _exportBackup,
                ),
              ],
            ),
          ),
          if (ideasAsync.valueOrNull?.isNotEmpty == true)
            Positioned(
              right: hPad.right,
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
                    onPressed: () => _openEditor(),
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text(
                      'Add Song',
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

class _TagFilterButton extends StatelessWidget {
  const _TagFilterButton({
    required this.tagFilter,
    required this.onTap,
  });

  final String? tagFilter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = tagFilter != null;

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
          isActive ? '$tagFilter ×' : 'Tag',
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
    final hPad = AppTheme.responsiveHorizontalPadding(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        hPad.left,
        0,
        hPad.right,
        MinimalHeader.bottomNavClearance(context),
      ),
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
                Icons.bookmark_border_rounded,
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
              SizedBox(
                height: AppTheme.controlHeight,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.textPrimary,
                    foregroundColor: AppTheme.bgScaffold,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                    ),
                  ),
                  onPressed: onAction,
                  child: const Text(
                    'Add Song',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Color _tagColor(String tag) {
  switch (tag) {
    case 'Opener':
      return AppTheme.accentSage;
    case 'Peak':
      return AppTheme.accentSand;
    case 'Sample':
      return AppTheme.accentSlate;
    case 'Mashup':
      return AppTheme.accentMutedViolet;
    default:
      return AppTheme.textSecondary;
  }
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard({
    required this.idea,
    required this.onToggleDone,
    required this.onEdit,
    required this.onDelete,
  });

  final TrackIdea idea;
  final VoidCallback onToggleDone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final hasMeta = idea.bpm != null || (idea.camelotKey?.isNotEmpty ?? false);

    return InkWell(
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      onTap: onEdit,
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggleDone,
              child: Padding(
                padding: const EdgeInsets.only(top: 2, right: 12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: idea.isDone ? AppTheme.textPrimary : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: idea.isDone ? AppTheme.textPrimary : AppTheme.border,
                      width: 1.5,
                    ),
                  ),
                  child: idea.isDone
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: AppTheme.bgScaffold,
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    idea.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: idea.isDone ? AppTheme.textMuted : AppTheme.textPrimary,
                      decoration: idea.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (idea.artist.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      idea.artist,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: idea.isDone ? AppTheme.textMuted : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      MinimalTag(label: idea.tag, color: _tagColor(idea.tag)),
                      if (hasMeta)
                        Text(
                          [
                            if (idea.bpm != null) '${idea.bpm!.toStringAsFixed(1)} BPM',
                            if (idea.camelotKey != null && idea.camelotKey!.isNotEmpty)
                              idea.camelotKey!,
                          ].join(' · '),
                          style: AppTheme.monoReadout.copyWith(
                            fontSize: 11.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  if (idea.notes.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      idea.notes,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Delete idea',
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppTheme.textMuted,
                size: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdeaEditorSheet extends StatefulWidget {
  const _IdeaEditorSheet({
    this.existing,
    this.initialKey,
    this.initialBpm,
  });
  final TrackIdea? existing;
  final MusicalKey? initialKey;
  final double? initialBpm;

  @override
  State<_IdeaEditorSheet> createState() => _IdeaEditorSheetState();
}

class _IdeaEditorSheetState extends State<_IdeaEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _artist;
  late final TextEditingController _bpm;
  late final TextEditingController _notes;
  late String _tag;
  MusicalKey? _camelotKey;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _artist = TextEditingController(text: e?.artist ?? '');
    final initialBpmValue = e?.bpm ?? widget.initialBpm;
    _bpm = TextEditingController(
      text: initialBpmValue != null ? initialBpmValue.toStringAsFixed(1) : '',
    );
    _notes = TextEditingController(text: e?.notes ?? '');
    _tag = e?.tag ?? 'Idea';
    _camelotKey = (e?.camelotKey != null)
        ? CamelotMath.fromCamelot(e!.camelotKey!)
        : widget.initialKey;
  }

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _bpm.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final rawBpm = _bpm.text.trim();
    final parsedBpm = rawBpm.isEmpty ? null : double.tryParse(rawBpm);

    final idea = TrackIdea(
      id: widget.existing?.id ?? const Uuid().v4(),
      title: _title.text.trim(),
      artist: _artist.text.trim(),
      tag: _tag,
      bpm: parsedBpm,
      camelotKey: _camelotKey?.camelot,
      notes: _notes.text.trim(),
      isDone: widget.existing?.isDone ?? false,
      createdAt: widget.existing?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
    );
    Navigator.pop(context, idea);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Pinned header: stays reachable above keyboard & clear of notch.
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pagePadding,
                  10,
                  AppTheme.pagePadding,
                  12,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: MinimalIconButton(
                            icon: Icons.close_rounded,
                            tooltip: 'Close',
                            isCircular: true,
                            onTap: () => Navigator.pop(context),
                          ),
                        ),
                        Text(
                          widget.existing == null ? 'Add Song' : 'Edit Song',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Tooltip(
                            message: 'Save',
                            child: Material(
                              color: AppTheme.textPrimary,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  _save();
                                },
                                child: const SizedBox(
                                  width: 38,
                                  height: 38,
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: AppTheme.bgScaffold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pagePadding,
                    14,
                    AppTheme.pagePadding,
                    16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _title,
                        autofocus: widget.existing == null,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Song Title',
                          hintText: 'e.g. Delilah (pull me out of this)',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: AppTheme.gridGap),
                      TextFormField(
                        controller: _artist,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Artist (optional)',
                        ),
                      ),
                      const SizedBox(height: AppTheme.elementGap),
                      const Text('Tag', style: AppTheme.caption),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: kIdeaTags.map((tag) {
                          final active = _tag == tag;
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _tag = tag);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 140),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppTheme.bgPillActive
                                    : AppTheme.bgElevated,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusPill),
                                border: Border.all(
                                  color: active
                                      ? AppTheme.textSecondary
                                      : AppTheme.border,
                                ),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight:
                                      active ? FontWeight.w600 : FontWeight.w500,
                                  color: active
                                      ? AppTheme.textPrimary
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppTheme.elementGap),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _OptionalKeyButton(
                              selectedKey: _camelotKey,
                              onSelected: (k) => setState(() => _camelotKey = k),
                              onClear: () => setState(() => _camelotKey = null),
                            ),
                          ),
                          const SizedBox(width: AppTheme.gridGap),
                          Expanded(
                            flex: 4,
                            child: SizedBox(
                              height: AppTheme.keyButtonHeight,
                              child: TextFormField(
                                controller: _bpm,
                                expands: true,
                                maxLines: null,
                                textAlignVertical: TextAlignVertical.center,
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                style: AppTheme.monoReadout.copyWith(fontSize: 16),
                                decoration:
                                    const InputDecoration(labelText: 'BPM (opt)'),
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
                          labelText: 'Notes (optional)',
                          hintText: 'Good opener, check drop at 01:30',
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
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusControl),
                            ),
                          ),
                          onPressed: _save,
                          child: const Text(
                            'Save',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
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

class _OptionalKeyButton extends StatelessWidget {
  const _OptionalKeyButton({
    required this.selectedKey,
    required this.onSelected,
    required this.onClear,
  });

  final MusicalKey? selectedKey;
  final ValueChanged<MusicalKey> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.bgElevated,
      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
        onTap: () async {
          HapticFeedback.selectionClick();
          final picked = await showCamelotKeyPicker(
            context,
            initialKey: selectedKey,
            title: 'Key (optional)',
          );
          if (picked != null) onSelected(picked);
        },
        child: Container(
          height: AppTheme.keyButtonHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusControl),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Key (opt)', style: AppTheme.caption.copyWith(fontSize: 10.5)),
                      const SizedBox(height: 2),
                      Text(
                        selectedKey == null
                            ? 'None'
                            : '${selectedKey!.camelot} · ${selectedKey!.standardName}',
                        maxLines: 1,
                        style: AppTheme.monoReadout.copyWith(
                          fontSize: 15,
                          color: selectedKey == null
                              ? AppTheme.textMuted
                              : AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (selectedKey != null)
                GestureDetector(
                  onTap: onClear,
                  child: const Icon(Icons.close_rounded, size: 16, color: AppTheme.textMuted),
                )
              else
                const Icon(Icons.unfold_more_rounded, size: 14, color: AppTheme.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
