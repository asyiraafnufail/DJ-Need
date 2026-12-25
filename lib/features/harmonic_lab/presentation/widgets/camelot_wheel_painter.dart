import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/camelot_math.dart';

/// Clean, flat, matte Camelot Wheel with restrained non-neon harmonic highlights.
class CamelotWheelPainter extends CustomPainter {
  CamelotWheelPainter({required this.selectedKey})
      : _matches = CamelotMath.getHarmonicMatches(selectedKey);

  final MusicalKey selectedKey;
  final List<HarmonicMatch> _matches;

  static const int _sectors = 12;
  static const double _sectorSweep = (2 * math.pi) / _sectors;
  static const double _innerHoleRatio = 0.29;
  static const double _ringSplitRatio = 0.635;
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
        return AppTheme.textPrimary;
      case HarmonicRelation.energyUp:
        return AppTheme.accentSage;
      case HarmonicRelation.energyDown:
        return AppTheme.accentSand;
      case HarmonicRelation.relative:
        return AppTheme.accentMutedViolet;
      case null:
        return key.isMinor
            ? const Color(0xFF1A1E26)
            : const Color(0xFF212630);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2;
    final rHole = maxR * _innerHoleRatio;
    final rMid = maxR * _ringSplitRatio;
    final rOuter = maxR * _outerRadiusRatio;

    final gapPaint = Paint()
      ..color = AppTheme.bgCard
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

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

        canvas.drawPath(
          path,
          Paint()
            ..color = _fillColor(key, relation)
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(path, gapPaint);

        final midAngle = startAngle + _sectorSweep / 2;
        final textR = (rIn + rOut) / 2;
        final textPos = Offset(
          center.dx + textR * math.cos(midAngle),
          center.dy + textR * math.sin(midAngle),
        );

        final isLit = relation != null;
        final titleColor = isLit ? AppTheme.bgScaffold : AppTheme.textPrimary;
        final subColor = isLit
            ? AppTheme.bgScaffold.withValues(alpha: 0.72)
            : AppTheme.textMuted;

        final painter = TextPainter(
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          text: TextSpan(
            children: [
              TextSpan(
                text: '${key.camelot}\n',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: titleColor,
                  fontSize: letter == 'A' ? 11.2 : 12.2,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              TextSpan(
                text: key.standardName,
                style: TextStyle(
                  color: subColor,
                  fontSize: letter == 'A' ? 8.8 : 9.4,
                  fontWeight: FontWeight.w500,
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

    // Minimal flat center hub
    canvas.drawCircle(
      center,
      rHole - 2,
      Paint()..color = AppTheme.bgCard,
    );
    canvas.drawCircle(
      center,
      rHole - 2,
      Paint()
        ..color = AppTheme.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final hubText = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      text: TextSpan(
        children: [
          TextSpan(
            text: '${selectedKey.camelot}\n',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w700,
              fontFamily: 'monospace',
              height: 1.1,
            ),
          ),
          TextSpan(
            text: selectedKey.standardName,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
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
