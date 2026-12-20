// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_quotes_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShopQuotesState {

 ShopQuotesStatus get status; List<ShopQuote> get quotes; int get total; QuoteFailure? get failure;
/// Create a copy of ShopQuotesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopQuotesStateCopyWith<ShopQuotesState> get copyWith => _$ShopQuotesStateCopyWithImpl<ShopQuotesState>(this as ShopQuotesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShopQuotesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopQuotesState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.quotes, _this.quotes)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ShopQuotesState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.quotes),_this.total,_this.failure);
}

@override
String toString() {
  final _this = this as ShopQuotesState;
  return 'ShopQuotesState(status: ${_this.status}, quotes: ${_this.quotes}, total: ${_this.total}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ShopQuotesStateCopyWith<$Res>  {
  factory $ShopQuotesStateCopyWith(ShopQuotesState value, $Res Function(ShopQuotesState) _then) = _$ShopQuotesStateCopyWithImpl;
@useResult
$Res call({
 ShopQuotesStatus status, List<ShopQuote> quotes, int total, QuoteFailure? failure
});


$QuoteFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ShopQuotesStateCopyWithImpl<$Res>
    implements $ShopQuotesStateCopyWith<$Res> {
  _$ShopQuotesStateCopyWithImpl(this._self, this._then);

  final ShopQuotesState _self;
  final $Res Function(ShopQuotesState) _then;

/// Create a copy of ShopQuotesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? quotes = null,Object? total = null,Object? failure = freezed,}) {
  return _then(ShopQuotesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopQuotesStatus,quotes: null == quotes ? _self.quotes : quotes // ignore: cast_nullable_to_non_nullable
as List<ShopQuote>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,
  ));
}
/// Create a copy of ShopQuotesState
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


/// Adds pattern-matching-related methods to [ShopQuotesState].
extension ShopQuotesStatePatterns on ShopQuotesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopQuotesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopQuotesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopQuotesState value)  $default,){
final _that = this;
switch (_that) {
case _ShopQuotesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopQuotesState value)?  $default,){
final _that = this;
switch (_that) {
case _ShopQuotesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ShopQuotesStatus status,  List<ShopQuote> quotes,  int total,  QuoteFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopQuotesState() when $default != null:
return $default(_that.status,_that.quotes,_that.total,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ShopQuotesStatus status,  List<ShopQuote> quotes,  int total,  QuoteFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ShopQuotesState():
return $default(_that.status,_that.quotes,_that.total,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ShopQuotesStatus status,  List<ShopQuote> quotes,  int total,  QuoteFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ShopQuotesState() when $default != null:
return $default(_that.status,_that.quotes,_that.total,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ShopQuotesState extends ShopQuotesState {
  const _ShopQuotesState({this.status = ShopQuotesStatus.initial,  List<ShopQuote> quotes = const <ShopQuote>[], this.total = 0, this.failure}): _quotes = quotes,super._();
  

@override@JsonKey() final  ShopQuotesStatus status;
 final  List<ShopQuote> _quotes;
@override@JsonKey() List<ShopQuote> get quotes {
  if (_quotes is EqualUnmodifiableListView) return _quotes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_quotes);
}

@override@JsonKey() final  int total;
@override final  QuoteFailure? failure;

/// Create a copy of ShopQuotesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopQuotesStateCopyWith<_ShopQuotesState> get copyWith => __$ShopQuotesStateCopyWithImpl<_ShopQuotesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopQuotesState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.quotes, _quotes)&&(identical(other.total, total) || other.total == total)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_quotes),total,failure);
}

@override
String toString() {
    return 'ShopQuotesState(status: $status, quotes: $quotes, total: $total, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ShopQuotesStateCopyWith<$Res> implements $ShopQuotesStateCopyWith<$Res> {
  factory _$ShopQuotesStateCopyWith(_ShopQuotesState value, $Res Function(_ShopQuotesState) _then) = __$ShopQuotesStateCopyWithImpl;
@override @useResult
$Res call({
 ShopQuotesStatus status, List<ShopQuote> quotes, int total, QuoteFailure? failure
});


@override $QuoteFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ShopQuotesStateCopyWithImpl<$Res>
    implements _$ShopQuotesStateCopyWith<$Res> {
  __$ShopQuotesStateCopyWithImpl(this._self, this._then);

  final _ShopQuotesState _self;
  final $Res Function(_ShopQuotesState) _then;

/// Create a copy of ShopQuotesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? quotes = null,Object? total = null,Object? failure = freezed,}) {
  return _then(_ShopQuotesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopQuotesStatus,quotes: null == quotes ? _self._quotes : quotes // ignore: cast_nullable_to_non_nullable
as List<ShopQuote>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,
  ));
}

/// Create a copy of ShopQuotesState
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
