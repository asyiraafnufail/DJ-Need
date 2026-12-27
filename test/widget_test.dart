import 'dart:ui';

import 'package:djneed/app.dart';
import 'package:djneed/core/state/app_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DJNeed v1.1.0 switches cleanly between Camelot, BPM, and Library tabs', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          trackIdeasStreamProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: const DJNeedApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Camelot'), findsWidgets);
    expect(find.text('Compatible Keys'), findsOneWidget);
    expect(find.text('Open Key 2m'), findsOneWidget);
    expect(find.text('Pitch Shift'), findsNothing);

    await tester.tap(find.text('Pro'));
    await tester.pumpAndSettle();

    expect(find.text('+2 Boost'), findsOneWidget);
    expect(find.text('+1 Semitone'), findsOneWidget);
    expect(find.text('Parallel Major'), findsOneWidget);
    expect(find.text('Mood Shift'), findsOneWidget);

    await tester.tap(find.text('BPM'));
    await tester.pumpAndSettle();

    expect(find.text('Tempo Bridges'), findsOneWidget);
    expect(find.text('Pitch Fader'), findsOneWidget);
    expect(find.text('Half-Time'), findsOneWidget);
    expect(find.text('Double-Time'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text('To Add'), findsOneWidget);
    expect(find.text('Added'), findsOneWidget);
  });

  testWidgets('DJNeed has zero overflow on compact phone (320x568) with 1.2x text scale', (tester) async {
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          trackIdeasStreamProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: const DJNeedApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Pro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pro'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('BPM'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add Song'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Song'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Save'), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);
  });

  testWidgets('DJNeed has zero overflow on tablet landscape (1024x768)', (tester) async {
    tester.view.physicalSize = const Size(2048, 1536);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          trackIdeasStreamProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: const DJNeedApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('BPM'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Song'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Save'), findsOneWidget);
  });
}
