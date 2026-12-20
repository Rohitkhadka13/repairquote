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
import '../support/notification_test_data.dart';
import '../support/quote_test_data.dart';
import '../support/request_test_data.dart';
import '../support/shop_test_data.dart';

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
    final catalog = FakeCatalogRepository();
    final requests = FakeRequestRepository();
    final shop = FakeShopRepository();
    final quotes = FakeQuoteRepository();
    final notifications = FakeNotificationRepository();
    final picker = FakePhotoPicker();
    final router = createAppRouter(
      authBloc: bloc,
      catalogRepository: catalog,
      requestRepository: requests,
      shopRepository: shop,
      quoteRepository: quotes,
      photoPicker: picker,
    );

    addTearDown(events.dispose);
    addTearDown(bloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepairQuoteApp(
        authBloc: bloc,
        catalogRepository: catalog,
        requestRepository: requests,
        shopRepository: shop,
        quoteRepository: quotes,
        notificationRepository: notifications,
        photoPicker: picker,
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
    final requests = FakeRequestRepository();
    final shop = FakeShopRepository();
    final quotes = FakeQuoteRepository();
    final notifications = FakeNotificationRepository();
    final picker = FakePhotoPicker();
    final router = createAppRouter(
      authBloc: bloc,
      catalogRepository: catalog,
      requestRepository: requests,
      shopRepository: shop,
      quoteRepository: quotes,
      photoPicker: picker,
    );

    addTearDown(events.dispose);
    addTearDown(bloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepairQuoteApp(
        authBloc: bloc,
        catalogRepository: catalog,
        requestRepository: requests,
        shopRepository: shop,
        quoteRepository: quotes,
        notificationRepository: notifications,
        photoPicker: picker,
        router: router,
      ),
    );
    bloc.add(const AuthRestoreRequested());
    await tester.pumpAndSettle();

    router.go(RoutePaths.home);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('an unauthenticated user cannot open request routes', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    final events = AuthSessionEvents();
    final bloc = AuthBloc(repository: repository, sessionEvents: events);
    final catalog = FakeCatalogRepository();
    final requests = FakeRequestRepository();
    final shop = FakeShopRepository();
    final quotes = FakeQuoteRepository();
    final notifications = FakeNotificationRepository();
    final picker = FakePhotoPicker();
    final router = createAppRouter(
      authBloc: bloc,
      catalogRepository: catalog,
      requestRepository: requests,
      shopRepository: shop,
      quoteRepository: quotes,
      photoPicker: picker,
    );

    addTearDown(events.dispose);
    addTearDown(bloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepairQuoteApp(
        authBloc: bloc,
        catalogRepository: catalog,
        requestRepository: requests,
        shopRepository: shop,
        quoteRepository: quotes,
        notificationRepository: notifications,
        photoPicker: picker,
        router: router,
      ),
    );
    bloc.add(const AuthRestoreRequested());
    await tester.pumpAndSettle();

    router.go(RoutePaths.requestNew);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Which phone needs repair?'), findsNothing);
  });
}
