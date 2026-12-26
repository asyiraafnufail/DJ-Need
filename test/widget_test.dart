import 'dart:ui';

import 'package:djneed/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DJNeed v1.0.0 toggles Safe/Pro moves and switches to Pitch tab', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: DJNeedApp()));

    expect(find.text('Camelot'), findsWidgets);
    expect(find.text('Compatible Keys'), findsOneWidget);
    expect(find.text('Selected'), findsOneWidget);
    expect(find.text('Open Key 2m'), findsOneWidget);

    await tester.tap(find.text('Pro'));
    await tester.pumpAndSettle();

    expect(find.text('+2 Boost'), findsOneWidget);
    expect(find.text('+1 Semitone'), findsOneWidget);
    expect(find.text('Parallel Major'), findsOneWidget);
    expect(find.text('Mood Shift'), findsOneWidget);

    await tester.tap(find.text('Pitch'));
    await tester.pumpAndSettle();

    expect(find.text('Pitch Shift'), findsOneWidget);
    expect(find.text('Semitones'), findsOneWidget);
    expect(find.text('Cents'), findsOneWidget);
    expect(find.text('Harmonic Targets'), findsOneWidget);
  });
}
