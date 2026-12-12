import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repairquote/features/auth/domain/auth_failure.dart';
import 'package:repairquote/features/auth/domain/auth_session_events.dart';
import 'package:repairquote/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:repairquote/features/auth/presentation/bloc/auth_event.dart';
import 'package:repairquote/features/auth/presentation/bloc/auth_state.dart';

import '../support/auth_test_data.dart';

void main() {
  late FakeAuthRepository repository;
  late AuthSessionEvents events;

  setUp(() {
    repository = FakeAuthRepository();
    events = AuthSessionEvents();
  });

  tearDown(() => events.dispose());

  AuthBloc buildBloc() {
    return AuthBloc(repository: repository, sessionEvents: events);
  }

  blocTest<AuthBloc, AuthState>(
    'restore without a stored session is unauthenticated',
    build: buildBloc,
    act: (bloc) => bloc.add(const AuthRestoreRequested()),
    expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
  );

  blocTest<AuthBloc, AuthState>(
    'restore with a stored session is authenticated',
    setUp: () => repository.session = buildSession(),
    build: buildBloc,
    act: (bloc) => bloc.add(const AuthRestoreRequested()),
    expect: () => [
      AuthState(
        status: AuthStatus.authenticated,
        user: repository.session!.user,
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'an expired stored session signs out with a notice',
    setUp: () => repository.restoreFailure = const AuthFailure.sessionExpired(),
    build: buildBloc,
    act: (bloc) => bloc.add(const AuthRestoreRequested()),
    expect: () => [
      const AuthState(status: AuthStatus.unauthenticated, sessionExpired: true),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'login emits a submitting state then authenticates',
    setUp: () => repository.session = buildSession(),
    build: buildBloc,
    act: (bloc) => bloc.add(
      const AuthLoginSubmitted(
        email: 'sita@example.com',
        password: 'correct horse battery staple',
      ),
    ),
    expect: () => [
      const AuthState(status: AuthStatus.unauthenticated, isSubmitting: true),
      AuthState(
        status: AuthStatus.authenticated,
        user: repository.session!.user,
      ),
    ],
    verify: (_) {
      expect(repository.lastLoginEmail, 'sita@example.com');
    },
  );

  blocTest<AuthBloc, AuthState>(
    'invalid credentials surface a safe failure',
    setUp: () =>
        repository.loginFailure = const AuthFailure.invalidCredentials(),
    build: buildBloc,
    act: (bloc) => bloc.add(
      const AuthLoginSubmitted(
        email: 'sita@example.com',
        password: 'wrong password',
      ),
    ),
    expect: () => [
      const AuthState(status: AuthStatus.unauthenticated, isSubmitting: true),
      const AuthState(
        status: AuthStatus.unauthenticated,
        failure: AuthFailure.invalidCredentials(),
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'registration authenticates and forwards the optional phone',
    setUp: () => repository.session = buildSession(),
    build: buildBloc,
    act: (bloc) => bloc.add(
      const AuthRegistrationSubmitted(
        fullName: 'Sita Sharma',
        email: 'sita@example.com',
        password: 'correct horse battery staple',
        phone: '9812345678',
      ),
    ),
    expect: () => [
      const AuthState(status: AuthStatus.unauthenticated, isSubmitting: true),
      AuthState(
        status: AuthStatus.authenticated,
        user: repository.session!.user,
      ),
    ],
    verify: (_) {
      expect(repository.lastRegisteredName, 'Sita Sharma');
      expect(repository.lastRegisteredPhone, '9812345678');
    },
  );

  blocTest<AuthBloc, AuthState>(
    'logout clears the authenticated state',
    setUp: () => repository.session = buildSession(),
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const AuthRestoreRequested());
      await bloc.stream.firstWhere((state) => state.isAuthenticated);
      bloc.add(const AuthLogoutRequested());
    },
    expect: () => [
      AuthState(status: AuthStatus.authenticated, user: buildUser()),
      AuthState(
        status: AuthStatus.authenticated,
        user: buildUser(),
        isSubmitting: true,
      ),
      const AuthState(status: AuthStatus.unauthenticated),
    ],
    verify: (_) {
      expect(repository.logoutCalls, 1);
    },
  );

  blocTest<AuthBloc, AuthState>(
    'a failed logout-all keeps the local session for a retry',
    setUp: () {
      repository.session = buildSession();
      repository.logoutAllFailure = const AuthFailure.network();
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const AuthRestoreRequested());
      await bloc.stream.firstWhere((state) => state.isAuthenticated);
      bloc.add(const AuthLogoutAllRequested());
    },
    expect: () => [
      AuthState(
        status: AuthStatus.authenticated,
        user: repository.session!.user,
      ),
      AuthState(
        status: AuthStatus.authenticated,
        user: repository.session!.user,
        isSubmitting: true,
      ),
      AuthState(
        status: AuthStatus.authenticated,
        user: repository.session!.user,
        failure: const AuthFailure.network(),
      ),
    ],
  );

  test('a session-expiry event signs the user out', () async {
    repository.session = buildSession();
    final bloc = buildBloc();
    addTearDown(bloc.close);

    bloc.add(const AuthRestoreRequested());
    await bloc.stream.firstWhere((state) => state.isAuthenticated);

    final expired = bloc.stream.firstWhere(
      (state) => state.status == AuthStatus.unauthenticated,
    );
    events.notifyExpired();
    final state = await expired;

    expect(state.sessionExpired, isTrue);
    expect(repository.clearLocalCalls, 1);
  });
}
