// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_quotes_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestQuotesState {

 RequestQuotesStatus get status; List<CustomerQuote> get quotes; QuoteSort get sort; QuoteFailure? get failure;
/// Create a copy of RequestQuotesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestQuotesStateCopyWith<RequestQuotesState> get copyWith => _$RequestQuotesStateCopyWithImpl<RequestQuotesState>(this as RequestQuotesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestQuotesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestQuotesState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.quotes, _this.quotes)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as RequestQuotesState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.quotes),_this.sort,_this.failure);
}

@override
String toString() {
  final _this = this as RequestQuotesState;
  return 'RequestQuotesState(status: ${_this.status}, quotes: ${_this.quotes}, sort: ${_this.sort}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $RequestQuotesStateCopyWith<$Res>  {
  factory $RequestQuotesStateCopyWith(RequestQuotesState value, $Res Function(RequestQuotesState) _then) = _$RequestQuotesStateCopyWithImpl;
@useResult
$Res call({
 RequestQuotesStatus status, List<CustomerQuote> quotes, QuoteSort sort, QuoteFailure? failure
});


$QuoteFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$RequestQuotesStateCopyWithImpl<$Res>
    implements $RequestQuotesStateCopyWith<$Res> {
  _$RequestQuotesStateCopyWithImpl(this._self, this._then);

  final RequestQuotesState _self;
  final $Res Function(RequestQuotesState) _then;

/// Create a copy of RequestQuotesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? quotes = null,Object? sort = null,Object? failure = freezed,}) {
  return _then(RequestQuotesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestQuotesStatus,quotes: null == quotes ? _self.quotes : quotes // ignore: cast_nullable_to_non_nullable
as List<CustomerQuote>,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as QuoteSort,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,
  ));
}
/// Create a copy of RequestQuotesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $QuoteFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [RequestQuotesState].
extension RequestQuotesStatePatterns on RequestQuotesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestQuotesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestQuotesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestQuotesState value)  $default,){
final _that = this;
switch (_that) {
case _RequestQuotesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestQuotesState value)?  $default,){
final _that = this;
switch (_that) {
case _RequestQuotesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestQuotesStatus status,  List<CustomerQuote> quotes,  QuoteSort sort,  QuoteFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestQuotesState() when $default != null:
return $default(_that.status,_that.quotes,_that.sort,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestQuotesStatus status,  List<CustomerQuote> quotes,  QuoteSort sort,  QuoteFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _RequestQuotesState():
return $default(_that.status,_that.quotes,_that.sort,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestQuotesStatus status,  List<CustomerQuote> quotes,  QuoteSort sort,  QuoteFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _RequestQuotesState() when $default != null:
return $default(_that.status,_that.quotes,_that.sort,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _RequestQuotesState extends RequestQuotesState {
  const _RequestQuotesState({this.status = RequestQuotesStatus.initial,  List<CustomerQuote> quotes = const <CustomerQuote>[], this.sort = QuoteSort.newest, this.failure}): _quotes = quotes,super._();
  

@override@JsonKey() final  RequestQuotesStatus status;
 final  List<CustomerQuote> _quotes;
@override@JsonKey() List<CustomerQuote> get quotes {
  if (_quotes is EqualUnmodifiableListView) return _quotes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_quotes);
}

@override@JsonKey() final  QuoteSort sort;
@override final  QuoteFailure? failure;

/// Create a copy of RequestQuotesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestQuotesStateCopyWith<_RequestQuotesState> get copyWith => __$RequestQuotesStateCopyWithImpl<_RequestQuotesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestQuotesState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.quotes, _quotes)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_quotes),sort,failure);
}

@override
String toString() {
    return 'RequestQuotesState(status: $status, quotes: $quotes, sort: $sort, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$RequestQuotesStateCopyWith<$Res> implements $RequestQuotesStateCopyWith<$Res> {
  factory _$RequestQuotesStateCopyWith(_RequestQuotesState value, $Res Function(_RequestQuotesState) _then) = __$RequestQuotesStateCopyWithImpl;
@override @useResult
$Res call({
 RequestQuotesStatus status, List<CustomerQuote> quotes, QuoteSort sort, QuoteFailure? failure
});


@override $QuoteFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$RequestQuotesStateCopyWithImpl<$Res>
    implements _$RequestQuotesStateCopyWith<$Res> {
  __$RequestQuotesStateCopyWithImpl(this._self, this._then);

  final _RequestQuotesState _self;
  final $Res Function(_RequestQuotesState) _then;

/// Create a copy of RequestQuotesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? quotes = null,Object? sort = null,Object? failure = freezed,}) {
  return _then(_RequestQuotesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestQuotesStatus,quotes: null == quotes ? _self._quotes : quotes // ignore: cast_nullable_to_non_nullable
as List<CustomerQuote>,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as QuoteSort,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,
  ));
}

/// Create a copy of RequestQuotesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $QuoteFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
