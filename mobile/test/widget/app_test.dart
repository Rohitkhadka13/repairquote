import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/app/app.dart';
import 'package:repairquote/app/router/app_router.dart';

void main() {
  testWidgets('launch screen presents the promise and estimate disclaimer', (
    tester,
  ) async {
    await tester.pumpWidget(const RepairQuoteApp());
    await tester.pumpAndSettle();

    expect(find.text('RepairQuote'), findsOneWidget);
    expect(find.textContaining('Know the repair estimate'), findsOneWidget);
    expect(find.text('How it works'), findsOneWidget);
    expect(find.text('Estimates are not final prices'), findsOneWidget);

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('unknown routes show a localized not-found page', (tester) async {
    final router = createAppRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(RepairQuoteApp(router: router));
    router.go('/missing');
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsOneWidget);
  });
}
