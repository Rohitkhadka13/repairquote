// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_quote_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShopQuoteDetailState {

 ShopQuoteDetailStatus get status; ShopQuote? get quote; List<QuoteHistoryEntry> get history; QuoteFailure? get failure; QuoteFailure? get actionFailure; bool get isWithdrawing;
/// Create a copy of ShopQuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopQuoteDetailStateCopyWith<ShopQuoteDetailState> get copyWith => _$ShopQuoteDetailStateCopyWithImpl<ShopQuoteDetailState>(this as ShopQuoteDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShopQuoteDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopQuoteDetailState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.quote, _this.quote) || other.quote == _this.quote)&&const DeepCollectionEquality().equals(other.history, _this.history)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.actionFailure, _this.actionFailure) || other.actionFailure == _this.actionFailure)&&(identical(other.isWithdrawing, _this.isWithdrawing) || other.isWithdrawing == _this.isWithdrawing));
}


@override
int get hashCode {
  final _this = this as ShopQuoteDetailState;
  return Object.hash(runtimeType,_this.status,_this.quote,const DeepCollectionEquality().hash(_this.history),_this.failure,_this.actionFailure,_this.isWithdrawing);
}

@override
String toString() {
  final _this = this as ShopQuoteDetailState;
  return 'ShopQuoteDetailState(status: ${_this.status}, quote: ${_this.quote}, history: ${_this.history}, failure: ${_this.failure}, actionFailure: ${_this.actionFailure}, isWithdrawing: ${_this.isWithdrawing})';
}


}

/// @nodoc
abstract mixin class $ShopQuoteDetailStateCopyWith<$Res>  {
  factory $ShopQuoteDetailStateCopyWith(ShopQuoteDetailState value, $Res Function(ShopQuoteDetailState) _then) = _$ShopQuoteDetailStateCopyWithImpl;
@useResult
$Res call({
 ShopQuoteDetailStatus status, ShopQuote? quote, List<QuoteHistoryEntry> history, QuoteFailure? failure, QuoteFailure? actionFailure, bool isWithdrawing
});


$QuoteFailureCopyWith<$Res>? get failure;$QuoteFailureCopyWith<$Res>? get actionFailure;

}
/// @nodoc
class _$ShopQuoteDetailStateCopyWithImpl<$Res>
    implements $ShopQuoteDetailStateCopyWith<$Res> {
  _$ShopQuoteDetailStateCopyWithImpl(this._self, this._then);

  final ShopQuoteDetailState _self;
  final $Res Function(ShopQuoteDetailState) _then;

/// Create a copy of ShopQuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? quote = freezed,Object? history = null,Object? failure = freezed,Object? actionFailure = freezed,Object? isWithdrawing = null,}) {
  return _then(ShopQuoteDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopQuoteDetailStatus,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as ShopQuote?,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<QuoteHistoryEntry>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,isWithdrawing: null == isWithdrawing ? _self.isWithdrawing : isWithdrawing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ShopQuoteDetailState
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
}/// Create a copy of ShopQuoteDetailState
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


/// Adds pattern-matching-related methods to [ShopQuoteDetailState].
extension ShopQuoteDetailStatePatterns on ShopQuoteDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopQuoteDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopQuoteDetailState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopQuoteDetailState value)  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteDetailState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopQuoteDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteDetailState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ShopQuoteDetailStatus status,  ShopQuote? quote,  List<QuoteHistoryEntry> history,  QuoteFailure? failure,  QuoteFailure? actionFailure,  bool isWithdrawing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopQuoteDetailState() when $default != null:
return $default(_that.status,_that.quote,_that.history,_that.failure,_that.actionFailure,_that.isWithdrawing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ShopQuoteDetailStatus status,  ShopQuote? quote,  List<QuoteHistoryEntry> history,  QuoteFailure? failure,  QuoteFailure? actionFailure,  bool isWithdrawing)  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteDetailState():
return $default(_that.status,_that.quote,_that.history,_that.failure,_that.actionFailure,_that.isWithdrawing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ShopQuoteDetailStatus status,  ShopQuote? quote,  List<QuoteHistoryEntry> history,  QuoteFailure? failure,  QuoteFailure? actionFailure,  bool isWithdrawing)?  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteDetailState() when $default != null:
return $default(_that.status,_that.quote,_that.history,_that.failure,_that.actionFailure,_that.isWithdrawing);case _:
  return null;

}
}

}

/// @nodoc


class _ShopQuoteDetailState extends ShopQuoteDetailState {
  const _ShopQuoteDetailState({this.status = ShopQuoteDetailStatus.loading, this.quote,  List<QuoteHistoryEntry> history = const <QuoteHistoryEntry>[], this.failure, this.actionFailure, this.isWithdrawing = false}): _history = history,super._();
  

@override@JsonKey() final  ShopQuoteDetailStatus status;
@override final  ShopQuote? quote;
 final  List<QuoteHistoryEntry> _history;
@override@JsonKey() List<QuoteHistoryEntry> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

@override final  QuoteFailure? failure;
@override final  QuoteFailure? actionFailure;
@override@JsonKey() final  bool isWithdrawing;

/// Create a copy of ShopQuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopQuoteDetailStateCopyWith<_ShopQuoteDetailState> get copyWith => __$ShopQuoteDetailStateCopyWithImpl<_ShopQuoteDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopQuoteDetailState&&(identical(other.status, status) || other.status == status)&&(identical(other.quote, quote) || other.quote == quote)&&const DeepCollectionEquality().equals(other.history, _history)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure)&&(identical(other.isWithdrawing, isWithdrawing) || other.isWithdrawing == isWithdrawing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,quote,const DeepCollectionEquality().hash(_history),failure,actionFailure,isWithdrawing);
}

@override
String toString() {
    return 'ShopQuoteDetailState(status: $status, quote: $quote, history: $history, failure: $failure, actionFailure: $actionFailure, isWithdrawing: $isWithdrawing)';
}


}

/// @nodoc
abstract mixin class _$ShopQuoteDetailStateCopyWith<$Res> implements $ShopQuoteDetailStateCopyWith<$Res> {
  factory _$ShopQuoteDetailStateCopyWith(_ShopQuoteDetailState value, $Res Function(_ShopQuoteDetailState) _then) = __$ShopQuoteDetailStateCopyWithImpl;
@override @useResult
$Res call({
 ShopQuoteDetailStatus status, ShopQuote? quote, List<QuoteHistoryEntry> history, QuoteFailure? failure, QuoteFailure? actionFailure, bool isWithdrawing
});


@override $QuoteFailureCopyWith<$Res>? get failure;@override $QuoteFailureCopyWith<$Res>? get actionFailure;

}
/// @nodoc
class __$ShopQuoteDetailStateCopyWithImpl<$Res>
    implements _$ShopQuoteDetailStateCopyWith<$Res> {
  __$ShopQuoteDetailStateCopyWithImpl(this._self, this._then);

  final _ShopQuoteDetailState _self;
  final $Res Function(_ShopQuoteDetailState) _then;

/// Create a copy of ShopQuoteDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? quote = freezed,Object? history = null,Object? failure = freezed,Object? actionFailure = freezed,Object? isWithdrawing = null,}) {
  return _then(_ShopQuoteDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopQuoteDetailStatus,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as ShopQuote?,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<QuoteHistoryEntry>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,isWithdrawing: null == isWithdrawing ? _self.isWithdrawing : isWithdrawing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ShopQuoteDetailState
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
}/// Create a copy of ShopQuoteDetailState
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
