import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/app/app.dart';
import 'package:repairquote/features/auth/domain/auth_session.dart';
import 'package:repairquote/features/auth/domain/auth_session_events.dart';
import 'package:repairquote/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:repairquote/features/auth/presentation/bloc/auth_event.dart';

import 'auth_test_data.dart';
import 'catalog_test_data.dart';
import 'notification_test_data.dart';
import 'quote_test_data.dart';
import 'request_test_data.dart';
import 'shop_test_data.dart';

typedef AuthAppHarness = ({
  AuthBloc bloc,
  FakeAuthRepository repository,
  AuthSessionEvents events,
  FakeCatalogRepository catalog,
  FakeRequestRepository requests,
  FakeShopRepository shop,
  FakeQuoteRepository quotes,
  FakeNotificationRepository notifications,
  FakePhotoPicker photoPicker,
});

Future<AuthAppHarness> pumpAuthApp(
  WidgetTester tester, {
  AuthSession? session,
  FakeCatalogRepository? catalog,
  FakeRequestRepository? requests,
  FakeShopRepository? shop,
  FakeQuoteRepository? quotes,
  FakeNotificationRepository? notifications,
  FakePhotoPicker? photoPicker,
}) async {
  final repository = FakeAuthRepository()..session = session;
  final events = AuthSessionEvents();
  final bloc = AuthBloc(repository: repository, sessionEvents: events);
  final catalogRepository = catalog ?? FakeCatalogRepository();
  final requestRepository = requests ?? FakeRequestRepository();
  final shopRepository = shop ?? FakeShopRepository();
  final quoteRepository = quotes ?? FakeQuoteRepository();
  final notificationRepository = notifications ?? FakeNotificationRepository();
  final picker = photoPicker ?? FakePhotoPicker();

  addTearDown(events.dispose);
  addTearDown(bloc.close);

  await tester.pumpWidget(
    RepairQuoteApp(
      authBloc: bloc,
      catalogRepository: catalogRepository,
      requestRepository: requestRepository,
      shopRepository: shopRepository,
      quoteRepository: quoteRepository,
      notificationRepository: notificationRepository,
      photoPicker: picker,
    ),
  );
  bloc.add(const AuthRestoreRequested());
  await tester.pumpAndSettle();

  return (
    bloc: bloc,
    repository: repository,
    events: events,
    catalog: catalogRepository,
    requests: requestRepository,
    shop: shopRepository,
    quotes: quoteRepository,
    notifications: notificationRepository,
    photoPicker: picker,
  );
}
