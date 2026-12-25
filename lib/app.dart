import 'package:flutter/material.dart';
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
      home: Scaffold(
        body: IndexedStack(
          index: tabIndex,
          children: const [
            LabScreen(),
            InspectScreen(),
            VaultScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tabIndex,
          onDestinationSelected: (index) {
            ref.read(activeTabIndexProvider.notifier).state = index;
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.donut_large_outlined),
              selectedIcon: Icon(Icons.donut_large_rounded),
              label: 'Lab',
            ),
            NavigationDestination(
              icon: Icon(Icons.graphic_eq_outlined),
              selectedIcon: Icon(Icons.graphic_eq_rounded),
              label: 'Inspect',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2_rounded),
              label: 'Vault',
            ),
          ],
        ),
      ),
    );
  }
}
