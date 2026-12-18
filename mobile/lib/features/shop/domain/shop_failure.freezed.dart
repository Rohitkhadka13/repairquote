// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShopFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShopFailure()';
}


}

/// @nodoc
class $ShopFailureCopyWith<$Res>  {
$ShopFailureCopyWith(ShopFailure _, $Res Function(ShopFailure) __);
}


/// Adds pattern-matching-related methods to [ShopFailure].
extension ShopFailurePatterns on ShopFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ShopNetworkFailure value)?  network,TResult Function( ShopRateLimitedFailure value)?  rateLimited,TResult Function( ShopValidationFailure value)?  validation,TResult Function( ShopForbiddenFailure value)?  forbidden,TResult Function( ShopConflictFailure value)?  conflict,TResult Function( ShopNotFoundFailure value)?  notFound,TResult Function( ShopServerFailure value)?  server,TResult Function( ShopUnknownFailure value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ShopNetworkFailure() when network != null:
return network(_that);case ShopRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case ShopValidationFailure() when validation != null:
return validation(_that);case ShopForbiddenFailure() when forbidden != null:
return forbidden(_that);case ShopConflictFailure() when conflict != null:
return conflict(_that);case ShopNotFoundFailure() when notFound != null:
return notFound(_that);case ShopServerFailure() when server != null:
return server(_that);case ShopUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ShopNetworkFailure value)  network,required TResult Function( ShopRateLimitedFailure value)  rateLimited,required TResult Function( ShopValidationFailure value)  validation,required TResult Function( ShopForbiddenFailure value)  forbidden,required TResult Function( ShopConflictFailure value)  conflict,required TResult Function( ShopNotFoundFailure value)  notFound,required TResult Function( ShopServerFailure value)  server,required TResult Function( ShopUnknownFailure value)  unknown,}){
final _that = this;
switch (_that) {
case ShopNetworkFailure():
return network(_that);case ShopRateLimitedFailure():
return rateLimited(_that);case ShopValidationFailure():
return validation(_that);case ShopForbiddenFailure():
return forbidden(_that);case ShopConflictFailure():
return conflict(_that);case ShopNotFoundFailure():
return notFound(_that);case ShopServerFailure():
return server(_that);case ShopUnknownFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ShopNetworkFailure value)?  network,TResult? Function( ShopRateLimitedFailure value)?  rateLimited,TResult? Function( ShopValidationFailure value)?  validation,TResult? Function( ShopForbiddenFailure value)?  forbidden,TResult? Function( ShopConflictFailure value)?  conflict,TResult? Function( ShopNotFoundFailure value)?  notFound,TResult? Function( ShopServerFailure value)?  server,TResult? Function( ShopUnknownFailure value)?  unknown,}){
final _that = this;
switch (_that) {
case ShopNetworkFailure() when network != null:
return network(_that);case ShopRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case ShopValidationFailure() when validation != null:
return validation(_that);case ShopForbiddenFailure() when forbidden != null:
return forbidden(_that);case ShopConflictFailure() when conflict != null:
return conflict(_that);case ShopNotFoundFailure() when notFound != null:
return notFound(_that);case ShopServerFailure() when server != null:
return server(_that);case ShopUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  network,TResult Function( Duration retryAfter)?  rateLimited,TResult Function( Map<String, String> fieldErrors)?  validation,TResult Function()?  forbidden,TResult Function()?  conflict,TResult Function()?  notFound,TResult Function()?  server,TResult Function()?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ShopNetworkFailure() when network != null:
return network();case ShopRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case ShopValidationFailure() when validation != null:
return validation(_that.fieldErrors);case ShopForbiddenFailure() when forbidden != null:
return forbidden();case ShopConflictFailure() when conflict != null:
return conflict();case ShopNotFoundFailure() when notFound != null:
return notFound();case ShopServerFailure() when server != null:
return server();case ShopUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  network,required TResult Function( Duration retryAfter)  rateLimited,required TResult Function( Map<String, String> fieldErrors)  validation,required TResult Function()  forbidden,required TResult Function()  conflict,required TResult Function()  notFound,required TResult Function()  server,required TResult Function()  unknown,}) {final _that = this;
switch (_that) {
case ShopNetworkFailure():
return network();case ShopRateLimitedFailure():
return rateLimited(_that.retryAfter);case ShopValidationFailure():
return validation(_that.fieldErrors);case ShopForbiddenFailure():
return forbidden();case ShopConflictFailure():
return conflict();case ShopNotFoundFailure():
return notFound();case ShopServerFailure():
return server();case ShopUnknownFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  network,TResult? Function( Duration retryAfter)?  rateLimited,TResult? Function( Map<String, String> fieldErrors)?  validation,TResult? Function()?  forbidden,TResult? Function()?  conflict,TResult? Function()?  notFound,TResult? Function()?  server,TResult? Function()?  unknown,}) {final _that = this;
switch (_that) {
case ShopNetworkFailure() when network != null:
return network();case ShopRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case ShopValidationFailure() when validation != null:
return validation(_that.fieldErrors);case ShopForbiddenFailure() when forbidden != null:
return forbidden();case ShopConflictFailure() when conflict != null:
return conflict();case ShopNotFoundFailure() when notFound != null:
return notFound();case ShopServerFailure() when server != null:
return server();case ShopUnknownFailure() when unknown != null:
return unknown();case _:
  return null;

}
}

}

/// @nodoc


class ShopNetworkFailure implements ShopFailure {
  const ShopNetworkFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopNetworkFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShopFailure.network()';
}


}




/// @nodoc


class ShopRateLimitedFailure implements ShopFailure {
  const ShopRateLimitedFailure({required this.retryAfter});
  

 final  Duration retryAfter;

/// Create a copy of ShopFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopRateLimitedFailureCopyWith<ShopRateLimitedFailure> get copyWith => _$ShopRateLimitedFailureCopyWithImpl<ShopRateLimitedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopRateLimitedFailure&&(identical(other.retryAfter, retryAfter) || other.retryAfter == retryAfter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,retryAfter);
}

@override
String toString() {
    return 'ShopFailure.rateLimited(retryAfter: $retryAfter)';
}


}

/// @nodoc
abstract mixin class $ShopRateLimitedFailureCopyWith<$Res> implements $ShopFailureCopyWith<$Res> {
  factory $ShopRateLimitedFailureCopyWith(ShopRateLimitedFailure value, $Res Function(ShopRateLimitedFailure) _then) = _$ShopRateLimitedFailureCopyWithImpl;
@useResult
$Res call({
 Duration retryAfter
});




}
/// @nodoc
class _$ShopRateLimitedFailureCopyWithImpl<$Res>
    implements $ShopRateLimitedFailureCopyWith<$Res> {
  _$ShopRateLimitedFailureCopyWithImpl(this._self, this._then);

  final ShopRateLimitedFailure _self;
  final $Res Function(ShopRateLimitedFailure) _then;

/// Create a copy of ShopFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? retryAfter = null,}) {
  return _then(ShopRateLimitedFailure(
retryAfter: null == retryAfter ? _self.retryAfter : retryAfter // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc


class ShopValidationFailure implements ShopFailure {
  const ShopValidationFailure({required  Map<String, String> fieldErrors}): _fieldErrors = fieldErrors;
  

 final  Map<String, String> _fieldErrors;
 Map<String, String> get fieldErrors {
  if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldErrors);
}


/// Create a copy of ShopFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopValidationFailureCopyWith<ShopValidationFailure> get copyWith => _$ShopValidationFailureCopyWithImpl<ShopValidationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopValidationFailure&&const DeepCollectionEquality().equals(other.fieldErrors, _fieldErrors));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_fieldErrors));
}

@override
String toString() {
    return 'ShopFailure.validation(fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class $ShopValidationFailureCopyWith<$Res> implements $ShopFailureCopyWith<$Res> {
  factory $ShopValidationFailureCopyWith(ShopValidationFailure value, $Res Function(ShopValidationFailure) _then) = _$ShopValidationFailureCopyWithImpl;
@useResult
$Res call({
 Map<String, String> fieldErrors
});




}
/// @nodoc
class _$ShopValidationFailureCopyWithImpl<$Res>
    implements $ShopValidationFailureCopyWith<$Res> {
  _$ShopValidationFailureCopyWithImpl(this._self, this._then);

  final ShopValidationFailure _self;
  final $Res Function(ShopValidationFailure) _then;

/// Create a copy of ShopFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? fieldErrors = null,}) {
  return _then(ShopValidationFailure(
fieldErrors: null == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

/// @nodoc


class ShopForbiddenFailure implements ShopFailure {
  const ShopForbiddenFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopForbiddenFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShopFailure.forbidden()';
}


}




/// @nodoc


class ShopConflictFailure implements ShopFailure {
  const ShopConflictFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopConflictFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShopFailure.conflict()';
}


}




/// @nodoc


class ShopNotFoundFailure implements ShopFailure {
  const ShopNotFoundFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopNotFoundFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShopFailure.notFound()';
}


}




/// @nodoc


class ShopServerFailure implements ShopFailure {
  const ShopServerFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopServerFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShopFailure.server()';
}


}




/// @nodoc


class ShopUnknownFailure implements ShopFailure {
  const ShopUnknownFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopUnknownFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShopFailure.unknown()';
}


}




// dart format on
