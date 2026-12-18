// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_inbox_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShopInboxState {

 ShopInboxStatus get status; List<ShopRequest> get requests; int get total; ShopFailure? get failure;
/// Create a copy of ShopInboxState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopInboxStateCopyWith<ShopInboxState> get copyWith => _$ShopInboxStateCopyWithImpl<ShopInboxState>(this as ShopInboxState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShopInboxState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopInboxState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.requests, _this.requests)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ShopInboxState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.requests),_this.total,_this.failure);
}

@override
String toString() {
  final _this = this as ShopInboxState;
  return 'ShopInboxState(status: ${_this.status}, requests: ${_this.requests}, total: ${_this.total}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ShopInboxStateCopyWith<$Res>  {
  factory $ShopInboxStateCopyWith(ShopInboxState value, $Res Function(ShopInboxState) _then) = _$ShopInboxStateCopyWithImpl;
@useResult
$Res call({
 ShopInboxStatus status, List<ShopRequest> requests, int total, ShopFailure? failure
});


$ShopFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ShopInboxStateCopyWithImpl<$Res>
    implements $ShopInboxStateCopyWith<$Res> {
  _$ShopInboxStateCopyWithImpl(this._self, this._then);

  final ShopInboxState _self;
  final $Res Function(ShopInboxState) _then;

/// Create a copy of ShopInboxState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? requests = null,Object? total = null,Object? failure = freezed,}) {
  return _then(ShopInboxState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopInboxStatus,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as List<ShopRequest>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ShopFailure?,
  ));
}
/// Create a copy of ShopInboxState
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


/// Adds pattern-matching-related methods to [ShopInboxState].
extension ShopInboxStatePatterns on ShopInboxState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopInboxState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopInboxState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopInboxState value)  $default,){
final _that = this;
switch (_that) {
case _ShopInboxState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopInboxState value)?  $default,){
final _that = this;
switch (_that) {
case _ShopInboxState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ShopInboxStatus status,  List<ShopRequest> requests,  int total,  ShopFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopInboxState() when $default != null:
return $default(_that.status,_that.requests,_that.total,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ShopInboxStatus status,  List<ShopRequest> requests,  int total,  ShopFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ShopInboxState():
return $default(_that.status,_that.requests,_that.total,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ShopInboxStatus status,  List<ShopRequest> requests,  int total,  ShopFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ShopInboxState() when $default != null:
return $default(_that.status,_that.requests,_that.total,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ShopInboxState extends ShopInboxState {
  const _ShopInboxState({this.status = ShopInboxStatus.initial,  List<ShopRequest> requests = const <ShopRequest>[], this.total = 0, this.failure}): _requests = requests,super._();
  

@override@JsonKey() final  ShopInboxStatus status;
 final  List<ShopRequest> _requests;
@override@JsonKey() List<ShopRequest> get requests {
  if (_requests is EqualUnmodifiableListView) return _requests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requests);
}

@override@JsonKey() final  int total;
@override final  ShopFailure? failure;

/// Create a copy of ShopInboxState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopInboxStateCopyWith<_ShopInboxState> get copyWith => __$ShopInboxStateCopyWithImpl<_ShopInboxState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopInboxState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.requests, _requests)&&(identical(other.total, total) || other.total == total)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_requests),total,failure);
}

@override
String toString() {
    return 'ShopInboxState(status: $status, requests: $requests, total: $total, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ShopInboxStateCopyWith<$Res> implements $ShopInboxStateCopyWith<$Res> {
  factory _$ShopInboxStateCopyWith(_ShopInboxState value, $Res Function(_ShopInboxState) _then) = __$ShopInboxStateCopyWithImpl;
@override @useResult
$Res call({
 ShopInboxStatus status, List<ShopRequest> requests, int total, ShopFailure? failure
});


@override $ShopFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ShopInboxStateCopyWithImpl<$Res>
    implements _$ShopInboxStateCopyWith<$Res> {
  __$ShopInboxStateCopyWithImpl(this._self, this._then);

  final _ShopInboxState _self;
  final $Res Function(_ShopInboxState) _then;

/// Create a copy of ShopInboxState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? requests = null,Object? total = null,Object? failure = freezed,}) {
  return _then(_ShopInboxState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopInboxStatus,requests: null == requests ? _self._requests : requests // ignore: cast_nullable_to_non_nullable
as List<ShopRequest>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ShopFailure?,
  ));
}

/// Create a copy of ShopInboxState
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
