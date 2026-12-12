import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/auth_failure.dart';
import '../../domain/auth_user.dart';

part 'auth_state.freezed.dart';

/// High-level authentication status used by routing.
enum AuthStatus { restoring, unauthenticated, authenticated }

@freezed
abstract class AuthState with _$AuthState {
  const AuthState._();

  const factory AuthState({
    required AuthStatus status,
    AuthUser? user,
    @Default(false) bool isSubmitting,
    AuthFailure? failure,
    @Default(false) bool sessionExpired,
  }) = _AuthState;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}
