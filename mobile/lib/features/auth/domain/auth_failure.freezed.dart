// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFailure()';
}


}

/// @nodoc
class $AuthFailureCopyWith<$Res>  {
$AuthFailureCopyWith(AuthFailure _, $Res Function(AuthFailure) __);
}


/// Adds pattern-matching-related methods to [AuthFailure].
extension AuthFailurePatterns on AuthFailure {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InvalidCredentialsFailure value)?  invalidCredentials,TResult Function( EmailInUseFailure value)?  emailInUse,TResult Function( SuspendedFailure value)?  suspended,TResult Function( SessionExpiredFailure value)?  sessionExpired,TResult Function( RateLimitedFailure value)?  rateLimited,TResult Function( ValidationFailure value)?  validation,TResult Function( NetworkFailure value)?  network,TResult Function( ServerFailure value)?  server,TResult Function( UnknownFailure value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InvalidCredentialsFailure() when invalidCredentials != null:
return invalidCredentials(_that);case EmailInUseFailure() when emailInUse != null:
return emailInUse(_that);case SuspendedFailure() when suspended != null:
return suspended(_that);case SessionExpiredFailure() when sessionExpired != null:
return sessionExpired(_that);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case ValidationFailure() when validation != null:
return validation(_that);case NetworkFailure() when network != null:
return network(_that);case ServerFailure() when server != null:
return server(_that);case UnknownFailure() when unknown != null:
return unknown(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InvalidCredentialsFailure value)  invalidCredentials,required TResult Function( EmailInUseFailure value)  emailInUse,required TResult Function( SuspendedFailure value)  suspended,required TResult Function( SessionExpiredFailure value)  sessionExpired,required TResult Function( RateLimitedFailure value)  rateLimited,required TResult Function( ValidationFailure value)  validation,required TResult Function( NetworkFailure value)  network,required TResult Function( ServerFailure value)  server,required TResult Function( UnknownFailure value)  unknown,}){
final _that = this;
switch (_that) {
case InvalidCredentialsFailure():
return invalidCredentials(_that);case EmailInUseFailure():
return emailInUse(_that);case SuspendedFailure():
return suspended(_that);case SessionExpiredFailure():
return sessionExpired(_that);case RateLimitedFailure():
return rateLimited(_that);case ValidationFailure():
return validation(_that);case NetworkFailure():
return network(_that);case ServerFailure():
return server(_that);case UnknownFailure():
return unknown(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InvalidCredentialsFailure value)?  invalidCredentials,TResult? Function( EmailInUseFailure value)?  emailInUse,TResult? Function( SuspendedFailure value)?  suspended,TResult? Function( SessionExpiredFailure value)?  sessionExpired,TResult? Function( RateLimitedFailure value)?  rateLimited,TResult? Function( ValidationFailure value)?  validation,TResult? Function( NetworkFailure value)?  network,TResult? Function( ServerFailure value)?  server,TResult? Function( UnknownFailure value)?  unknown,}){
final _that = this;
switch (_that) {
case InvalidCredentialsFailure() when invalidCredentials != null:
return invalidCredentials(_that);case EmailInUseFailure() when emailInUse != null:
return emailInUse(_that);case SuspendedFailure() when suspended != null:
return suspended(_that);case SessionExpiredFailure() when sessionExpired != null:
return sessionExpired(_that);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case ValidationFailure() when validation != null:
return validation(_that);case NetworkFailure() when network != null:
return network(_that);case ServerFailure() when server != null:
return server(_that);case UnknownFailure() when unknown != null:
return unknown(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  invalidCredentials,TResult Function()?  emailInUse,TResult Function()?  suspended,TResult Function()?  sessionExpired,TResult Function( Duration retryAfter)?  rateLimited,TResult Function( Map<String, String> fieldErrors)?  validation,TResult Function()?  network,TResult Function()?  server,TResult Function()?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InvalidCredentialsFailure() when invalidCredentials != null:
return invalidCredentials();case EmailInUseFailure() when emailInUse != null:
return emailInUse();case SuspendedFailure() when suspended != null:
return suspended();case SessionExpiredFailure() when sessionExpired != null:
return sessionExpired();case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case ValidationFailure() when validation != null:
return validation(_that.fieldErrors);case NetworkFailure() when network != null:
return network();case ServerFailure() when server != null:
return server();case UnknownFailure() when unknown != null:
return unknown();case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  invalidCredentials,required TResult Function()  emailInUse,required TResult Function()  suspended,required TResult Function()  sessionExpired,required TResult Function( Duration retryAfter)  rateLimited,required TResult Function( Map<String, String> fieldErrors)  validation,required TResult Function()  network,required TResult Function()  server,required TResult Function()  unknown,}) {final _that = this;
switch (_that) {
case InvalidCredentialsFailure():
return invalidCredentials();case EmailInUseFailure():
return emailInUse();case SuspendedFailure():
return suspended();case SessionExpiredFailure():
return sessionExpired();case RateLimitedFailure():
return rateLimited(_that.retryAfter);case ValidationFailure():
return validation(_that.fieldErrors);case NetworkFailure():
return network();case ServerFailure():
return server();case UnknownFailure():
return unknown();}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  invalidCredentials,TResult? Function()?  emailInUse,TResult? Function()?  suspended,TResult? Function()?  sessionExpired,TResult? Function( Duration retryAfter)?  rateLimited,TResult? Function( Map<String, String> fieldErrors)?  validation,TResult? Function()?  network,TResult? Function()?  server,TResult? Function()?  unknown,}) {final _that = this;
switch (_that) {
case InvalidCredentialsFailure() when invalidCredentials != null:
return invalidCredentials();case EmailInUseFailure() when emailInUse != null:
return emailInUse();case SuspendedFailure() when suspended != null:
return suspended();case SessionExpiredFailure() when sessionExpired != null:
return sessionExpired();case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case ValidationFailure() when validation != null:
return validation(_that.fieldErrors);case NetworkFailure() when network != null:
return network();case ServerFailure() when server != null:
return server();case UnknownFailure() when unknown != null:
return unknown();case _:
  return null;

}
}

}

/// @nodoc


class InvalidCredentialsFailure implements AuthFailure {
  const InvalidCredentialsFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvalidCredentialsFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFailure.invalidCredentials()';
}


}




/// @nodoc


class EmailInUseFailure implements AuthFailure {
  const EmailInUseFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EmailInUseFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFailure.emailInUse()';
}


}




/// @nodoc


class SuspendedFailure implements AuthFailure {
  const SuspendedFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SuspendedFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFailure.suspended()';
}


}




/// @nodoc


class SessionExpiredFailure implements AuthFailure {
  const SessionExpiredFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionExpiredFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFailure.sessionExpired()';
}


}




/// @nodoc


class RateLimitedFailure implements AuthFailure {
  const RateLimitedFailure({required this.retryAfter});
  

 final  Duration retryAfter;

/// Create a copy of AuthFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RateLimitedFailureCopyWith<RateLimitedFailure> get copyWith => _$RateLimitedFailureCopyWithImpl<RateLimitedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RateLimitedFailure&&(identical(other.retryAfter, retryAfter) || other.retryAfter == retryAfter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,retryAfter);
}

@override
String toString() {
    return 'AuthFailure.rateLimited(retryAfter: $retryAfter)';
}


}

/// @nodoc
abstract mixin class $RateLimitedFailureCopyWith<$Res> implements $AuthFailureCopyWith<$Res> {
  factory $RateLimitedFailureCopyWith(RateLimitedFailure value, $Res Function(RateLimitedFailure) _then) = _$RateLimitedFailureCopyWithImpl;
@useResult
$Res call({
 Duration retryAfter
});




}
/// @nodoc
class _$RateLimitedFailureCopyWithImpl<$Res>
    implements $RateLimitedFailureCopyWith<$Res> {
  _$RateLimitedFailureCopyWithImpl(this._self, this._then);

  final RateLimitedFailure _self;
  final $Res Function(RateLimitedFailure) _then;

/// Create a copy of AuthFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? retryAfter = null,}) {
  return _then(RateLimitedFailure(
retryAfter: null == retryAfter ? _self.retryAfter : retryAfter // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc


class ValidationFailure implements AuthFailure {
  const ValidationFailure({required  Map<String, String> fieldErrors}): _fieldErrors = fieldErrors;
  

 final  Map<String, String> _fieldErrors;
 Map<String, String> get fieldErrors {
  if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldErrors);
}


/// Create a copy of AuthFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ValidationFailureCopyWith<ValidationFailure> get copyWith => _$ValidationFailureCopyWithImpl<ValidationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ValidationFailure&&const DeepCollectionEquality().equals(other.fieldErrors, _fieldErrors));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_fieldErrors));
}

@override
String toString() {
    return 'AuthFailure.validation(fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class $ValidationFailureCopyWith<$Res> implements $AuthFailureCopyWith<$Res> {
  factory $ValidationFailureCopyWith(ValidationFailure value, $Res Function(ValidationFailure) _then) = _$ValidationFailureCopyWithImpl;
@useResult
$Res call({
 Map<String, String> fieldErrors
});




}
/// @nodoc
class _$ValidationFailureCopyWithImpl<$Res>
    implements $ValidationFailureCopyWith<$Res> {
  _$ValidationFailureCopyWithImpl(this._self, this._then);

  final ValidationFailure _self;
  final $Res Function(ValidationFailure) _then;

/// Create a copy of AuthFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? fieldErrors = null,}) {
  return _then(ValidationFailure(
fieldErrors: null == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

/// @nodoc


class NetworkFailure implements AuthFailure {
  const NetworkFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFailure.network()';
}


}




/// @nodoc


class ServerFailure implements AuthFailure {
  const ServerFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFailure.server()';
}


}




/// @nodoc


class UnknownFailure implements AuthFailure {
  const UnknownFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnknownFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFailure.unknown()';
}


}




// dart format on
