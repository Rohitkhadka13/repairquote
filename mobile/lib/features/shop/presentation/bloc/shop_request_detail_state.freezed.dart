// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_request_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShopRequestDetailState {

 ShopRequestDetailStatus get status; ShopRequest? get request; List<ShopQuote> get requestQuotes; ShopFailure? get failure;
/// Create a copy of ShopRequestDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopRequestDetailStateCopyWith<ShopRequestDetailState> get copyWith => _$ShopRequestDetailStateCopyWithImpl<ShopRequestDetailState>(this as ShopRequestDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShopRequestDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopRequestDetailState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.request, _this.request) || other.request == _this.request)&&const DeepCollectionEquality().equals(other.requestQuotes, _this.requestQuotes)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ShopRequestDetailState;
  return Object.hash(runtimeType,_this.status,_this.request,const DeepCollectionEquality().hash(_this.requestQuotes),_this.failure);
}

@override
String toString() {
  final _this = this as ShopRequestDetailState;
  return 'ShopRequestDetailState(status: ${_this.status}, request: ${_this.request}, requestQuotes: ${_this.requestQuotes}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ShopRequestDetailStateCopyWith<$Res>  {
  factory $ShopRequestDetailStateCopyWith(ShopRequestDetailState value, $Res Function(ShopRequestDetailState) _then) = _$ShopRequestDetailStateCopyWithImpl;
@useResult
$Res call({
 ShopRequestDetailStatus status, ShopRequest? request, List<ShopQuote> requestQuotes, ShopFailure? failure
});


$ShopFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ShopRequestDetailStateCopyWithImpl<$Res>
    implements $ShopRequestDetailStateCopyWith<$Res> {
  _$ShopRequestDetailStateCopyWithImpl(this._self, this._then);

  final ShopRequestDetailState _self;
  final $Res Function(ShopRequestDetailState) _then;

/// Create a copy of ShopRequestDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? request = freezed,Object? requestQuotes = null,Object? failure = freezed,}) {
  return _then(ShopRequestDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopRequestDetailStatus,request: freezed == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as ShopRequest?,requestQuotes: null == requestQuotes ? _self.requestQuotes : requestQuotes // ignore: cast_nullable_to_non_nullable
as List<ShopQuote>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ShopFailure?,
  ));
}
/// Create a copy of ShopRequestDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $ShopFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShopRequestDetailState].
extension ShopRequestDetailStatePatterns on ShopRequestDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopRequestDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopRequestDetailState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopRequestDetailState value)  $default,){
final _that = this;
switch (_that) {
case _ShopRequestDetailState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopRequestDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _ShopRequestDetailState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ShopRequestDetailStatus status,  ShopRequest? request,  List<ShopQuote> requestQuotes,  ShopFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopRequestDetailState() when $default != null:
return $default(_that.status,_that.request,_that.requestQuotes,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ShopRequestDetailStatus status,  ShopRequest? request,  List<ShopQuote> requestQuotes,  ShopFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ShopRequestDetailState():
return $default(_that.status,_that.request,_that.requestQuotes,_that.failure);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ShopRequestDetailStatus status,  ShopRequest? request,  List<ShopQuote> requestQuotes,  ShopFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ShopRequestDetailState() when $default != null:
return $default(_that.status,_that.request,_that.requestQuotes,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ShopRequestDetailState extends ShopRequestDetailState {
  const _ShopRequestDetailState({this.status = ShopRequestDetailStatus.loading, this.request,  List<ShopQuote> requestQuotes = const <ShopQuote>[], this.failure}): _requestQuotes = requestQuotes,super._();
  

@override@JsonKey() final  ShopRequestDetailStatus status;
@override final  ShopRequest? request;
 final  List<ShopQuote> _requestQuotes;
@override@JsonKey() List<ShopQuote> get requestQuotes {
  if (_requestQuotes is EqualUnmodifiableListView) return _requestQuotes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requestQuotes);
}

@override final  ShopFailure? failure;

/// Create a copy of ShopRequestDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopRequestDetailStateCopyWith<_ShopRequestDetailState> get copyWith => __$ShopRequestDetailStateCopyWithImpl<_ShopRequestDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopRequestDetailState&&(identical(other.status, status) || other.status == status)&&(identical(other.request, request) || other.request == request)&&const DeepCollectionEquality().equals(other.requestQuotes, _requestQuotes)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,request,const DeepCollectionEquality().hash(_requestQuotes),failure);
}

@override
String toString() {
    return 'ShopRequestDetailState(status: $status, request: $request, requestQuotes: $requestQuotes, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ShopRequestDetailStateCopyWith<$Res> implements $ShopRequestDetailStateCopyWith<$Res> {
  factory _$ShopRequestDetailStateCopyWith(_ShopRequestDetailState value, $Res Function(_ShopRequestDetailState) _then) = __$ShopRequestDetailStateCopyWithImpl;
@override @useResult
$Res call({
 ShopRequestDetailStatus status, ShopRequest? request, List<ShopQuote> requestQuotes, ShopFailure? failure
});


@override $ShopFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ShopRequestDetailStateCopyWithImpl<$Res>
    implements _$ShopRequestDetailStateCopyWith<$Res> {
  __$ShopRequestDetailStateCopyWithImpl(this._self, this._then);

  final _ShopRequestDetailState _self;
  final $Res Function(_ShopRequestDetailState) _then;

/// Create a copy of ShopRequestDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? request = freezed,Object? requestQuotes = null,Object? failure = freezed,}) {
  return _then(_ShopRequestDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopRequestDetailStatus,request: freezed == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as ShopRequest?,requestQuotes: null == requestQuotes ? _self._requestQuotes : requestQuotes // ignore: cast_nullable_to_non_nullable
as List<ShopQuote>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ShopFailure?,
  ));
}

/// Create a copy of ShopRequestDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $ShopFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
