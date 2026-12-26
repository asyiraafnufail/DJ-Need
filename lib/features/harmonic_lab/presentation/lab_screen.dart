import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/studio_components.dart';
import '../domain/camelot_math.dart';
import 'widgets/camelot_wheel_painter.dart';

class LabScreen extends StatefulWidget {
  const LabScreen({super.key});

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  MusicalKey _selectedKey = CamelotMath.fromCamelot('9A')!;
  MusicalKey _trackAKey = CamelotMath.fromCamelot('9A')!;
  MusicalKey _trackBKey = CamelotMath.fromCamelot('10A')!;

  @override
  Widget build(BuildContext context) {
    final matches = CamelotMath.getHarmonicMatches(_selectedKey);
    final shift = CamelotMath.calculateShortestPitchShift(_trackAKey, _trackBKey);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          const MinimalHeader(title: 'DJNeed'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                4,
                AppTheme.pagePadding,
                28,
              ),
              children: [
                _buildCamelotCard(matches),
                const SizedBox(height: AppTheme.sectionGap),
                _buildPitchShiftCard(shift),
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
}
