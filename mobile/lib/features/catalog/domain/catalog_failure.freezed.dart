// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CatalogFailure()';
}


}

/// @nodoc
class $CatalogFailureCopyWith<$Res>  {
$CatalogFailureCopyWith(CatalogFailure _, $Res Function(CatalogFailure) __);
}


/// Adds pattern-matching-related methods to [CatalogFailure].
extension CatalogFailurePatterns on CatalogFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CatalogNetworkFailure value)?  network,TResult Function( CatalogRateLimitedFailure value)?  rateLimited,TResult Function( CatalogServerFailure value)?  server,TResult Function( CatalogUnknownFailure value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CatalogNetworkFailure() when network != null:
return network(_that);case CatalogRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case CatalogServerFailure() when server != null:
return server(_that);case CatalogUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CatalogNetworkFailure value)  network,required TResult Function( CatalogRateLimitedFailure value)  rateLimited,required TResult Function( CatalogServerFailure value)  server,required TResult Function( CatalogUnknownFailure value)  unknown,}){
final _that = this;
switch (_that) {
case CatalogNetworkFailure():
return network(_that);case CatalogRateLimitedFailure():
return rateLimited(_that);case CatalogServerFailure():
return server(_that);case CatalogUnknownFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CatalogNetworkFailure value)?  network,TResult? Function( CatalogRateLimitedFailure value)?  rateLimited,TResult? Function( CatalogServerFailure value)?  server,TResult? Function( CatalogUnknownFailure value)?  unknown,}){
final _that = this;
switch (_that) {
case CatalogNetworkFailure() when network != null:
return network(_that);case CatalogRateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case CatalogServerFailure() when server != null:
return server(_that);case CatalogUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  network,TResult Function( Duration retryAfter)?  rateLimited,TResult Function()?  server,TResult Function()?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CatalogNetworkFailure() when network != null:
return network();case CatalogRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case CatalogServerFailure() when server != null:
return server();case CatalogUnknownFailure() when unknown != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  network,required TResult Function( Duration retryAfter)  rateLimited,required TResult Function()  server,required TResult Function()  unknown,}) {final _that = this;
switch (_that) {
case CatalogNetworkFailure():
return network();case CatalogRateLimitedFailure():
return rateLimited(_that.retryAfter);case CatalogServerFailure():
return server();case CatalogUnknownFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  network,TResult? Function( Duration retryAfter)?  rateLimited,TResult? Function()?  server,TResult? Function()?  unknown,}) {final _that = this;
switch (_that) {
case CatalogNetworkFailure() when network != null:
return network();case CatalogRateLimitedFailure() when rateLimited != null:
return rateLimited(_that.retryAfter);case CatalogServerFailure() when server != null:
return server();case CatalogUnknownFailure() when unknown != null:
return unknown();case _:
  return null;

}
}

}

/// @nodoc


class CatalogNetworkFailure implements CatalogFailure {
  const CatalogNetworkFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogNetworkFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CatalogFailure.network()';
}


}




/// @nodoc


class CatalogRateLimitedFailure implements CatalogFailure {
  const CatalogRateLimitedFailure({required this.retryAfter});
  

 final  Duration retryAfter;

/// Create a copy of CatalogFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogRateLimitedFailureCopyWith<CatalogRateLimitedFailure> get copyWith => _$CatalogRateLimitedFailureCopyWithImpl<CatalogRateLimitedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogRateLimitedFailure&&(identical(other.retryAfter, retryAfter) || other.retryAfter == retryAfter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,retryAfter);
}

@override
String toString() {
    return 'CatalogFailure.rateLimited(retryAfter: $retryAfter)';
}


}

/// @nodoc
abstract mixin class $CatalogRateLimitedFailureCopyWith<$Res> implements $CatalogFailureCopyWith<$Res> {
  factory $CatalogRateLimitedFailureCopyWith(CatalogRateLimitedFailure value, $Res Function(CatalogRateLimitedFailure) _then) = _$CatalogRateLimitedFailureCopyWithImpl;
@useResult
$Res call({
 Duration retryAfter
});




}
/// @nodoc
class _$CatalogRateLimitedFailureCopyWithImpl<$Res>
    implements $CatalogRateLimitedFailureCopyWith<$Res> {
  _$CatalogRateLimitedFailureCopyWithImpl(this._self, this._then);

  final CatalogRateLimitedFailure _self;
  final $Res Function(CatalogRateLimitedFailure) _then;

/// Create a copy of CatalogFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? retryAfter = null,}) {
  return _then(CatalogRateLimitedFailure(
retryAfter: null == retryAfter ? _self.retryAfter : retryAfter // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc


class CatalogServerFailure implements CatalogFailure {
  const CatalogServerFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogServerFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CatalogFailure.server()';
}


}




/// @nodoc


class CatalogUnknownFailure implements CatalogFailure {
  const CatalogUnknownFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogUnknownFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CatalogFailure.unknown()';
}


}




// dart format on
