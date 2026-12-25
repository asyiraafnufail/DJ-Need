import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/camelot_math.dart';

/// Interactive 24-segment Camelot Wheel rendered with [CustomPainter].
///
/// Outer ring: Major (`1B`–`12B`).
/// Inner ring: Minor (`1A`–`12A`).
class CamelotWheelPainter extends CustomPainter {
  CamelotWheelPainter({required this.selectedKey})
      : _matches = CamelotMath.getHarmonicMatches(selectedKey);

  final MusicalKey selectedKey;
  final List<HarmonicMatch> _matches;

  static const int _sectors = 12;
  static const double _sectorSweep = (2 * math.pi) / _sectors;
  static const double _innerHoleRatio = 0.28;
  static const double _ringSplitRatio = 0.64;
  static const double _outerRadiusRatio = 0.96;

  static MusicalKey? keyAtPosition(Offset localPosition, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2;
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    final ratio = distance / maxR;

    if (ratio < _innerHoleRatio || ratio > _outerRadiusRatio) {
      return null;
    }

    // 12 o'clock is -pi/2; sector 1 starts centered at 12 o'clock.
    var angle = math.atan2(dy, dx) + math.pi / 2 + _sectorSweep / 2;
    if (angle < 0) angle += 2 * math.pi;
    if (angle >= 2 * math.pi) angle -= 2 * math.pi;

    final index = (angle / _sectorSweep).floor().clamp(0, _sectors - 1);
    final number = index + 1;
    final letter = ratio < _ringSplitRatio ? 'A' : 'B';
    return CamelotMath.byNumberAndLetter(number, letter);
  }

  HarmonicRelation? _relationFor(MusicalKey key) {
    for (final m in _matches) {
      if (m.key == key) return m.relation;
    }
    return null;
  }

  Color _fillColor(MusicalKey key, HarmonicRelation? relation) {
    switch (relation) {
      case HarmonicRelation.sameKey:
        return AppTheme.accentCyan;
      case HarmonicRelation.energyUp:
        return AppTheme.accentEmerald.withValues(alpha: 0.85);
      case HarmonicRelation.energyDown:
        return AppTheme.accentAmber.withValues(alpha: 0.85);
      case HarmonicRelation.relative:
        return AppTheme.accentViolet.withValues(alpha: 0.85);
      case null:
        return key.isMinor
            ? const Color(0xFF151A24)
            : const Color(0xFF1C2330);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2;
    final rHole = maxR * _innerHoleRatio;
    final rMid = maxR * _ringSplitRatio;
    final rOuter = maxR * _outerRadiusRatio;

    final borderPaint = Paint()
      ..color = AppTheme.bgScaffold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final glowPaint = Paint()
      ..color = AppTheme.accentCyan.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    // Subtle outer glow ring
    canvas.drawCircle(center, rOuter + 1, glowPaint);

    for (var i = 0; i < _sectors; i++) {
      final startAngle = -math.pi / 2 - _sectorSweep / 2 + i * _sectorSweep;
      final number = i + 1;

      for (final letter in ['B', 'A']) {
        final key = CamelotMath.byNumberAndLetter(number, letter);
        final relation = _relationFor(key);
        final rIn = letter == 'A' ? rHole : rMid;
        final rOut = letter == 'A' ? rMid : rOuter;

        final path = Path()
          ..arcTo(
            Rect.fromCircle(center: center, radius: rOut),
            startAngle,
            _sectorSweep,
            false,
          )
          ..arcTo(
            Rect.fromCircle(center: center, radius: rIn),
            startAngle + _sectorSweep,
            -_sectorSweep,
            false,
          )
          ..close();

        final fillPaint = Paint()
          ..color = _fillColor(key, relation)
          ..style = PaintingStyle.fill;

        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, borderPaint);

        // Draw Camelot code + standard notation
        final midAngle = startAngle + _sectorSweep / 2;
        final textR = (rIn + rOut) / 2;
        final textPos = Offset(
          center.dx + textR * math.cos(midAngle),
          center.dy + textR * math.sin(midAngle),
        );

        final isHighlighted = relation != null;
        final primaryTextColor = isHighlighted
            ? const Color(0xFF070A0F)
            : AppTheme.textPrimary;
        final subTextColor = isHighlighted
            ? const Color(0xFF070A0F).withValues(alpha: 0.78)
            : AppTheme.textMuted;

        final painter = TextPainter(
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          text: TextSpan(
            children: [
              TextSpan(
                text: '${key.camelot}\n',
                style: TextStyle(
                  color: primaryTextColor,
                  fontSize: letter == 'A' ? 11.5 : 12.5,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              TextSpan(
                text: key.standardName,
                style: TextStyle(
                  color: subTextColor,
                  fontSize: letter == 'A' ? 9.0 : 9.5,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ],
          ),
        )..layout();

        painter.paint(
          canvas,
          textPos - Offset(painter.width / 2, painter.height / 2),
        );
      }
    }

    // Center hub displaying selected key
    final hubPaint = Paint()..color = AppTheme.bgCard;
    final hubBorder = Paint()
      ..color = AppTheme.accentCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, rHole - 3, hubPaint);
    canvas.drawCircle(center, rHole - 3, hubBorder);

    final hubText = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      text: TextSpan(
        children: [
          TextSpan(
            text: '${selectedKey.camelot}\n',
            style: const TextStyle(
              color: AppTheme.accentCyan,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              fontFamily: 'monospace',
              height: 1.1,
            ),
          ),
          TextSpan(
            text: selectedKey.standardName,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ],
      ),
    )..layout();

    hubText.paint(
      canvas,
      center - Offset(hubText.width / 2, hubText.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CamelotWheelPainter oldDelegate) {
    return oldDelegate.selectedKey != selectedKey;
  }
}
