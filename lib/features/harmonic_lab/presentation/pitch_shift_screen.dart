import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/studio_components.dart';
import '../domain/camelot_math.dart';

class PitchShiftScreen extends ConsumerWidget {
  const PitchShiftScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackAKey = ref.watch(pitchTrackAProvider);
    final trackBKey = ref.watch(pitchTrackBProvider);
    final shift = CamelotMath.calculateShortestPitchShift(trackAKey, trackBKey);
    final targets = CamelotMath.getHarmonicMatches(trackAKey);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          const MinimalHeader(title: 'Pitch Shift'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                4,
                AppTheme.pagePadding,
                96,
              ),
              children: [
                SurfaceCard(
                  title: 'Calculator',
                  trailing: MinimalTag(
                    label: shift.isHarmonicMatch ? 'Harmonic' : 'Shift',
                    color: shift.isHarmonicMatch ? AppTheme.accentSage : AppTheme.accentSand,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: MinimalKeyButton(
                              label: 'Track A',
                              selectedKey: trackAKey,
                              onSelected: (k) =>
                                  ref.read(pitchTrackAProvider.notifier).state = k,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppTheme.gridGap),
                            child: MinimalIconButton(
                              icon: Icons.swap_horiz_rounded,
                              tooltip: 'Swap keys',
                              onTap: () {
                                ref.read(pitchTrackAProvider.notifier).state = trackBKey;
                                ref.read(pitchTrackBProvider.notifier).state = trackAKey;
                              },
                            ),
                          ),
                          Expanded(
                            child: MinimalKeyButton(
                              label: 'Track B',
                              selectedKey: trackBKey,
                              onSelected: (k) =>
                                  ref.read(pitchTrackBProvider.notifier).state = k,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.elementGap),
                      InsetBox(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Semitones', style: AppTheme.caption),
                                  const SizedBox(height: 4),
                                  Text(
                                    shift.formattedSemitones,
                                    style: AppTheme.monoReadout.copyWith(fontSize: 26),
                                  ),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 40, color: AppTheme.border),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text('Cents', style: AppTheme.caption),
                                  const SizedBox(height: 4),
                                  Text(
                                    shift.formattedCents,
                                    style: AppTheme.monoReadout.copyWith(
                                      fontSize: 26,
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
                ),
                const SizedBox(height: AppTheme.sectionGap),
                SurfaceCard(
                  title: 'Harmonic Targets',
                  child: Column(
                    children: [
                      for (var i = 0; i < targets.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppTheme.gridGap),
                        _TargetRow(
                          match: targets[i],
                          shiftFromB: CamelotMath.calculateShortestPitchShift(
                            trackBKey,
                            targets[i].key,
                          ),
                          isCurrent: targets[i].key == trackBKey,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref.read(pitchTrackBProvider.notifier).state = targets[i].key;
                          },
                        ),
                      ],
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
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.match,
    required this.shiftFromB,
    required this.isCurrent,
    required this.onTap,
  });

  final HarmonicMatch match;
  final PitchShiftResult shiftFromB;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = switch (match.relation) {
      HarmonicRelation.sameKey => AppTheme.textPrimary,
      HarmonicRelation.energyUp => AppTheme.accentSage,
      HarmonicRelation.energyDown => AppTheme.accentSand,
      HarmonicRelation.relative => AppTheme.accentMutedViolet,
    };

    return Material(
      color: AppTheme.bgElevated,
      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusControl),
            border: Border.all(
              color: isCurrent ? AppTheme.textSecondary : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      match.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${match.key.camelot} · ${match.key.standardName}',
                      style: AppTheme.monoReadout.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
              Text(
                shiftFromB.formattedSemitones,
                style: AppTheme.monoReadout.copyWith(
                  fontSize: 14,
                  color: shiftFromB.semitones == 0
                      ? AppTheme.accentSage
                      : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
