import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/app/app.dart';
import 'package:repairquote/features/auth/domain/auth_session.dart';
import 'package:repairquote/features/auth/domain/auth_session_events.dart';
import 'package:repairquote/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:repairquote/features/auth/presentation/bloc/auth_event.dart';

import 'auth_test_data.dart';
import 'catalog_test_data.dart';

typedef AuthAppHarness = ({
  AuthBloc bloc,
  FakeAuthRepository repository,
  AuthSessionEvents events,
  FakeCatalogRepository catalog,
});

Future<AuthAppHarness> pumpAuthApp(
  WidgetTester tester, {
  AuthSession? session,
  FakeCatalogRepository? catalog,
}) async {
  final repository = FakeAuthRepository()..session = session;
  final events = AuthSessionEvents();
  final bloc = AuthBloc(repository: repository, sessionEvents: events);
  final catalogRepository = catalog ?? FakeCatalogRepository();

  addTearDown(events.dispose);
  addTearDown(bloc.close);

  await tester.pumpWidget(
    RepairQuoteApp(authBloc: bloc, catalogRepository: catalogRepository),
  );
  bloc.add(const AuthRestoreRequested());
  await tester.pumpAndSettle();

  return (
    bloc: bloc,
    repository: repository,
    events: events,
    catalog: catalogRepository,
  );
}
