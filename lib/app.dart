import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/state/app_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/bpm_calculator/presentation/bpm_screen.dart';
import 'features/harmonic_lab/presentation/camelot_screen.dart';
import 'features/vault/presentation/vault_screen.dart';

class DJNeedApp extends ConsumerWidget {
  const DJNeedApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabIndex = ref.watch(activeTabIndexProvider).clamp(0, 2);

    return MaterialApp(
      title: 'DJNeed',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.3,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppTheme.bgScaffold,
        ),
        child: Scaffold(
          backgroundColor: AppTheme.bgScaffold,
          body: Stack(
            children: [
              IndexedStack(
                index: tabIndex,
                children: const [
                  CamelotScreen(),
                  BpmScreen(),
                  VaultScreen(),
                ],
              ),
              Builder(
                builder: (context) {
                  final hPad = AppTheme.responsiveHorizontalPadding(context);
                  return Positioned(
                    left: hPad.left,
                    right: hPad.right,
                    bottom: 0,
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PillNavbar(
                          selectedIndex: tabIndex,
                          onSelected: (index) {
                            if (index != tabIndex) {
                              HapticFeedback.selectionClick();
                              ref.read(activeTabIndexProvider.notifier).state = index;
                            }
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillNavbar extends StatelessWidget {
  const _PillNavbar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.donut_large_rounded, label: 'Camelot'),
      (icon: Icons.speed_rounded, label: 'BPM'),
      (icon: Icons.library_music_rounded, label: 'Library'),
    ];

    final alignX = items.length <= 1
        ? 0.0
        : -1.0 + (2.0 * selectedIndex / (items.length - 1));

    return Container(
      height: 56,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: Alignment(alignX, 0),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1.0 / items.length,
              heightFactor: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTheme.bgPillActive,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
              ),
            ),
          ),
          Row(
            children: List.generate(items.length, (i) {
              final item = items[i];
              final active = i == selectedIndex;
              final targetColor = active ? AppTheme.textPrimary : AppTheme.textMuted;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(i),
                  child: Center(
                    child: TweenAnimationBuilder<Color?>(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      tween: ColorTween(end: targetColor),
                      builder: (context, color, _) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(item.icon, size: 18, color: color),
                                const SizedBox(width: 6),
                                Text(
                                  item.label,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight:
                                        active ? FontWeight.w600 : FontWeight.w500,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
