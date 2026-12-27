import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/features/auth/domain/auth_failure.dart';

import '../support/auth_app_harness.dart';
import '../support/auth_test_data.dart';

void main() {
  testWidgets('registration signs the user in and logout returns to welcome', (
    tester,
  ) async {
    final harness = await pumpAuthApp(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(0), 'Sita Sharma');
    await tester.enterText(fields.at(1), 'sita@example.com');
    await tester.enterText(fields.at(2), '9812345678');
    await tester.enterText(fields.at(3), 'correct horse battery staple');

    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Sita Sharma'), findsOneWidget);
    expect(find.text('Your account'), findsOneWidget);
    expect(find.text('sita@example.com'), findsOneWidget);
    expect(harness.repository.lastRegisteredName, 'Sita Sharma');
    expect(harness.repository.lastRegisteredPhone, '9812345678');

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Hello, Sita Sharma'), findsNothing);
    expect(harness.repository.logoutCalls, 1);
  });

  testWidgets('login signs an existing user in', (tester) async {
    final harness = await pumpAuthApp(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'sita@example.com');
    await tester.enterText(fields.at(1), 'correct horse battery staple');

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Sita Sharma'), findsOneWidget);
    expect(harness.repository.lastLoginEmail, 'sita@example.com');
  });

  testWidgets('invalid credentials show a generic message', (tester) async {
    final harness = await pumpAuthApp(tester);
    harness.repository.loginFailure = const AuthFailure.invalidCredentials();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sita@example.com');
    await tester.enterText(fields.at(1), 'wrong password');

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Email or password is incorrect.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('empty forms show field-level validation messages', (
    tester,
  ) async {
    await pumpAuthApp(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('This field is required.'), findsNWidgets(2));
  });

  testWidgets('an expired session returns to login with a notice', (
    tester,
  ) async {
    final harness = await pumpAuthApp(tester, session: buildSession());
    expect(find.text('Hello, Sita Sharma'), findsOneWidget);

    harness.events.notifyExpired();
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.text('Your session has expired. Sign in again.'),
      findsOneWidget,
    );
    expect(harness.repository.clearLocalCalls, 1);
  });
}
