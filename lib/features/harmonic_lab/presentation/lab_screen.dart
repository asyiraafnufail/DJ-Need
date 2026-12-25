import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/studio_components.dart';
import '../domain/camelot_math.dart';
import 'widgets/camelot_wheel_painter.dart';

class LabScreen extends ConsumerStatefulWidget {
  const LabScreen({super.key});

  @override
  ConsumerState<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends ConsumerState<LabScreen> {
  MusicalKey _selectedKey = CamelotMath.fromCamelot('9A')!;
  MusicalKey _trackAKey = CamelotMath.fromCamelot('9A')!;
  MusicalKey _trackBKey = CamelotMath.fromCamelot('10A')!;

  final List<DateTime> _tapTimestamps = [];
  bool _tapPressed = false;

  void _handleTapDown() {
    HapticFeedback.lightImpact();
    final now = DateTime.now();

    if (_tapTimestamps.isNotEmpty &&
        now.difference(_tapTimestamps.last).inMilliseconds > 2500) {
      _tapTimestamps.clear();
    }

    _tapTimestamps.add(now);
    if (_tapTimestamps.length > 8) {
      _tapTimestamps.removeAt(0);
    }

    if (_tapTimestamps.length >= 2) {
      var totalMs = 0;
      for (var i = 1; i < _tapTimestamps.length; i++) {
        totalMs += _tapTimestamps[i]
            .difference(_tapTimestamps[i - 1])
            .inMilliseconds;
      }
      final avgMs = totalMs / (_tapTimestamps.length - 1);
      if (avgMs > 0) {
        final bpm = (60000.0 / avgMs).clamp(40.0, 240.0);
        ref.read(labBpmProvider.notifier).state = bpm;
      }
    }
    setState(() => _tapPressed = true);
  }

  void _handleTapUp() {
    if (_tapPressed) {
      setState(() => _tapPressed = false);
    }
  }

  void _nudgeBpm(double delta) {
    HapticFeedback.selectionClick();
    final current = ref.read(labBpmProvider);
    ref.read(labBpmProvider.notifier).state = (current + delta).clamp(40.0, 240.0);
  }

  Future<void> _editBpmDialog(double currentBpm) async {
    final controller = TextEditingController(text: currentBpm.toStringAsFixed(1));
    final updated = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Set Tempo',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: AppTheme.monoReadout.copyWith(fontSize: 26),
          textAlign: TextAlign.center,
          decoration: const InputDecoration(suffixText: 'BPM'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.textPrimary,
              foregroundColor: AppTheme.bgScaffold,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              final val = double.tryParse(controller.text.trim());
              if (val != null && val >= 30 && val <= 300) {
                Navigator.pop(ctx, val);
              }
            },
            child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null) {
      ref.read(labBpmProvider.notifier).state = updated;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bpm = ref.watch(labBpmProvider);
    final matches = CamelotMath.getHarmonicMatches(_selectedKey);
    final shift = CamelotMath.calculateShortestPitchShift(_trackAKey, _trackBKey);
    final delays = CamelotMath.calculateDelayTimes(bpm);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          const MinimalHeader(title: 'Lab'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                4,
                AppTheme.pagePadding,
                100,
              ),
              children: [
                _buildCamelotCard(matches),
                const SizedBox(height: AppTheme.sectionGap),
                _buildPitchShiftCard(shift),
                const SizedBox(height: AppTheme.sectionGap),
                _buildTempoDelayCard(bpm, delays),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCamelotCard(List<HarmonicMatch> matches) {
    return SurfaceCard(
      title: 'Camelot Wheel',
      child: Column(
        children: [
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wheelSize = constraints.maxWidth.clamp(240.0, 304.0);
                return GestureDetector(
                  onTapDown: (details) {
                    final hit = CamelotWheelPainter.keyAtPosition(
                      details.localPosition,
                      Size(wheelSize, wheelSize),
                    );
                    if (hit != null && hit != _selectedKey) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedKey = hit);
                    }
                  },
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: Size(wheelSize, wheelSize),
                      painter: CamelotWheelPainter(selectedKey: _selectedKey),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppTheme.elementGap),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppTheme.gridGap,
            crossAxisSpacing: AppTheme.gridGap,
            childAspectRatio: 2.55,
            children: matches.map((m) {
              final accent = switch (m.relation) {
                HarmonicRelation.sameKey => AppTheme.textPrimary,
                HarmonicRelation.energyUp => AppTheme.accentSage,
                HarmonicRelation.energyDown => AppTheme.accentSand,
                HarmonicRelation.relative => AppTheme.accentMutedViolet,
              };
              final label = switch (m.relation) {
                HarmonicRelation.sameKey => 'Selected',
                HarmonicRelation.energyUp => '+1 Energy',
                HarmonicRelation.energyDown => '-1 Energy',
                HarmonicRelation.relative => m.key.isMinor ? 'Relative Minor' : 'Relative Major',
              };
              return Material(
                color: AppTheme.bgElevated,
                borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedKey = m.key);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                      border: Border.all(
                        color: m.relation == HarmonicRelation.sameKey
                            ? AppTheme.textSecondary
                            : accent.withValues(alpha: 0.32),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${m.key.camelot} · ${m.key.standardName}',
                          style: AppTheme.monoReadout.copyWith(fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPitchShiftCard(PitchShiftResult shift) {
    final statusColor = shift.isHarmonicMatch ? AppTheme.accentSage : AppTheme.accentSand;

    return SurfaceCard(
      title: 'Pitch Shift',
      trailing: MinimalTag(
        label: shift.isHarmonicMatch ? 'Harmonic' : 'Shift',
        color: statusColor,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: MinimalKeyButton(
                  label: 'Track A',
                  selectedKey: _trackAKey,
                  onSelected: (k) => setState(() => _trackAKey = k),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.gridGap),
                child: MinimalIconButton(
                  icon: Icons.swap_horiz_rounded,
                  tooltip: 'Swap keys',
                  onTap: () => setState(() {
                    final tmp = _trackAKey;
                    _trackAKey = _trackBKey;
                    _trackBKey = tmp;
                  }),
                ),
              ),
              Expanded(
                child: MinimalKeyButton(
                  label: 'Track B',
                  selectedKey: _trackBKey,
                  onSelected: (k) => setState(() => _trackBKey = k),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.elementGap),
          InsetBox(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Semitones', style: AppTheme.caption),
                      const SizedBox(height: 2),
                      Text(
                        shift.formattedSemitones,
                        style: AppTheme.monoReadout.copyWith(fontSize: 20),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 32, color: AppTheme.border),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Cents', style: AppTheme.caption),
                      const SizedBox(height: 2),
                      Text(
                        shift.formattedCents,
                        style: AppTheme.monoReadout.copyWith(
                          fontSize: 20,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTempoDelayCard(double bpm, List<DelayTimeEntry> delays) {
    return SurfaceCard(
      title: 'Tempo & Delay',
      trailing: _tapTimestamps.isEmpty
          ? null
          : Text('${_tapTimestamps.length} taps', style: AppTheme.caption),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: InsetBox(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('BPM', style: AppTheme.caption),
                        const SizedBox(height: 2),
                        GestureDetector(
                          onTap: () => _editBpmDialog(bpm),
                          child: Text(
                            bpm.toStringAsFixed(1),
                            style: AppTheme.monoReadout.copyWith(
                              fontSize: 32,
                              height: 1.05,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _StepButton(label: '-1', onTap: () => _nudgeBpm(-1)),
                            const SizedBox(width: 6),
                            _StepButton(
                              label: 'Reset',
                              onTap: () => setState(() => _tapTimestamps.clear()),
                            ),
                            const SizedBox(width: 6),
                            _StepButton(label: '+1', onTap: () => _nudgeBpm(1)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.gridGap),
                Expanded(
                  flex: 5,
                  child: GestureDetector(
                    onTapDown: (_) => _handleTapDown(),
                    onTapUp: (_) => _handleTapUp(),
                    onTapCancel: _handleTapUp,
                    child: AnimatedScale(
                      scale: _tapPressed ? 0.96 : 1.0,
                      duration: const Duration(milliseconds: 70),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.textPrimary,
                          borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                        ),
                        child: const Center(
                          child: Text(
                            'Tap',
                            style: TextStyle(
                              color: AppTheme.bgScaffold,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.elementGap),
          if (delays.length >= 4)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppTheme.gridGap,
              crossAxisSpacing: AppTheme.gridGap,
              childAspectRatio: 2.75,
              children: delays.take(4).map((entry) => _DelayTile(entry: entry)).toList(),
            ),
          if (delays.length > 4) ...[
            const SizedBox(height: AppTheme.gridGap),
            for (final entry in delays.skip(4))
              _DelayTile(entry: entry, fullWidth: true),
          ],
        ],
      ),
    );
  }
}

class _DelayTile extends StatelessWidget {
  const _DelayTile({required this.entry, this.fullWidth = false});
  final DelayTimeEntry entry;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return InsetBox(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: fullWidth ? 12 : 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.division,
                style: AppTheme.monoReadout.copyWith(fontSize: 13.5),
              ),
              Text(entry.label, style: AppTheme.caption.copyWith(fontSize: 10.5)),
            ],
          ),
          Text(
            '${entry.milliseconds.toStringAsFixed(0)} ms',
            style: AppTheme.monoReadout.copyWith(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.bgCard,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.border),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
