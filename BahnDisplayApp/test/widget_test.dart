import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bahn_display/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    // Allow async operations to complete
    await tester.pumpAndSettle();

    // Verify the app builds without errors
    expect(find.text('Setup Device'), findsOneWidget);
  });
}
