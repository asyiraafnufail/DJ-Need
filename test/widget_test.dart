import 'dart:ui';

import 'package:djneed/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DJNeed v1.0.0 renders focused Camelot Wheel and Pitch Shift screen', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: DJNeedApp()));

    expect(find.text('DJNeed'), findsOneWidget);
    expect(find.text('Camelot Wheel'), findsOneWidget);
    expect(find.text('Pitch Shift'), findsOneWidget);
    expect(find.text('Inspect'), findsNothing);
    expect(find.text('Vault'), findsNothing);
  });
}
