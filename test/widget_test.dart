import 'package:djneed/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DJNeed renders 3-tab navigation shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DJNeedApp()));

    expect(find.text('Lab'), findsOneWidget);
    expect(find.text('Inspect'), findsOneWidget);
    expect(find.text('Vault'), findsOneWidget);
    expect(find.text('DJNeed · Lab'), findsOneWidget);
  });
}
