// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestDetailState {

 RequestDetailStatus get status; RepairRequest? get request; RequestFailure? get failure; bool get isCancelling;
/// Create a copy of RequestDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestDetailStateCopyWith<RequestDetailState> get copyWith => _$RequestDetailStateCopyWithImpl<RequestDetailState>(this as RequestDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestDetailState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.isCancelling, _this.isCancelling) || other.isCancelling == _this.isCancelling));
}


@override
int get hashCode {
  final _this = this as RequestDetailState;
  return Object.hash(runtimeType,_this.status,_this.request,_this.failure,_this.isCancelling);
}

@override
String toString() {
  final _this = this as RequestDetailState;
  return 'RequestDetailState(status: ${_this.status}, request: ${_this.request}, failure: ${_this.failure}, isCancelling: ${_this.isCancelling})';
}


}

/// @nodoc
abstract mixin class $RequestDetailStateCopyWith<$Res>  {
  factory $RequestDetailStateCopyWith(RequestDetailState value, $Res Function(RequestDetailState) _then) = _$RequestDetailStateCopyWithImpl;
@useResult
$Res call({
 RequestDetailStatus status, RepairRequest? request, RequestFailure? failure, bool isCancelling
});


$RequestFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$RequestDetailStateCopyWithImpl<$Res>
    implements $RequestDetailStateCopyWith<$Res> {
  _$RequestDetailStateCopyWithImpl(this._self, this._then);

  final RequestDetailState _self;
  final $Res Function(RequestDetailState) _then;

/// Create a copy of RequestDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? request = freezed,Object? failure = freezed,Object? isCancelling = null,}) {
  return _then(RequestDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestDetailStatus,request: freezed == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as RepairRequest?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as RequestFailure?,isCancelling: null == isCancelling ? _self.isCancelling : isCancelling // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of RequestDetailState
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


/// Adds pattern-matching-related methods to [RequestDetailState].
extension RequestDetailStatePatterns on RequestDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestDetailState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestDetailState value)  $default,){
final _that = this;
switch (_that) {
case _RequestDetailState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _RequestDetailState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestDetailStatus status,  RepairRequest? request,  RequestFailure? failure,  bool isCancelling)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestDetailState() when $default != null:
return $default(_that.status,_that.request,_that.failure,_that.isCancelling);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestDetailStatus status,  RepairRequest? request,  RequestFailure? failure,  bool isCancelling)  $default,) {final _that = this;
switch (_that) {
case _RequestDetailState():
return $default(_that.status,_that.request,_that.failure,_that.isCancelling);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestDetailStatus status,  RepairRequest? request,  RequestFailure? failure,  bool isCancelling)?  $default,) {final _that = this;
switch (_that) {
case _RequestDetailState() when $default != null:
return $default(_that.status,_that.request,_that.failure,_that.isCancelling);case _:
  return null;

}
}

}

/// @nodoc


class _RequestDetailState extends RequestDetailState {
  const _RequestDetailState({this.status = RequestDetailStatus.loading, this.request, this.failure, this.isCancelling = false}): super._();
  

@override@JsonKey() final  RequestDetailStatus status;
@override final  RepairRequest? request;
@override final  RequestFailure? failure;
@override@JsonKey() final  bool isCancelling;

/// Create a copy of RequestDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestDetailStateCopyWith<_RequestDetailState> get copyWith => __$RequestDetailStateCopyWithImpl<_RequestDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestDetailState&&(identical(other.status, status) || other.status == status)&&(identical(other.request, request) || other.request == request)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.isCancelling, isCancelling) || other.isCancelling == isCancelling));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,request,failure,isCancelling);
}

@override
String toString() {
    return 'RequestDetailState(status: $status, request: $request, failure: $failure, isCancelling: $isCancelling)';
}


}

/// @nodoc
abstract mixin class _$RequestDetailStateCopyWith<$Res> implements $RequestDetailStateCopyWith<$Res> {
  factory _$RequestDetailStateCopyWith(_RequestDetailState value, $Res Function(_RequestDetailState) _then) = __$RequestDetailStateCopyWithImpl;
@override @useResult
$Res call({
 RequestDetailStatus status, RepairRequest? request, RequestFailure? failure, bool isCancelling
});


@override $RequestFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$RequestDetailStateCopyWithImpl<$Res>
    implements _$RequestDetailStateCopyWith<$Res> {
  __$RequestDetailStateCopyWithImpl(this._self, this._then);

  final _RequestDetailState _self;
  final $Res Function(_RequestDetailState) _then;

/// Create a copy of RequestDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? request = freezed,Object? failure = freezed,Object? isCancelling = null,}) {
  return _then(_RequestDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestDetailStatus,request: freezed == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as RepairRequest?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as RequestFailure?,isCancelling: null == isCancelling ? _self.isCancelling : isCancelling // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RequestDetailState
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
