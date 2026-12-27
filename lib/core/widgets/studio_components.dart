import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../features/harmonic_lab/domain/camelot_math.dart';
import '../theme/app_theme.dart';

/// Simple centered header with optional right-side action buttons.
/// Uses a [Stack] so the title stays mathematically centered on every screen.
class MinimalHeader extends StatelessWidget {
  const MinimalHeader({
    super.key,
    required this.title,
    this.actions = const [],
  });

  final String title;
  final List<Widget> actions;

  /// Total vertical footprint below the safe-area top inset (`8 + 52 + 8`).
  static const double contentHeight = 68.0;

  /// Exact top padding so the first card sits exactly [AppTheme.sectionGap] below the pill header.
  static double topClearance(BuildContext context) {
    return MediaQuery.paddingOf(context).top + 8 + 52 + AppTheme.sectionGap;
  }

  /// Exact bottom padding so the last card sits exactly [AppTheme.sectionGap] above the floating pill navbar.
  static double bottomNavClearance(BuildContext context) {
    return MediaQuery.paddingOf(context).bottom + 12 + 56 + AppTheme.sectionGap;
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.72, 1.0],
          colors: [
            AppTheme.bgScaffold,
            AppTheme.bgScaffold.withValues(alpha: 0.88),
            AppTheme.bgScaffold.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        left: false,
        right: false,
        child: Padding(
          padding: AppTheme.responsiveHorizontalPadding(context).copyWith(
            top: 8,
            bottom: 8,
          ),
          child: Container(
            width: double.infinity,
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 7),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              border: Border.all(color: AppTheme.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                    letterSpacing: 0.1,
                  ),
                ),
                if (actions.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: actions,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Clean symmetrical rounded icon button.
class MinimalIconButton extends StatelessWidget {
  const MinimalIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.isCircular = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool isCircular;

  @override
  Widget build(BuildContext context) {
    final radius = isCircular ? AppTheme.radiusPill : AppTheme.radiusControl;
    final size = isCircular ? 38.0 : 40.0;

    final btn = Material(
      color: isCircular ? AppTheme.bgElevated : AppTheme.bgCard,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: isCircular ? null : Border.all(color: AppTheme.border),
          ),
          child: Icon(icon, size: 18, color: AppTheme.textPrimary),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: btn) : btn;
  }
}

/// Flat symmetrical rounded surface container with hairline border.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(AppTheme.cardPadding),
  });

  final Widget child;
  final String? title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(child: Text(title!, style: AppTheme.sectionTitle)),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: AppTheme.elementGap),
          ],
          child,
        ],
      ),
    );
  }
}

/// Clean inner recessed box for readouts and grouped metrics.
class InsetBox extends StatelessWidget {
  const InsetBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = AppTheme.radiusControl,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppTheme.bgElevated,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: child,
    );
  }
}

/// Restrained rounded pill tag with zero dots or glow.
class MinimalTag extends StatelessWidget {
  const MinimalTag({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

/// Clean pill-highlight segmented control.
class PillSegmentedControl<T> extends StatelessWidget {
  const PillSegmentedControl({
    super.key,
    required this.values,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
    this.enabled = true,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = values.indexOf(selected).clamp(0, values.length - 1);
    final alignX = values.length <= 1
        ? 0.0
        : -1.0 + (2.0 * selectedIndex / (values.length - 1));

    return Container(
      height: 43,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.bgElevated,
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: Alignment(alignX, 0),
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1.0 / values.length,
              heightFactor: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTheme.bgPillActive,
                  borderRadius: BorderRadius.circular(AppTheme.radiusInnerPill),
                ),
              ),
            ),
          ),
          Row(
            children: values.map((item) {
              final isActive = item == selected;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: enabled
                      ? () {
                          if (!isActive) {
                            HapticFeedback.selectionClick();
                            onSelected(item);
                          }
                        }
                      : null,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                            color: isActive ? AppTheme.textPrimary : AppTheme.textMuted,
                          ),
                          child: Text(labelBuilder(item), maxLines: 1),
                        ),
                      ),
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
}

/// Clean rounded selector button opening the 24-key Camelot picker sheet.
class MinimalKeyButton extends StatelessWidget {
  const MinimalKeyButton({
    super.key,
    required this.label,
    required this.selectedKey,
    required this.onSelected,
  });

  final String label;
  final MusicalKey selectedKey;
  final ValueChanged<MusicalKey> onSelected;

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
            title: label,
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: AppTheme.caption.copyWith(fontSize: 10.5)),
                  const Icon(
                    Icons.unfold_more_rounded,
                    size: 14,
                    color: AppTheme.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    selectedKey.camelot,
                    style: AppTheme.monoReadout.copyWith(fontSize: 17),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    selectedKey.standardName,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Symmetrical 2-column 24-key Camelot Wheel picker sheet.
Future<MusicalKey?> showCamelotKeyPicker(
  BuildContext context, {
  MusicalKey? initialKey,
  String title = 'Select Key',
}) {
  return showModalBottomSheet<MusicalKey>(
    context: context,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
    backgroundColor: AppTheme.bgCard,
    isScrollControlled: true,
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
              Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppTheme.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.only(top: 4, bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Minor (A)',
                        textAlign: TextAlign.center,
                        style: AppTheme.caption,
                      ),
                    ),
                    SizedBox(width: AppTheme.gridGap),
                    Expanded(
                      child: Text(
                        'Major (B)',
                        textAlign: TextAlign.center,
                        style: AppTheme.caption,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: 12,
                  separatorBuilder: (_, __) => const SizedBox(height: AppTheme.gridGap),
                  itemBuilder: (context, idx) {
                    final num = idx + 1;
                    final minorKey = CamelotMath.byNumberAndLetter(num, 'A');
                    final majorKey = CamelotMath.byNumberAndLetter(num, 'B');
                    return Row(
                      children: [
                        Expanded(
                          child: _KeyTile(
                            musicalKey: minorKey,
                            isSelected: minorKey == initialKey,
                          ),
                        ),
                        const SizedBox(width: AppTheme.gridGap),
                        Expanded(
                          child: _KeyTile(
                            musicalKey: majorKey,
                            isSelected: majorKey == initialKey,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _KeyTile extends StatelessWidget {
  const _KeyTile({required this.musicalKey, required this.isSelected});

  final MusicalKey musicalKey;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppTheme.bgPillActive : AppTheme.bgElevated,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          HapticFeedback.selectionClick();
          Navigator.pop(context, musicalKey);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppTheme.textSecondary : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                musicalKey.camelot,
                style: AppTheme.monoReadout.copyWith(fontSize: 13.5),
              ),
              Text(
                musicalKey.standardName,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
