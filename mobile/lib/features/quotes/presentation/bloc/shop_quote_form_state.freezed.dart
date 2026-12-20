// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_quote_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShopQuoteFormState {

 bool get isSaving; QuoteFailure? get failure;
/// Create a copy of ShopQuoteFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopQuoteFormStateCopyWith<ShopQuoteFormState> get copyWith => _$ShopQuoteFormStateCopyWithImpl<ShopQuoteFormState>(this as ShopQuoteFormState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShopQuoteFormState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopQuoteFormState&&(identical(other.isSaving, _this.isSaving) || other.isSaving == _this.isSaving)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ShopQuoteFormState;
  return Object.hash(runtimeType,_this.isSaving,_this.failure);
}

@override
String toString() {
  final _this = this as ShopQuoteFormState;
  return 'ShopQuoteFormState(isSaving: ${_this.isSaving}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ShopQuoteFormStateCopyWith<$Res>  {
  factory $ShopQuoteFormStateCopyWith(ShopQuoteFormState value, $Res Function(ShopQuoteFormState) _then) = _$ShopQuoteFormStateCopyWithImpl;
@useResult
$Res call({
 bool isSaving, QuoteFailure? failure
});


$QuoteFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ShopQuoteFormStateCopyWithImpl<$Res>
    implements $ShopQuoteFormStateCopyWith<$Res> {
  _$ShopQuoteFormStateCopyWithImpl(this._self, this._then);

  final ShopQuoteFormState _self;
  final $Res Function(ShopQuoteFormState) _then;

/// Create a copy of ShopQuoteFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isSaving = null,Object? failure = freezed,}) {
  return _then(ShopQuoteFormState(
isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,
  ));
}
/// Create a copy of ShopQuoteFormState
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


/// Adds pattern-matching-related methods to [ShopQuoteFormState].
extension ShopQuoteFormStatePatterns on ShopQuoteFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopQuoteFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopQuoteFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopQuoteFormState value)  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopQuoteFormState value)?  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isSaving,  QuoteFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopQuoteFormState() when $default != null:
return $default(_that.isSaving,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isSaving,  QuoteFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteFormState():
return $default(_that.isSaving,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isSaving,  QuoteFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteFormState() when $default != null:
return $default(_that.isSaving,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ShopQuoteFormState implements ShopQuoteFormState {
  const _ShopQuoteFormState({this.isSaving = false, this.failure});
  

@override@JsonKey() final  bool isSaving;
@override final  QuoteFailure? failure;

/// Create a copy of ShopQuoteFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopQuoteFormStateCopyWith<_ShopQuoteFormState> get copyWith => __$ShopQuoteFormStateCopyWithImpl<_ShopQuoteFormState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopQuoteFormState&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isSaving,failure);
}

@override
String toString() {
    return 'ShopQuoteFormState(isSaving: $isSaving, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ShopQuoteFormStateCopyWith<$Res> implements $ShopQuoteFormStateCopyWith<$Res> {
  factory _$ShopQuoteFormStateCopyWith(_ShopQuoteFormState value, $Res Function(_ShopQuoteFormState) _then) = __$ShopQuoteFormStateCopyWithImpl;
@override @useResult
$Res call({
 bool isSaving, QuoteFailure? failure
});


@override $QuoteFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ShopQuoteFormStateCopyWithImpl<$Res>
    implements _$ShopQuoteFormStateCopyWith<$Res> {
  __$ShopQuoteFormStateCopyWithImpl(this._self, this._then);

  final _ShopQuoteFormState _self;
  final $Res Function(_ShopQuoteFormState) _then;

/// Create a copy of ShopQuoteFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isSaving = null,Object? failure = freezed,}) {
  return _then(_ShopQuoteFormState(
isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as QuoteFailure?,
  ));
}

/// Create a copy of ShopQuoteFormState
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
