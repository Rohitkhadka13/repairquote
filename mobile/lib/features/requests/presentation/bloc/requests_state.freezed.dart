// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'requests_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestsState {

 RequestsStatus get status; List<RepairRequest> get requests; RequestFailure? get failure;
/// Create a copy of RequestsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestsStateCopyWith<RequestsState> get copyWith => _$RequestsStateCopyWithImpl<RequestsState>(this as RequestsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestsState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.requests, _this.requests)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as RequestsState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.requests),_this.failure);
}

@override
String toString() {
  final _this = this as RequestsState;
  return 'RequestsState(status: ${_this.status}, requests: ${_this.requests}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $RequestsStateCopyWith<$Res>  {
  factory $RequestsStateCopyWith(RequestsState value, $Res Function(RequestsState) _then) = _$RequestsStateCopyWithImpl;
@useResult
$Res call({
 RequestsStatus status, List<RepairRequest> requests, RequestFailure? failure
});


$RequestFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$RequestsStateCopyWithImpl<$Res>
    implements $RequestsStateCopyWith<$Res> {
  _$RequestsStateCopyWithImpl(this._self, this._then);

  final RequestsState _self;
  final $Res Function(RequestsState) _then;

/// Create a copy of RequestsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? requests = null,Object? failure = freezed,}) {
  return _then(RequestsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestsStatus,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as List<RepairRequest>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as RequestFailure?,
  ));
}
/// Create a copy of RequestsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $RequestFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [RequestsState].
extension RequestsStatePatterns on RequestsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestsState value)  $default,){
final _that = this;
switch (_that) {
case _RequestsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestsState value)?  $default,){
final _that = this;
switch (_that) {
case _RequestsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestsStatus status,  List<RepairRequest> requests,  RequestFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestsState() when $default != null:
return $default(_that.status,_that.requests,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestsStatus status,  List<RepairRequest> requests,  RequestFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _RequestsState():
return $default(_that.status,_that.requests,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestsStatus status,  List<RepairRequest> requests,  RequestFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _RequestsState() when $default != null:
return $default(_that.status,_that.requests,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _RequestsState extends RequestsState {
  const _RequestsState({this.status = RequestsStatus.initial,  List<RepairRequest> requests = const <RepairRequest>[], this.failure}): _requests = requests,super._();
  

@override@JsonKey() final  RequestsStatus status;
 final  List<RepairRequest> _requests;
@override@JsonKey() List<RepairRequest> get requests {
  if (_requests is EqualUnmodifiableListView) return _requests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requests);
}

@override final  RequestFailure? failure;

/// Create a copy of RequestsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestsStateCopyWith<_RequestsState> get copyWith => __$RequestsStateCopyWithImpl<_RequestsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestsState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.requests, _requests)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_requests),failure);
}

@override
String toString() {
    return 'RequestsState(status: $status, requests: $requests, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$RequestsStateCopyWith<$Res> implements $RequestsStateCopyWith<$Res> {
  factory _$RequestsStateCopyWith(_RequestsState value, $Res Function(_RequestsState) _then) = __$RequestsStateCopyWithImpl;
@override @useResult
$Res call({
 RequestsStatus status, List<RepairRequest> requests, RequestFailure? failure
});


@override $RequestFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$RequestsStateCopyWithImpl<$Res>
    implements _$RequestsStateCopyWith<$Res> {
  __$RequestsStateCopyWithImpl(this._self, this._then);

  final _RequestsState _self;
  final $Res Function(_RequestsState) _then;

/// Create a copy of RequestsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? requests = null,Object? failure = freezed,}) {
  return _then(_RequestsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestsStatus,requests: null == requests ? _self._requests : requests // ignore: cast_nullable_to_non_nullable
as List<RepairRequest>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as RequestFailure?,
  ));
}

/// Create a copy of RequestsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $RequestFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
