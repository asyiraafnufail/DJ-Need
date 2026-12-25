import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_theme.dart';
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
  late final TextEditingController _bpmController;

  @override
  void initState() {
    super.initState();
    final initialBpm = ref.read(labBpmProvider);
    _bpmController = TextEditingController(text: initialBpm.toStringAsFixed(1));
  }

  @override
  void dispose() {
    _bpmController.dispose();
    super.dispose();
  }

  void _handleTapTempo() {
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
        _bpmController.text = bpm.toStringAsFixed(1);
      }
    }
    setState(() {});
  }

  void _resetTap() {
    setState(() => _tapTimestamps.clear());
  }

  @override
  Widget build(BuildContext context) {
    // Sync BPM controller when Inspect triggers "Send to Lab".
    ref.listen<double>(labBpmProvider, (prev, next) {
      final parsed = double.tryParse(_bpmController.text);
      if (parsed == null || (parsed - next).abs() > 0.05) {
        _bpmController.text = next.toStringAsFixed(1);
      }
    });

    final bpm = ref.watch(labBpmProvider);
    final matches = CamelotMath.getHarmonicMatches(_selectedKey);
    final shift = CamelotMath.calculateShortestPitchShift(_trackAKey, _trackBKey);
    final delays = CamelotMath.calculateDelayTimes(bpm);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DJNeed · Lab'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _buildCamelotCard(matches),
          const SizedBox(height: 16),
          _buildPitchShiftCard(shift),
          const SizedBox(height: 16),
          _buildTempoDelayCard(bpm, delays),
        ],
      ),
    );
  }

  Widget _buildCamelotCard(List<HarmonicMatch> matches) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.donut_large_rounded, color: AppTheme.accentCyan, size: 18),
                SizedBox(width: 8),
                Text(
                  'Camelot Harmonic Wheel',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap any key segment to highlight harmonic transitions.',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 14),
            Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wheelSize = constraints.maxWidth.clamp(240.0, 320.0);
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
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: matches.map((m) {
                final color = switch (m.relation) {
                  HarmonicRelation.sameKey => AppTheme.accentCyan,
                  HarmonicRelation.energyUp => AppTheme.accentEmerald,
                  HarmonicRelation.energyDown => AppTheme.accentAmber,
                  HarmonicRelation.relative => AppTheme.accentViolet,
                };
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    '${m.label}: ${m.key.displayLabel}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPitchShiftCard(PitchShiftResult shift) {
    final badgeColor =
        shift.isHarmonicMatch ? AppTheme.accentEmerald : AppTheme.accentAmber;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tune_rounded, color: AppTheme.accentAmber, size: 18),
                SizedBox(width: 8),
                Text(
                  'Pitch-Shift Calculator',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<MusicalKey>(
                    initialValue: _trackAKey,
                    decoration: const InputDecoration(labelText: 'Track A Key'),
                    dropdownColor: AppTheme.bgElevated,
                    items: CamelotMath.allKeys
                        .map(
                          (k) => DropdownMenuItem(
                            value: k,
                            child: Text(k.displayLabel, style: const TextStyle(fontSize: 13)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _trackAKey = value);
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(Icons.arrow_forward_rounded, color: AppTheme.textMuted, size: 18),
                ),
                Expanded(
                  child: DropdownButtonFormField<MusicalKey>(
                    initialValue: _trackBKey,
                    decoration: const InputDecoration(labelText: 'Track B Key'),
                    dropdownColor: AppTheme.bgElevated,
                    items: CamelotMath.allKeys
                        .map(
                          (k) => DropdownMenuItem(
                            value: k,
                            child: Text(k.displayLabel, style: const TextStyle(fontSize: 13)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _trackBKey = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.bgElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SHORTEST SHIFT',
                        style: TextStyle(
                          fontSize: 10.5,
                          letterSpacing: 1.0,
                          color: AppTheme.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${shift.formattedSemitones}  (${shift.formattedCents})',
                        style: AppTheme.monoReadout.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: badgeColor.withValues(alpha: 0.6)),
                    ),
                    child: Text(
                      shift.isHarmonicMatch ? 'Harmonic Safe' : 'Shift Needed',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTempoDelayCard(double bpm, List<DelayTimeEntry> delays) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.touch_app_rounded, color: AppTheme.accentCyan, size: 18),
                SizedBox(width: 8),
                Text(
                  'Tap Tempo & Delay / Reverb Calc',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _bpmController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: AppTheme.monoReadout.copyWith(fontSize: 22),
                    decoration: const InputDecoration(
                      labelText: 'BPM',
                      suffixText: 'BPM',
                    ),
                    onChanged: (value) {
                      final parsed = double.tryParse(value);
                      if (parsed != null && parsed >= 30 && parsed <= 300) {
                        ref.read(labBpmProvider.notifier).state = parsed;
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: AppTheme.accentCyan,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _handleTapTempo,
                    child: const SizedBox(
                      width: 112,
                      height: 54,
                      child: Center(
                        child: Text(
                          'TAP',
                          style: TextStyle(
                            color: Color(0xFF001A1F),
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Reset tap history',
                  onPressed: _resetTap,
                  icon: const Icon(Icons.refresh_rounded, color: AppTheme.textSecondary),
                ),
              ],
            ),
            if (_tapTimestamps.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '${_tapTimestamps.length} taps recorded (auto-resets after 2.5s idle)',
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
            ],
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 10),
            for (final entry in delays)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text(
                        entry.division,
                        style: AppTheme.monoReadout.copyWith(
                          fontSize: 13.5,
                          color: AppTheme.accentCyan,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.label,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ),
                    Text(
                      '${entry.milliseconds.toStringAsFixed(1)} ms',
                      style: AppTheme.monoReadout.copyWith(fontSize: 13.5),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
