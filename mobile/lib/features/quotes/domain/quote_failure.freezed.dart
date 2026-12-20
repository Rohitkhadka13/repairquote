// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quote_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QuoteFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuoteFailure()';
}


}

/// @nodoc
class $QuoteFailureCopyWith<$Res>  {
$QuoteFailureCopyWith(QuoteFailure _, $Res Function(QuoteFailure) __);
}


/// Adds pattern-matching-related methods to [QuoteFailure].
extension QuoteFailurePatterns on QuoteFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( QuoteNetworkFailure value)?  network,TResult Function( QuoteRateLimitedFailure value)?  rateLimited,TResult Function( QuoteValidationFailure value)?  validation,TResult Function( QuotePhoneRequiredForConsentFailure value)?  phoneRequiredForConsent,TResult Function( QuoteNotAcceptableFailure value)?  notAcceptable,TResult Function( QuoteForbiddenFailure value)?  forbidden,TResult Function( QuoteConflictFailure value)?  conflict,TResult Function( QuoteNotFoundFailure value)?  notFound,TResult Function( QuoteServerFailure value)?  server,TResult Function( QuoteUnknownFailure value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case QuoteNetworkFailure() when network != null:
return network(_that);case QuoteRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case QuoteValidationFailure() when validation != null:
return validation(_that);case QuotePhoneRequiredForConsentFailure() when phoneRequiredForConsent != null:
return phoneRequiredForConsent(_that);case QuoteNotAcceptableFailure() when notAcceptable != null:
return notAcceptable(_that);case QuoteForbiddenFailure() when forbidden != null:
return forbidden(_that);case QuoteConflictFailure() when conflict != null:
return conflict(_that);case QuoteNotFoundFailure() when notFound != null:
return notFound(_that);case QuoteServerFailure() when server != null:
return server(_that);case QuoteUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( QuoteNetworkFailure value)  network,required TResult Function( QuoteRateLimitedFailure value)  rateLimited,required TResult Function( QuoteValidationFailure value)  validation,required TResult Function( QuotePhoneRequiredForConsentFailure value)  phoneRequiredForConsent,required TResult Function( QuoteNotAcceptableFailure value)  notAcceptable,required TResult Function( QuoteForbiddenFailure value)  forbidden,required TResult Function( QuoteConflictFailure value)  conflict,required TResult Function( QuoteNotFoundFailure value)  notFound,required TResult Function( QuoteServerFailure value)  server,required TResult Function( QuoteUnknownFailure value)  unknown,}){
final _that = this;
switch (_that) {
case QuoteNetworkFailure():
return network(_that);case QuoteRateLimitedFailure():
return rateLimited(_that);case QuoteValidationFailure():
return validation(_that);case QuotePhoneRequiredForConsentFailure():
return phoneRequiredForConsent(_that);case QuoteNotAcceptableFailure():
return notAcceptable(_that);case QuoteForbiddenFailure():
return forbidden(_that);case QuoteConflictFailure():
return conflict(_that);case QuoteNotFoundFailure():
return notFound(_that);case QuoteServerFailure():
return server(_that);case QuoteUnknownFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( QuoteNetworkFailure value)?  network,TResult? Function( QuoteRateLimitedFailure value)?  rateLimited,TResult? Function( QuoteValidationFailure value)?  validation,TResult? Function( QuotePhoneRequiredForConsentFailure value)?  phoneRequiredForConsent,TResult? Function( QuoteNotAcceptableFailure value)?  notAcceptable,TResult? Function( QuoteForbiddenFailure value)?  forbidden,TResult? Function( QuoteConflictFailure value)?  conflict,TResult? Function( QuoteNotFoundFailure value)?  notFound,TResult? Function( QuoteServerFailure value)?  server,TResult? Function( QuoteUnknownFailure value)?  unknown,}){
final _that = this;
switch (_that) {
case QuoteNetworkFailure() when network != null:
return network(_that);case QuoteRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case QuoteValidationFailure() when validation != null:
return validation(_that);case QuotePhoneRequiredForConsentFailure() when phoneRequiredForConsent != null:
return phoneRequiredForConsent(_that);case QuoteNotAcceptableFailure() when notAcceptable != null:
return notAcceptable(_that);case QuoteForbiddenFailure() when forbidden != null:
return forbidden(_that);case QuoteConflictFailure() when conflict != null:
return conflict(_that);case QuoteNotFoundFailure() when notFound != null:
return notFound(_that);case QuoteServerFailure() when server != null:
return server(_that);case QuoteUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  network,TResult Function( Duration retryAfter)?  rateLimited,TResult Function( Map<String, String> fieldErrors)?  validation,TResult Function()?  phoneRequiredForConsent,TResult Function()?  notAcceptable,TResult Function()?  forbidden,TResult Function()?  conflict,TResult Function()?  notFound,TResult Function()?  server,TResult Function()?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case QuoteNetworkFailure() when network != null:
return network();case QuoteRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case QuoteValidationFailure() when validation != null:
return validation(_that.fieldErrors);case QuotePhoneRequiredForConsentFailure() when phoneRequiredForConsent != null:
return phoneRequiredForConsent();case QuoteNotAcceptableFailure() when notAcceptable != null:
return notAcceptable();case QuoteForbiddenFailure() when forbidden != null:
return forbidden();case QuoteConflictFailure() when conflict != null:
return conflict();case QuoteNotFoundFailure() when notFound != null:
return notFound();case QuoteServerFailure() when server != null:
return server();case QuoteUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  network,required TResult Function( Duration retryAfter)  rateLimited,required TResult Function( Map<String, String> fieldErrors)  validation,required TResult Function()  phoneRequiredForConsent,required TResult Function()  notAcceptable,required TResult Function()  forbidden,required TResult Function()  conflict,required TResult Function()  notFound,required TResult Function()  server,required TResult Function()  unknown,}) {final _that = this;
switch (_that) {
case QuoteNetworkFailure():
return network();case QuoteRateLimitedFailure():
return rateLimited(_that.retryAfter);case QuoteValidationFailure():
return validation(_that.fieldErrors);case QuotePhoneRequiredForConsentFailure():
return phoneRequiredForConsent();case QuoteNotAcceptableFailure():
return notAcceptable();case QuoteForbiddenFailure():
return forbidden();case QuoteConflictFailure():
return conflict();case QuoteNotFoundFailure():
return notFound();case QuoteServerFailure():
return server();case QuoteUnknownFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  network,TResult? Function( Duration retryAfter)?  rateLimited,TResult? Function( Map<String, String> fieldErrors)?  validation,TResult? Function()?  phoneRequiredForConsent,TResult? Function()?  notAcceptable,TResult? Function()?  forbidden,TResult? Function()?  conflict,TResult? Function()?  notFound,TResult? Function()?  server,TResult? Function()?  unknown,}) {final _that = this;
switch (_that) {
case QuoteNetworkFailure() when network != null:
return network();case QuoteRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case QuoteValidationFailure() when validation != null:
return validation(_that.fieldErrors);case QuotePhoneRequiredForConsentFailure() when phoneRequiredForConsent != null:
return phoneRequiredForConsent();case QuoteNotAcceptableFailure() when notAcceptable != null:
return notAcceptable();case QuoteForbiddenFailure() when forbidden != null:
return forbidden();case QuoteConflictFailure() when conflict != null:
return conflict();case QuoteNotFoundFailure() when notFound != null:
return notFound();case QuoteServerFailure() when server != null:
return server();case QuoteUnknownFailure() when unknown != null:
return unknown();case _:
  return null;

}
}

}

/// @nodoc


class QuoteNetworkFailure implements QuoteFailure {
  const QuoteNetworkFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteNetworkFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuoteFailure.network()';
}


}




/// @nodoc


class QuoteRateLimitedFailure implements QuoteFailure {
  const QuoteRateLimitedFailure({required this.retryAfter});
  

 final  Duration retryAfter;

/// Create a copy of QuoteFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteRateLimitedFailureCopyWith<QuoteRateLimitedFailure> get copyWith => _$QuoteRateLimitedFailureCopyWithImpl<QuoteRateLimitedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteRateLimitedFailure&&(identical(other.retryAfter, retryAfter) || other.retryAfter == retryAfter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,retryAfter);
}

@override
String toString() {
    return 'QuoteFailure.rateLimited(retryAfter: $retryAfter)';
}


}

/// @nodoc
abstract mixin class $QuoteRateLimitedFailureCopyWith<$Res> implements $QuoteFailureCopyWith<$Res> {
  factory $QuoteRateLimitedFailureCopyWith(QuoteRateLimitedFailure value, $Res Function(QuoteRateLimitedFailure) _then) = _$QuoteRateLimitedFailureCopyWithImpl;
@useResult
$Res call({
 Duration retryAfter
});




}
/// @nodoc
class _$QuoteRateLimitedFailureCopyWithImpl<$Res>
    implements $QuoteRateLimitedFailureCopyWith<$Res> {
  _$QuoteRateLimitedFailureCopyWithImpl(this._self, this._then);

  final QuoteRateLimitedFailure _self;
  final $Res Function(QuoteRateLimitedFailure) _then;

/// Create a copy of QuoteFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? retryAfter = null,}) {
  return _then(QuoteRateLimitedFailure(
retryAfter: null == retryAfter ? _self.retryAfter : retryAfter // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc


class QuoteValidationFailure implements QuoteFailure {
  const QuoteValidationFailure({required  Map<String, String> fieldErrors}): _fieldErrors = fieldErrors;
  

 final  Map<String, String> _fieldErrors;
 Map<String, String> get fieldErrors {
  if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldErrors);
}


/// Create a copy of QuoteFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteValidationFailureCopyWith<QuoteValidationFailure> get copyWith => _$QuoteValidationFailureCopyWithImpl<QuoteValidationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteValidationFailure&&const DeepCollectionEquality().equals(other.fieldErrors, _fieldErrors));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_fieldErrors));
}

@override
String toString() {
    return 'QuoteFailure.validation(fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class $QuoteValidationFailureCopyWith<$Res> implements $QuoteFailureCopyWith<$Res> {
  factory $QuoteValidationFailureCopyWith(QuoteValidationFailure value, $Res Function(QuoteValidationFailure) _then) = _$QuoteValidationFailureCopyWithImpl;
@useResult
$Res call({
 Map<String, String> fieldErrors
});




}
/// @nodoc
class _$QuoteValidationFailureCopyWithImpl<$Res>
    implements $QuoteValidationFailureCopyWith<$Res> {
  _$QuoteValidationFailureCopyWithImpl(this._self, this._then);

  final QuoteValidationFailure _self;
  final $Res Function(QuoteValidationFailure) _then;

/// Create a copy of QuoteFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? fieldErrors = null,}) {
  return _then(QuoteValidationFailure(
fieldErrors: null == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

/// @nodoc


class QuotePhoneRequiredForConsentFailure implements QuoteFailure {
  const QuotePhoneRequiredForConsentFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuotePhoneRequiredForConsentFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuoteFailure.phoneRequiredForConsent()';
}


}




/// @nodoc


class QuoteNotAcceptableFailure implements QuoteFailure {
  const QuoteNotAcceptableFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteNotAcceptableFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuoteFailure.notAcceptable()';
}


}




/// @nodoc


class QuoteForbiddenFailure implements QuoteFailure {
  const QuoteForbiddenFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteForbiddenFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuoteFailure.forbidden()';
}


}




/// @nodoc


class QuoteConflictFailure implements QuoteFailure {
  const QuoteConflictFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteConflictFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuoteFailure.conflict()';
}


}




/// @nodoc


class QuoteNotFoundFailure implements QuoteFailure {
  const QuoteNotFoundFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteNotFoundFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuoteFailure.notFound()';
}


}




/// @nodoc


class QuoteServerFailure implements QuoteFailure {
  const QuoteServerFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteServerFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuoteFailure.server()';
}


}




/// @nodoc


class QuoteUnknownFailure implements QuoteFailure {
  const QuoteUnknownFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteUnknownFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuoteFailure.unknown()';
}


}




// dart format on
