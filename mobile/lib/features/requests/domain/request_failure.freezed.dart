// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestFailure()';
}


}

/// @nodoc
class $RequestFailureCopyWith<$Res>  {
$RequestFailureCopyWith(RequestFailure _, $Res Function(RequestFailure) __);
}


/// Adds pattern-matching-related methods to [RequestFailure].
extension RequestFailurePatterns on RequestFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RequestNetworkFailure value)?  network,TResult Function( RequestRateLimitedFailure value)?  rateLimited,TResult Function( RequestValidationFailure value)?  validation,TResult Function( RequestConflictFailure value)?  conflict,TResult Function( RequestNotFoundFailure value)?  notFound,TResult Function( RequestImageTooLargeFailure value)?  imageTooLarge,TResult Function( RequestUnsupportedImageFailure value)?  unsupportedImage,TResult Function( RequestServerFailure value)?  server,TResult Function( RequestUnknownFailure value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RequestNetworkFailure() when network != null:
return network(_that);case RequestRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case RequestValidationFailure() when validation != null:
return validation(_that);case RequestConflictFailure() when conflict != null:
return conflict(_that);case RequestNotFoundFailure() when notFound != null:
return notFound(_that);case RequestImageTooLargeFailure() when imageTooLarge != null:
return imageTooLarge(_that);case RequestUnsupportedImageFailure() when unsupportedImage != null:
return unsupportedImage(_that);case RequestServerFailure() when server != null:
return server(_that);case RequestUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RequestNetworkFailure value)  network,required TResult Function( RequestRateLimitedFailure value)  rateLimited,required TResult Function( RequestValidationFailure value)  validation,required TResult Function( RequestConflictFailure value)  conflict,required TResult Function( RequestNotFoundFailure value)  notFound,required TResult Function( RequestImageTooLargeFailure value)  imageTooLarge,required TResult Function( RequestUnsupportedImageFailure value)  unsupportedImage,required TResult Function( RequestServerFailure value)  server,required TResult Function( RequestUnknownFailure value)  unknown,}){
final _that = this;
switch (_that) {
case RequestNetworkFailure():
return network(_that);case RequestRateLimitedFailure():
return rateLimited(_that);case RequestValidationFailure():
return validation(_that);case RequestConflictFailure():
return conflict(_that);case RequestNotFoundFailure():
return notFound(_that);case RequestImageTooLargeFailure():
return imageTooLarge(_that);case RequestUnsupportedImageFailure():
return unsupportedImage(_that);case RequestServerFailure():
return server(_that);case RequestUnknownFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RequestNetworkFailure value)?  network,TResult? Function( RequestRateLimitedFailure value)?  rateLimited,TResult? Function( RequestValidationFailure value)?  validation,TResult? Function( RequestConflictFailure value)?  conflict,TResult? Function( RequestNotFoundFailure value)?  notFound,TResult? Function( RequestImageTooLargeFailure value)?  imageTooLarge,TResult? Function( RequestUnsupportedImageFailure value)?  unsupportedImage,TResult? Function( RequestServerFailure value)?  server,TResult? Function( RequestUnknownFailure value)?  unknown,}){
final _that = this;
switch (_that) {
case RequestNetworkFailure() when network != null:
return network(_that);case RequestRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case RequestValidationFailure() when validation != null:
return validation(_that);case RequestConflictFailure() when conflict != null:
return conflict(_that);case RequestNotFoundFailure() when notFound != null:
return notFound(_that);case RequestImageTooLargeFailure() when imageTooLarge != null:
return imageTooLarge(_that);case RequestUnsupportedImageFailure() when unsupportedImage != null:
return unsupportedImage(_that);case RequestServerFailure() when server != null:
return server(_that);case RequestUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  network,TResult Function( Duration retryAfter)?  rateLimited,TResult Function( Map<String, String> fieldErrors)?  validation,TResult Function()?  conflict,TResult Function()?  notFound,TResult Function()?  imageTooLarge,TResult Function()?  unsupportedImage,TResult Function()?  server,TResult Function()?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RequestNetworkFailure() when network != null:
return network();case RequestRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case RequestValidationFailure() when validation != null:
return validation(_that.fieldErrors);case RequestConflictFailure() when conflict != null:
return conflict();case RequestNotFoundFailure() when notFound != null:
return notFound();case RequestImageTooLargeFailure() when imageTooLarge != null:
return imageTooLarge();case RequestUnsupportedImageFailure() when unsupportedImage != null:
return unsupportedImage();case RequestServerFailure() when server != null:
return server();case RequestUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  network,required TResult Function( Duration retryAfter)  rateLimited,required TResult Function( Map<String, String> fieldErrors)  validation,required TResult Function()  conflict,required TResult Function()  notFound,required TResult Function()  imageTooLarge,required TResult Function()  unsupportedImage,required TResult Function()  server,required TResult Function()  unknown,}) {final _that = this;
switch (_that) {
case RequestNetworkFailure():
return network();case RequestRateLimitedFailure():
return rateLimited(_that.retryAfter);case RequestValidationFailure():
return validation(_that.fieldErrors);case RequestConflictFailure():
return conflict();case RequestNotFoundFailure():
return notFound();case RequestImageTooLargeFailure():
return imageTooLarge();case RequestUnsupportedImageFailure():
return unsupportedImage();case RequestServerFailure():
return server();case RequestUnknownFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  network,TResult? Function( Duration retryAfter)?  rateLimited,TResult? Function( Map<String, String> fieldErrors)?  validation,TResult? Function()?  conflict,TResult? Function()?  notFound,TResult? Function()?  imageTooLarge,TResult? Function()?  unsupportedImage,TResult? Function()?  server,TResult? Function()?  unknown,}) {final _that = this;
switch (_that) {
case RequestNetworkFailure() when network != null:
return network();case RequestRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case RequestValidationFailure() when validation != null:
return validation(_that.fieldErrors);case RequestConflictFailure() when conflict != null:
return conflict();case RequestNotFoundFailure() when notFound != null:
return notFound();case RequestImageTooLargeFailure() when imageTooLarge != null:
return imageTooLarge();case RequestUnsupportedImageFailure() when unsupportedImage != null:
return unsupportedImage();case RequestServerFailure() when server != null:
return server();case RequestUnknownFailure() when unknown != null:
return unknown();case _:
  return null;

}
}

}

/// @nodoc


class RequestNetworkFailure implements RequestFailure {
  const RequestNetworkFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestNetworkFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestFailure.network()';
}


}




/// @nodoc


class RequestRateLimitedFailure implements RequestFailure {
  const RequestRateLimitedFailure({required this.retryAfter});
  

 final  Duration retryAfter;

/// Create a copy of RequestFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestRateLimitedFailureCopyWith<RequestRateLimitedFailure> get copyWith => _$RequestRateLimitedFailureCopyWithImpl<RequestRateLimitedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestRateLimitedFailure&&(identical(other.retryAfter, retryAfter) || other.retryAfter == retryAfter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,retryAfter);
}

@override
String toString() {
    return 'RequestFailure.rateLimited(retryAfter: $retryAfter)';
}


}

/// @nodoc
abstract mixin class $RequestRateLimitedFailureCopyWith<$Res> implements $RequestFailureCopyWith<$Res> {
  factory $RequestRateLimitedFailureCopyWith(RequestRateLimitedFailure value, $Res Function(RequestRateLimitedFailure) _then) = _$RequestRateLimitedFailureCopyWithImpl;
@useResult
$Res call({
 Duration retryAfter
});




}
/// @nodoc
class _$RequestRateLimitedFailureCopyWithImpl<$Res>
    implements $RequestRateLimitedFailureCopyWith<$Res> {
  _$RequestRateLimitedFailureCopyWithImpl(this._self, this._then);

  final RequestRateLimitedFailure _self;
  final $Res Function(RequestRateLimitedFailure) _then;

/// Create a copy of RequestFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? retryAfter = null,}) {
  return _then(RequestRateLimitedFailure(
retryAfter: null == retryAfter ? _self.retryAfter : retryAfter // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc


class RequestValidationFailure implements RequestFailure {
  const RequestValidationFailure({required  Map<String, String> fieldErrors}): _fieldErrors = fieldErrors;
  

 final  Map<String, String> _fieldErrors;
 Map<String, String> get fieldErrors {
  if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldErrors);
}


/// Create a copy of RequestFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestValidationFailureCopyWith<RequestValidationFailure> get copyWith => _$RequestValidationFailureCopyWithImpl<RequestValidationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestValidationFailure&&const DeepCollectionEquality().equals(other.fieldErrors, _fieldErrors));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_fieldErrors));
}

@override
String toString() {
    return 'RequestFailure.validation(fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class $RequestValidationFailureCopyWith<$Res> implements $RequestFailureCopyWith<$Res> {
  factory $RequestValidationFailureCopyWith(RequestValidationFailure value, $Res Function(RequestValidationFailure) _then) = _$RequestValidationFailureCopyWithImpl;
@useResult
$Res call({
 Map<String, String> fieldErrors
});




}
/// @nodoc
class _$RequestValidationFailureCopyWithImpl<$Res>
    implements $RequestValidationFailureCopyWith<$Res> {
  _$RequestValidationFailureCopyWithImpl(this._self, this._then);

  final RequestValidationFailure _self;
  final $Res Function(RequestValidationFailure) _then;

/// Create a copy of RequestFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? fieldErrors = null,}) {
  return _then(RequestValidationFailure(
fieldErrors: null == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

/// @nodoc


class RequestConflictFailure implements RequestFailure {
  const RequestConflictFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestConflictFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestFailure.conflict()';
}


}




/// @nodoc


class RequestNotFoundFailure implements RequestFailure {
  const RequestNotFoundFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestNotFoundFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestFailure.notFound()';
}


}




/// @nodoc


class RequestImageTooLargeFailure implements RequestFailure {
  const RequestImageTooLargeFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestImageTooLargeFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestFailure.imageTooLarge()';
}


}




/// @nodoc


class RequestUnsupportedImageFailure implements RequestFailure {
  const RequestUnsupportedImageFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestUnsupportedImageFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestFailure.unsupportedImage()';
}


}




/// @nodoc


class RequestServerFailure implements RequestFailure {
  const RequestServerFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestServerFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestFailure.server()';
}


}




/// @nodoc


class RequestUnknownFailure implements RequestFailure {
  const RequestUnknownFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestUnknownFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestFailure.unknown()';
}


}




// dart format on
