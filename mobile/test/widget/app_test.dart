import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/app/app.dart';
import 'package:repairquote/app/router/app_router.dart';
import 'package:repairquote/features/auth/domain/auth_session_events.dart';
import 'package:repairquote/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:repairquote/features/auth/presentation/bloc/auth_event.dart';

import '../support/auth_app_harness.dart';
import '../support/auth_test_data.dart';
import '../support/catalog_test_data.dart';

void main() {
  testWidgets('unauthenticated launch lands on the welcome screen', (
    tester,
  ) async {
    await pumpAuthApp(tester);

    expect(find.text('RepairQuote'), findsOneWidget);
    expect(find.textContaining('Know the repair estimate'), findsOneWidget);
    expect(find.text('How it works'), findsOneWidget);
    expect(find.text('Estimates are not final prices'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Create account'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('unknown routes show a localized not-found page', (tester) async {
    final repository = FakeAuthRepository();
    final events = AuthSessionEvents();
    final bloc = AuthBloc(repository: repository, sessionEvents: events);
    final router = createAppRouter(
      authBloc: bloc,
      catalogRepository: FakeCatalogRepository(),
    );

    addTearDown(events.dispose);
    addTearDown(bloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepairQuoteApp(
        authBloc: bloc,
        catalogRepository: FakeCatalogRepository(),
        router: router,
      ),
    );
    bloc.add(const AuthRestoreRequested());
    await tester.pumpAndSettle();

    router.go('/missing');
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsOneWidget);
  });

  testWidgets('an unauthenticated user cannot open the home route', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    final events = AuthSessionEvents();
    final bloc = AuthBloc(repository: repository, sessionEvents: events);
    final catalog = FakeCatalogRepository();
    final router = createAppRouter(authBloc: bloc, catalogRepository: catalog);

    addTearDown(events.dispose);
    addTearDown(bloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepairQuoteApp(
        authBloc: bloc,
        catalogRepository: catalog,
        router: router,
      ),
    );
    bloc.add(const AuthRestoreRequested());
    await tester.pumpAndSettle();

    router.go(RoutePaths.home);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('an unauthenticated user cannot open the catalogue route', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    final events = AuthSessionEvents();
    final bloc = AuthBloc(repository: repository, sessionEvents: events);
    final catalog = FakeCatalogRepository();
    final router = createAppRouter(authBloc: bloc, catalogRepository: catalog);

    addTearDown(events.dispose);
    addTearDown(bloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepairQuoteApp(
        authBloc: bloc,
        catalogRepository: catalog,
        router: router,
      ),
    );
    bloc.add(const AuthRestoreRequested());
    await tester.pumpAndSettle();

    router.go(RoutePaths.catalog);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const ValueKey('catalog-page')), findsNothing);
  });
}
