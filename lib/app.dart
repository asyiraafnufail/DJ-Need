import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/state/app_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/harmonic_lab/presentation/lab_screen.dart';
import 'features/inspector/presentation/inspect_screen.dart';
import 'features/vault/presentation/vault_screen.dart';

class DJNeedApp extends ConsumerWidget {
  const DJNeedApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabIndex = ref.watch(activeTabIndexProvider);

    return MaterialApp(
      title: 'DJNeed',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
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
                  LabScreen(),
                  InspectScreen(),
                  VaultScreen(),
                ],
              ),
              Positioned(
                left: AppTheme.pagePadding,
                right: AppTheme.pagePadding,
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
      (icon: Icons.donut_large_rounded, label: 'Lab'),
      (icon: Icons.graphic_eq_rounded, label: 'Inspect'),
      (icon: Icons.layers_rounded, label: 'Vault'),
    ];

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
      child: Row(
        children: List.generate(items.length, (i) {
          final item = items[i];
          final active = i == selectedIndex;

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelected(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: active ? AppTheme.bgPillActive : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item.icon,
                      size: 18,
                      color: active ? AppTheme.textPrimary : AppTheme.textMuted,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active ? AppTheme.textPrimary : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
