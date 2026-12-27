import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/studio_components.dart';
import '../../vault/presentation/vault_screen.dart';
import '../domain/camelot_math.dart';
import 'widgets/camelot_wheel_painter.dart';

enum _MatchMode {
  safe('Safe'),
  pro('Pro');

  const _MatchMode(this.label);
  final String label;
}

class CamelotScreen extends ConsumerStatefulWidget {
  const CamelotScreen({super.key});

  @override
  ConsumerState<CamelotScreen> createState() => _CamelotScreenState();
}

class _CamelotScreenState extends ConsumerState<CamelotScreen> {
  MusicalKey _selectedKey = CamelotMath.fromCamelot('9A')!;
  _MatchMode _mode = _MatchMode.safe;

  Future<void> _addSongWithKey() async {
    HapticFeedback.selectionClick();
    final idea = await showTrackIdeaEditor(context, initialKey: _selectedKey);
    if (idea == null) return;
    await ref.read(vaultRepositoryProvider).upsertIdea(idea);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${idea.title}" to Library.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final safeMatches = CamelotMath.getHarmonicMatches(_selectedKey);
    final proMatches = CamelotMath.getCreativeMatches(_selectedKey);
    final scaleNotes = CamelotMath.getScaleNotes(_selectedKey);

    final topPad = MinimalHeader.topClearance(context);
    final bottomPad = MinimalHeader.bottomNavClearance(context);
    final hPad = AppTheme.responsiveHorizontalPadding(context);
    final screenSize = MediaQuery.sizeOf(context);
    final isLandscape = screenSize.height < screenSize.width;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              hPad.left,
              topPad,
              hPad.right,
              bottomPad,
            ),
            children: [
                SurfaceCard(
                  padding: const EdgeInsets.all(AppTheme.cardPadding),
                  child: Column(
                    children: [
                      Center(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final wheelCap = isLandscape
                                ? math.min(constraints.maxWidth, screenSize.height * 0.42)
                                : constraints.maxWidth;
                            final wheelSize = wheelCap.clamp(200.0, 304.0);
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
                                  painter: CamelotWheelPainter(
                                    selectedKey: _selectedKey,
                                    showProMoves: _mode == _MatchMode.pro,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppTheme.elementGap),
                      InsetBox(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 2,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        '${_selectedKey.camelot} · ${_selectedKey.standardName}',
                                        style: AppTheme.monoReadout.copyWith(fontSize: 14),
                                      ),
                                      Text(
                                        'Open Key ${_selectedKey.openKey}',
                                        style: AppTheme.caption,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      scaleNotes.join('  '),
                                      maxLines: 1,
                                      style: AppTheme.monoReadout.copyWith(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppTheme.gridGap),
                            MinimalIconButton(
                              icon: Icons.bookmark_add_outlined,
                              tooltip: 'Add song to Library',
                              onTap: _addSongWithKey,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                SurfaceCard(
                  title: 'Compatible Keys',
                  child: Column(
                    children: [
                      PillSegmentedControl<_MatchMode>(
                        values: _MatchMode.values,
                        selected: _mode,
                        labelBuilder: (m) => m.label,
                        onSelected: (m) => setState(() => _mode = m),
                      ),
                      const SizedBox(height: AppTheme.elementGap),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: GridView(
                          key: ValueKey(_mode),
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: AppTheme.gridGap,
                            crossAxisSpacing: AppTheme.gridGap,
                            mainAxisExtent: AppTheme.responsiveTileHeight(
                              context,
                              base: 80.0,
                            ),
                          ),
                          children: _mode == _MatchMode.safe
                              ? safeMatches.map(_buildSafeTile).toList()
                              : proMatches.map(_buildProTile).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: MinimalHeader(title: 'Camelot'),
          ),
        ],
      ),
    );
  }

  Widget _buildSafeTile(HarmonicMatch m) {
    final accent = switch (m.relation) {
      HarmonicRelation.sameKey => AppTheme.textPrimary,
      HarmonicRelation.energyUp => AppTheme.accentSage,
      HarmonicRelation.energyDown => AppTheme.accentSand,
      HarmonicRelation.relative => AppTheme.accentMutedViolet,
    };
    final title = switch (m.relation) {
      HarmonicRelation.sameKey => 'Selected',
      HarmonicRelation.energyUp => '+1 Energy',
      HarmonicRelation.energyDown => '-1 Energy',
      HarmonicRelation.relative => m.key.isMinor ? 'Relative Minor' : 'Relative Major',
    };
    final tip = switch (m.relation) {
      HarmonicRelation.sameKey => 'Seamless lock',
      HarmonicRelation.energyUp => 'Subtle lift',
      HarmonicRelation.energyDown => 'Warm cooldown',
      HarmonicRelation.relative => 'Mood switch',
    };
    return _CompatibleKeyTile(
      title: title,
      keyLabel: '${m.key.camelot} · ${m.key.standardName}',
      tip: tip,
      accent: accent,
      highlighted: m.relation == HarmonicRelation.sameKey,
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedKey = m.key);
      },
    );
  }

  Widget _buildProTile(CreativeMatch m) {
    final accent = switch (m.relation) {
      CreativeRelation.energyBoost2 => AppTheme.accentSage,
      CreativeRelation.semitoneLift => AppTheme.accentSand,
      CreativeRelation.parallelMode => AppTheme.accentSlate,
      CreativeRelation.diagonalMood => AppTheme.accentMutedViolet,
    };
    return _CompatibleKeyTile(
      title: m.title,
      keyLabel: '${m.key.camelot} · ${m.key.standardName}',
      tip: m.tip,
      accent: accent,
      highlighted: false,
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedKey = m.key);
      },
    );
  }
}

class _CompatibleKeyTile extends StatelessWidget {
  const _CompatibleKeyTile({
    required this.title,
    required this.keyLabel,
    required this.tip,
    required this.accent,
    required this.highlighted,
    required this.onTap,
  });

  final String title;
  final String keyLabel;
  final String tip;
  final Color accent;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.bgElevated,
      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusControl),
            border: Border.all(
              color: highlighted
                  ? AppTheme.textSecondary
                  : accent.withValues(alpha: 0.3),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  keyLabel,
                  maxLines: 1,
                  style: AppTheme.monoReadout.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  tip,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.caption.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
