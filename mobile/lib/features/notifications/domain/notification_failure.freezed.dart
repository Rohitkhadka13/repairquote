// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationFailure()';
}


}

/// @nodoc
class $NotificationFailureCopyWith<$Res>  {
$NotificationFailureCopyWith(NotificationFailure _, $Res Function(NotificationFailure) __);
}


/// Adds pattern-matching-related methods to [NotificationFailure].
extension NotificationFailurePatterns on NotificationFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NotificationNetworkFailure value)?  network,TResult Function( NotificationRateLimitedFailure value)?  rateLimited,TResult Function( NotificationNotFoundFailure value)?  notFound,TResult Function( NotificationServerFailure value)?  server,TResult Function( NotificationUnknownFailure value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NotificationNetworkFailure() when network != null:
return network(_that);case NotificationRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case NotificationNotFoundFailure() when notFound != null:
return notFound(_that);case NotificationServerFailure() when server != null:
return server(_that);case NotificationUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NotificationNetworkFailure value)  network,required TResult Function( NotificationRateLimitedFailure value)  rateLimited,required TResult Function( NotificationNotFoundFailure value)  notFound,required TResult Function( NotificationServerFailure value)  server,required TResult Function( NotificationUnknownFailure value)  unknown,}){
final _that = this;
switch (_that) {
case NotificationNetworkFailure():
return network(_that);case NotificationRateLimitedFailure():
return rateLimited(_that);case NotificationNotFoundFailure():
return notFound(_that);case NotificationServerFailure():
return server(_that);case NotificationUnknownFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NotificationNetworkFailure value)?  network,TResult? Function( NotificationRateLimitedFailure value)?  rateLimited,TResult? Function( NotificationNotFoundFailure value)?  notFound,TResult? Function( NotificationServerFailure value)?  server,TResult? Function( NotificationUnknownFailure value)?  unknown,}){
final _that = this;
switch (_that) {
case NotificationNetworkFailure() when network != null:
return network(_that);case NotificationRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case NotificationNotFoundFailure() when notFound != null:
return notFound(_that);case NotificationServerFailure() when server != null:
return server(_that);case NotificationUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  network,TResult Function( Duration retryAfter)?  rateLimited,TResult Function()?  notFound,TResult Function()?  server,TResult Function()?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NotificationNetworkFailure() when network != null:
return network();case NotificationRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case NotificationNotFoundFailure() when notFound != null:
return notFound();case NotificationServerFailure() when server != null:
return server();case NotificationUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  network,required TResult Function( Duration retryAfter)  rateLimited,required TResult Function()  notFound,required TResult Function()  server,required TResult Function()  unknown,}) {final _that = this;
switch (_that) {
case NotificationNetworkFailure():
return network();case NotificationRateLimitedFailure():
return rateLimited(_that.retryAfter);case NotificationNotFoundFailure():
return notFound();case NotificationServerFailure():
return server();case NotificationUnknownFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  network,TResult? Function( Duration retryAfter)?  rateLimited,TResult? Function()?  notFound,TResult? Function()?  server,TResult? Function()?  unknown,}) {final _that = this;
switch (_that) {
case NotificationNetworkFailure() when network != null:
return network();case NotificationRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case NotificationNotFoundFailure() when notFound != null:
return notFound();case NotificationServerFailure() when server != null:
return server();case NotificationUnknownFailure() when unknown != null:
return unknown();case _:
  return null;

}
}

}

/// @nodoc


class NotificationNetworkFailure implements NotificationFailure {
  const NotificationNetworkFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationNetworkFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationFailure.network()';
}


}




/// @nodoc


class NotificationRateLimitedFailure implements NotificationFailure {
  const NotificationRateLimitedFailure({required this.retryAfter});
  

 final  Duration retryAfter;

/// Create a copy of NotificationFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationRateLimitedFailureCopyWith<NotificationRateLimitedFailure> get copyWith => _$NotificationRateLimitedFailureCopyWithImpl<NotificationRateLimitedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationRateLimitedFailure&&(identical(other.retryAfter, retryAfter) || other.retryAfter == retryAfter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,retryAfter);
}

@override
String toString() {
    return 'NotificationFailure.rateLimited(retryAfter: $retryAfter)';
}


}

/// @nodoc
abstract mixin class $NotificationRateLimitedFailureCopyWith<$Res> implements $NotificationFailureCopyWith<$Res> {
  factory $NotificationRateLimitedFailureCopyWith(NotificationRateLimitedFailure value, $Res Function(NotificationRateLimitedFailure) _then) = _$NotificationRateLimitedFailureCopyWithImpl;
@useResult
$Res call({
 Duration retryAfter
});




}
/// @nodoc
class _$NotificationRateLimitedFailureCopyWithImpl<$Res>
    implements $NotificationRateLimitedFailureCopyWith<$Res> {
  _$NotificationRateLimitedFailureCopyWithImpl(this._self, this._then);

  final NotificationRateLimitedFailure _self;
  final $Res Function(NotificationRateLimitedFailure) _then;

/// Create a copy of NotificationFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? retryAfter = null,}) {
  return _then(NotificationRateLimitedFailure(
retryAfter: null == retryAfter ? _self.retryAfter : retryAfter // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc


class NotificationNotFoundFailure implements NotificationFailure {
  const NotificationNotFoundFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationNotFoundFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationFailure.notFound()';
}


}




/// @nodoc


class NotificationServerFailure implements NotificationFailure {
  const NotificationServerFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationServerFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationFailure.server()';
}


}




/// @nodoc


class NotificationUnknownFailure implements NotificationFailure {
  const NotificationUnknownFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationUnknownFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationFailure.unknown()';
}


}




// dart format on
