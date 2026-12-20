// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quote_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QuoteDetailState {

 QuoteDetailStatus get status; CustomerQuote? get quote; List<QuoteHistoryEntry> get history; PublicBusinessProfile? get business; QuoteFailure? get failure; QuoteFailure? get actionFailure; bool get isAccepting; bool get isDeclining;
/// Create a copy of QuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteDetailStateCopyWith<QuoteDetailState> get copyWith => _$QuoteDetailStateCopyWithImpl<QuoteDetailState>(this as QuoteDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QuoteDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteDetailState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.quote, _this.quote) || other.quote == _this.quote)&&const DeepCollectionEquality().equals(other.history, _this.history)&&(identical(other.business, _this.business) || other.business == _this.business)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.actionFailure, _this.actionFailure) || other.actionFailure == _this.actionFailure)&&(identical(other.isAccepting, _this.isAccepting) || other.isAccepting == _this.isAccepting)&&(identical(other.isDeclining, _this.isDeclining) || other.isDeclining == _this.isDeclining));
}


@override
int get hashCode {
  final _this = this as QuoteDetailState;
  return Object.hash(runtimeType,_this.status,_this.quote,const DeepCollectionEquality().hash(_this.history),_this.business,_this.failure,_this.actionFailure,_this.isAccepting,_this.isDeclining);
}

@override
String toString() {
  final _this = this as QuoteDetailState;
  return 'QuoteDetailState(status: ${_this.status}, quote: ${_this.quote}, history: ${_this.history}, business: ${_this.business}, failure: ${_this.failure}, actionFailure: ${_this.actionFailure}, isAccepting: ${_this.isAccepting}, isDeclining: ${_this.isDeclining})';
}


}

/// @nodoc
abstract mixin class $QuoteDetailStateCopyWith<$Res>  {
  factory $QuoteDetailStateCopyWith(QuoteDetailState value, $Res Function(QuoteDetailState) _then) = _$QuoteDetailStateCopyWithImpl;
@useResult
$Res call({
 QuoteDetailStatus status, CustomerQuote? quote, List<QuoteHistoryEntry> history, PublicBusinessProfile? business, QuoteFailure? failure, QuoteFailure? actionFailure, bool isAccepting, bool isDeclining
});


$QuoteFailureCopyWith<$Res>? get failure;$QuoteFailureCopyWith<$Res>? get actionFailure;

}
/// @nodoc
class _$QuoteDetailStateCopyWithImpl<$Res>
    implements $QuoteDetailStateCopyWith<$Res> {
  _$QuoteDetailStateCopyWithImpl(this._self, this._then);

  final QuoteDetailState _self;
  final $Res Function(QuoteDetailState) _then;

/// Create a copy of QuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? quote = freezed,Object? history = null,Object? business = freezed,Object? failure = freezed,Object? actionFailure = freezed,Object? isAccepting = null,Object? isDeclining = null,}) {
  return _then(QuoteDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as QuoteDetailStatus,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as CustomerQuote?,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<QuoteHistoryEntry>,business: freezed == business ? _self.business : business // ignore: cast_nullable_to_non_nullable
as PublicBusinessProfile?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,isAccepting: null == isAccepting ? _self.isAccepting : isAccepting // ignore: cast_nullable_to_non_nullable
as bool,isDeclining: null == isDeclining ? _self.isDeclining : isDeclining // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of QuoteDetailState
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
}/// Create a copy of QuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteFailureCopyWith<$Res>? get actionFailure {
    if (_self.actionFailure == null) {
    return null;
  }

  return $QuoteFailureCopyWith<$Res>(_self.actionFailure!, (value) {
    return _then(_self.copyWith(actionFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [QuoteDetailState].
extension QuoteDetailStatePatterns on QuoteDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuoteDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuoteDetailState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuoteDetailState value)  $default,){
final _that = this;
switch (_that) {
case _QuoteDetailState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuoteDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _QuoteDetailState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( QuoteDetailStatus status,  CustomerQuote? quote,  List<QuoteHistoryEntry> history,  PublicBusinessProfile? business,  QuoteFailure? failure,  QuoteFailure? actionFailure,  bool isAccepting,  bool isDeclining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuoteDetailState() when $default != null:
return $default(_that.status,_that.quote,_that.history,_that.business,_that.failure,_that.actionFailure,_that.isAccepting,_that.isDeclining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( QuoteDetailStatus status,  CustomerQuote? quote,  List<QuoteHistoryEntry> history,  PublicBusinessProfile? business,  QuoteFailure? failure,  QuoteFailure? actionFailure,  bool isAccepting,  bool isDeclining)  $default,) {final _that = this;
switch (_that) {
case _QuoteDetailState():
return $default(_that.status,_that.quote,_that.history,_that.business,_that.failure,_that.actionFailure,_that.isAccepting,_that.isDeclining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( QuoteDetailStatus status,  CustomerQuote? quote,  List<QuoteHistoryEntry> history,  PublicBusinessProfile? business,  QuoteFailure? failure,  QuoteFailure? actionFailure,  bool isAccepting,  bool isDeclining)?  $default,) {final _that = this;
switch (_that) {
case _QuoteDetailState() when $default != null:
return $default(_that.status,_that.quote,_that.history,_that.business,_that.failure,_that.actionFailure,_that.isAccepting,_that.isDeclining);case _:
  return null;

}
}

}

/// @nodoc


class _QuoteDetailState extends QuoteDetailState {
  const _QuoteDetailState({this.status = QuoteDetailStatus.loading, this.quote,  List<QuoteHistoryEntry> history = const <QuoteHistoryEntry>[], this.business, this.failure, this.actionFailure, this.isAccepting = false, this.isDeclining = false}): _history = history,super._();
  

@override@JsonKey() final  QuoteDetailStatus status;
@override final  CustomerQuote? quote;
 final  List<QuoteHistoryEntry> _history;
@override@JsonKey() List<QuoteHistoryEntry> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

@override final  PublicBusinessProfile? business;
@override final  QuoteFailure? failure;
@override final  QuoteFailure? actionFailure;
@override@JsonKey() final  bool isAccepting;
@override@JsonKey() final  bool isDeclining;

/// Create a copy of QuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteDetailStateCopyWith<_QuoteDetailState> get copyWith => __$QuoteDetailStateCopyWithImpl<_QuoteDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuoteDetailState&&(identical(other.status, status) || other.status == status)&&(identical(other.quote, quote) || other.quote == quote)&&const DeepCollectionEquality().equals(other.history, _history)&&(identical(other.business, business) || other.business == business)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure)&&(identical(other.isAccepting, isAccepting) || other.isAccepting == isAccepting)&&(identical(other.isDeclining, isDeclining) || other.isDeclining == isDeclining));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,quote,const DeepCollectionEquality().hash(_history),business,failure,actionFailure,isAccepting,isDeclining);
}

@override
String toString() {
    return 'QuoteDetailState(status: $status, quote: $quote, history: $history, business: $business, failure: $failure, actionFailure: $actionFailure, isAccepting: $isAccepting, isDeclining: $isDeclining)';
}


}

/// @nodoc
abstract mixin class _$QuoteDetailStateCopyWith<$Res> implements $QuoteDetailStateCopyWith<$Res> {
  factory _$QuoteDetailStateCopyWith(_QuoteDetailState value, $Res Function(_QuoteDetailState) _then) = __$QuoteDetailStateCopyWithImpl;
@override @useResult
$Res call({
 QuoteDetailStatus status, CustomerQuote? quote, List<QuoteHistoryEntry> history, PublicBusinessProfile? business, QuoteFailure? failure, QuoteFailure? actionFailure, bool isAccepting, bool isDeclining
});


@override $QuoteFailureCopyWith<$Res>? get failure;@override $QuoteFailureCopyWith<$Res>? get actionFailure;

}
/// @nodoc
class __$QuoteDetailStateCopyWithImpl<$Res>
    implements _$QuoteDetailStateCopyWith<$Res> {
  __$QuoteDetailStateCopyWithImpl(this._self, this._then);

  final _QuoteDetailState _self;
  final $Res Function(_QuoteDetailState) _then;

/// Create a copy of QuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? quote = freezed,Object? history = null,Object? business = freezed,Object? failure = freezed,Object? actionFailure = freezed,Object? isAccepting = null,Object? isDeclining = null,}) {
  return _then(_QuoteDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as QuoteDetailStatus,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as CustomerQuote?,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<QuoteHistoryEntry>,business: freezed == business ? _self.business : business // ignore: cast_nullable_to_non_nullable
as PublicBusinessProfile?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,isAccepting: null == isAccepting ? _self.isAccepting : isAccepting // ignore: cast_nullable_to_non_nullable
as bool,isDeclining: null == isDeclining ? _self.isDeclining : isDeclining // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of QuoteDetailState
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
}/// Create a copy of QuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteFailureCopyWith<$Res>? get actionFailure {
    if (_self.actionFailure == null) {
    return null;
  }

  return $QuoteFailureCopyWith<$Res>(_self.actionFailure!, (value) {
    return _then(_self.copyWith(actionFailure: value));
  });
}
}

// dart format on
