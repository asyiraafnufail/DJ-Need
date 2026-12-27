import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/studio_components.dart';
import '../../vault/presentation/vault_screen.dart';
import '../domain/bpm_math.dart';

class BpmScreen extends ConsumerStatefulWidget {
  const BpmScreen({super.key});

  @override
  ConsumerState<BpmScreen> createState() => _BpmScreenState();
}

class _BpmScreenState extends ConsumerState<BpmScreen> {
  double _bpm = 128.0;
  double _trackABpm = 124.0;
  double _trackBBpm = 128.0;

  final List<int> _tapTimestamps = [];
  bool _tapPressed = false;

  void _setBpm(double value) {
    setState(() {
      _bpm = BpmMath.clampBpm(value);
    });
  }

  void _handleTapTempo() {
    HapticFeedback.lightImpact();
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_tapTimestamps.isNotEmpty && now - _tapTimestamps.last > 2500) {
      _tapTimestamps.clear();
    }
    _tapTimestamps.add(now);
    if (_tapTimestamps.length > 8) {
      _tapTimestamps.removeAt(0);
    }

    final computed = BpmMath.bpmFromTapTimestamps(_tapTimestamps);
    setState(() {
      if (computed != null) {
        _bpm = computed;
      }
    });
  }

  void _resetTapTempo() {
    HapticFeedback.selectionClick();
    setState(() {
      _tapTimestamps.clear();
    });
  }

  Future<void> _editBpmValue({
    required String title,
    required double current,
    required ValueChanged<double> onSaved,
  }) async {
    final controller = TextEditingController(text: current.toStringAsFixed(1));
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: AppTheme.monoReadout.copyWith(fontSize: 18),
          decoration: const InputDecoration(
            labelText: 'BPM (30 – 300)',
          ),
          onSubmitted: (_) {
            final parsed = double.tryParse(controller.text.trim());
            if (parsed != null && parsed > 0) {
              Navigator.pop(ctx, BpmMath.clampBpm(parsed));
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.textPrimary,
              foregroundColor: AppTheme.bgScaffold,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusControl),
              ),
            ),
            onPressed: () {
              final parsed = double.tryParse(controller.text.trim());
              if (parsed != null && parsed > 0) {
                Navigator.pop(ctx, BpmMath.clampBpm(parsed));
              }
            },
            child: const Text(
              'Apply',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      onSaved(result);
    }
  }

  Future<void> _saveTempoToLibrary() async {
    HapticFeedback.selectionClick();
    final idea = await showTrackIdeaEditor(context, initialBpm: _bpm);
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
    final bridges = BpmMath.calculateBridges(_bpm);
    final pitchResult = BpmMath.calculatePitchFader(_trackABpm, _trackBBpm);

    final topPad = MinimalHeader.topClearance(context);
    final bottomPad = MinimalHeader.bottomNavClearance(context);
    final hPad = AppTheme.responsiveHorizontalPadding(context);

    final bridgeAccents = [
      AppTheme.accentSage,
      AppTheme.accentSand,
      AppTheme.accentSlate,
      AppTheme.accentMutedViolet,
    ];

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
              // Card 1: Tempo + Tap Pad + Quick Save
              SurfaceCard(
                title: 'Tempo',
                trailing: _tapTimestamps.length >= 2
                    ? Text(
                        '${_tapTimestamps.length} taps',
                        style: AppTheme.caption,
                      )
                    : null,
                child: Column(
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 6,
                            child: InsetBox(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => _editBpmValue(
                                      title: 'Set Tempo',
                                      current: _bpm,
                                      onSaved: _setBpm,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.baseline,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Text(
                                              _bpm.toStringAsFixed(1),
                                              style: AppTheme.monoReadout.copyWith(fontSize: 32),
                                            ),
                                            const SizedBox(width: 6),
                                            const Text('BPM', style: AppTheme.caption),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: _NudgeButton(
                                          label: '-1',
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            _setBpm(_bpm - 1);
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        flex: 3,
                                        child: _NudgeButton(
                                          label: 'Reset',
                                          onTap: _resetTapTempo,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        flex: 2,
                                        child: _NudgeButton(
                                          label: '+1',
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            _setBpm(_bpm + 1);
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTheme.gridGap),
                          Expanded(
                            flex: 4,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (_) => setState(() => _tapPressed = true),
                              onTapUp: (_) => setState(() => _tapPressed = false),
                              onTapCancel: () => setState(() => _tapPressed = false),
                              onTap: _handleTapTempo,
                              child: AnimatedScale(
                                scale: _tapPressed ? 0.95 : 1.0,
                                duration: const Duration(milliseconds: 90),
                                curve: Curves.easeOutCubic,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.textPrimary,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.touch_app_rounded,
                                        color: AppTheme.bgScaffold,
                                        size: 24,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Tap',
                                        style: TextStyle(
                                          color: AppTheme.bgScaffold,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.elementGap),
                    InsetBox(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Save tempo to Library',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTheme.gridGap),
                          MinimalIconButton(
                            icon: Icons.bookmark_add_outlined,
                            tooltip: 'Save tempo to Library',
                            onTap: _saveTempoToLibrary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.sectionGap),

              // Card 2: Tempo Bridges (2x2 Grid)
              SurfaceCard(
                title: 'Tempo Bridges',
                child: GridView(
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
                  children: List.generate(bridges.length, (i) {
                    final bridge = bridges[i];
                    final accent = bridgeAccents[i % bridgeAccents.length];
                    return _BridgeTile(
                      bridge: bridge,
                      accent: accent,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _setBpm(bridge.bpm);
                      },
                    );
                  }),
                ),
              ),
              const SizedBox(height: AppTheme.sectionGap),

              // Card 3: Pitch Fader %
              SurfaceCard(
                title: 'Pitch Fader',
                trailing: MinimalTag(
                  label: pitchResult.rangeLabel,
                  color: pitchResult.isSafeRange
                      ? AppTheme.accentSage
                      : AppTheme.accentSand,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _TrackBpmButton(
                            label: 'Track A',
                            bpm: _trackABpm,
                            onTap: () => _editBpmValue(
                              title: 'Track A BPM',
                              current: _trackABpm,
                              onSaved: (v) => setState(() => _trackABpm = v),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTheme.gridGap),
                        MinimalIconButton(
                          icon: Icons.swap_horiz_rounded,
                          tooltip: 'Swap tracks',
                          onTap: () {
                            setState(() {
                              final tmp = _trackABpm;
                              _trackABpm = _trackBBpm;
                              _trackBBpm = tmp;
                            });
                          },
                        ),
                        const SizedBox(width: AppTheme.gridGap),
                        Expanded(
                          child: _TrackBpmButton(
                            label: 'Track B',
                            bpm: _trackBBpm,
                            onTap: () => _editBpmValue(
                              title: 'Track B BPM',
                              current: _trackBBpm,
                              onSaved: (v) => setState(() => _trackBBpm = v),
                            ),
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
                                const Text('Pitch %', style: AppTheme.caption),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    pitchResult.formattedPercent,
                                    maxLines: 1,
                                    style: AppTheme.monoReadout.copyWith(fontSize: 24),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Delta', style: AppTheme.caption),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    pitchResult.formattedDelta,
                                    maxLines: 1,
                                    style: AppTheme.monoReadout.copyWith(
                                      fontSize: 20,
                                      color: AppTheme.textSecondary,
                                    ),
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
            ],
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: MinimalHeader(title: 'BPM'),
          ),
        ],
      ),
    );
  }
}

class _NudgeButton extends StatelessWidget {
  const _NudgeButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.bgCard,
      borderRadius: BorderRadius.circular(AppTheme.radiusInnerPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusInnerPill),
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusInnerPill),
            border: Border.all(color: AppTheme.border),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BridgeTile extends StatelessWidget {
  const _BridgeTile({
    required this.bridge,
    required this.accent,
    required this.onTap,
  });

  final BpmBridge bridge;
  final Color accent;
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
            border: Border.all(color: accent.withValues(alpha: 0.3)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      bridge.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    bridge.ratioLabel,
                    style: AppTheme.monoReadout.copyWith(
                      fontSize: 10.5,
                      color: accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${bridge.bpm.toStringAsFixed(1)} BPM',
                  maxLines: 1,
                  style: AppTheme.monoReadout.copyWith(fontSize: 13.5),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                bridge.tip,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.caption.copyWith(fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackBpmButton extends StatelessWidget {
  const _TrackBpmButton({
    required this.label,
    required this.bpm,
    required this.onTap,
  });

  final String label;
  final double bpm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.bgElevated,
      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          height: AppTheme.keyButtonHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusControl),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: AppTheme.caption.copyWith(fontSize: 10.5)),
                  const Icon(
                    Icons.edit_rounded,
                    size: 13,
                    color: AppTheme.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${bpm.toStringAsFixed(1)} BPM',
                  maxLines: 1,
                  style: AppTheme.monoReadout.copyWith(fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
