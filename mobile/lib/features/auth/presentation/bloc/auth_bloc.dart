import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/auth_failure.dart';
import '../../domain/auth_repository.dart';
import '../../domain/auth_session_events.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository repository,
    required AuthSessionEvents sessionEvents,
  }) : _repository = repository,
       super(const AuthState(status: AuthStatus.restoring)) {
    on<AuthRestoreRequested>(_onRestore);
    on<AuthLoginSubmitted>(_onLogin);
    on<AuthRegistrationSubmitted>(_onRegister);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthLogoutAllRequested>(_onLogoutAll);
    on<AuthSessionExpired>(_onSessionExpired);

    _sessionSubscription = sessionEvents.expired.listen((_) {
      if (!isClosed) {
        add(const AuthSessionExpired());
      }
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<void> _sessionSubscription;

  Future<void> _onRestore(
    AuthRestoreRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final session = await _repository.restoreSession();
      if (session == null) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
        return;
      }
      emit(AuthState(status: AuthStatus.authenticated, user: session.user));
    } on AuthFailure catch (failure) {
      emit(_signedOutState(failure));
    } on Object {
      emit(
        const AuthState(
          status: AuthStatus.unauthenticated,
          failure: AuthFailure.unknown(),
        ),
      );
    }
  }

  Future<void> _onLogin(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isSubmitting) {
      return;
    }
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        user: null,
        isSubmitting: true,
        failure: null,
        sessionExpired: false,
      ),
    );

    try {
      final session = await _repository.login(
        email: event.email,
        password: event.password,
      );
      emit(AuthState(status: AuthStatus.authenticated, user: session.user));
    } on AuthFailure catch (failure) {
      emit(_signedOutState(failure));
    } on Object {
      emit(
        const AuthState(
          status: AuthStatus.unauthenticated,
          failure: AuthFailure.unknown(),
        ),
      );
    }
  }

  Future<void> _onRegister(
    AuthRegistrationSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isSubmitting) {
      return;
    }
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        user: null,
        isSubmitting: true,
        failure: null,
        sessionExpired: false,
      ),
    );

    try {
      final session = await _repository.register(
        fullName: event.fullName,
        email: event.email,
        password: event.password,
        phone: event.phone,
      );
      emit(AuthState(status: AuthStatus.authenticated, user: session.user));
    } on AuthFailure catch (failure) {
      emit(_signedOutState(failure));
    } on Object {
      emit(
        const AuthState(
          status: AuthStatus.unauthenticated,
          failure: AuthFailure.unknown(),
        ),
      );
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isSubmitting) {
      return;
    }
    emit(state.copyWith(isSubmitting: true, failure: null));
    try {
      await _repository.logout();
    } on Object {
      // The repository clears local tokens even when revocation fails, so the
      // user is signed out on this device regardless.
    }
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> _onLogoutAll(
    AuthLogoutAllRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isSubmitting || state.user == null) {
      return;
    }
    emit(state.copyWith(isSubmitting: true, failure: null));
    try {
      await _repository.logoutAll();
      emit(const AuthState(status: AuthStatus.unauthenticated));
    } on AuthFailure catch (failure) {
      if (failure is SessionExpiredFailure || failure is SuspendedFailure) {
        emit(_signedOutState(failure));
        return;
      }
      // Keep the local session so the user can retry the revocation.
      emit(state.copyWith(isSubmitting: false, failure: failure));
    } on Object {
      emit(
        state.copyWith(
          isSubmitting: false,
          failure: const AuthFailure.unknown(),
        ),
      );
    }
  }

  Future<void> _onSessionExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    if (state.status != AuthStatus.authenticated) {
      return;
    }
    try {
      await _repository.clearLocalSession();
    } on Object {
      // The UI must still leave the authenticated state.
    }
    emit(
      const AuthState(status: AuthStatus.unauthenticated, sessionExpired: true),
    );
  }

  AuthState _signedOutState(AuthFailure failure) {
    final expired = failure is SessionExpiredFailure;
    return AuthState(
      status: AuthStatus.unauthenticated,
      failure: expired ? null : failure,
      sessionExpired: expired,
    );
  }

  @override
  Future<void> close() async {
    await _sessionSubscription.cancel();
    return super.close();
  }
}
