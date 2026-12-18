// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShopFormState {

 ShopFormCatalogStatus get status; List<RepairCategory> get categories; List<District> get districts; List<Area> get areas; String? get primaryDistrictId; String? get primaryAreaId; List<String> get serviceAreaIds; List<String> get repairCategoryIds; CatalogFailure? get failure;
/// Create a copy of ShopFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopFormStateCopyWith<ShopFormState> get copyWith => _$ShopFormStateCopyWithImpl<ShopFormState>(this as ShopFormState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShopFormState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopFormState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&const DeepCollectionEquality().equals(other.districts, _this.districts)&&const DeepCollectionEquality().equals(other.areas, _this.areas)&&(identical(other.primaryDistrictId, _this.primaryDistrictId) || other.primaryDistrictId == _this.primaryDistrictId)&&(identical(other.primaryAreaId, _this.primaryAreaId) || other.primaryAreaId == _this.primaryAreaId)&&const DeepCollectionEquality().equals(other.serviceAreaIds, _this.serviceAreaIds)&&const DeepCollectionEquality().equals(other.repairCategoryIds, _this.repairCategoryIds)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ShopFormState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.categories),const DeepCollectionEquality().hash(_this.districts),const DeepCollectionEquality().hash(_this.areas),_this.primaryDistrictId,_this.primaryAreaId,const DeepCollectionEquality().hash(_this.serviceAreaIds),const DeepCollectionEquality().hash(_this.repairCategoryIds),_this.failure);
}

@override
String toString() {
  final _this = this as ShopFormState;
  return 'ShopFormState(status: ${_this.status}, categories: ${_this.categories}, districts: ${_this.districts}, areas: ${_this.areas}, primaryDistrictId: ${_this.primaryDistrictId}, primaryAreaId: ${_this.primaryAreaId}, serviceAreaIds: ${_this.serviceAreaIds}, repairCategoryIds: ${_this.repairCategoryIds}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ShopFormStateCopyWith<$Res>  {
  factory $ShopFormStateCopyWith(ShopFormState value, $Res Function(ShopFormState) _then) = _$ShopFormStateCopyWithImpl;
@useResult
$Res call({
 ShopFormCatalogStatus status, List<RepairCategory> categories, List<District> districts, List<Area> areas, String? primaryDistrictId, String? primaryAreaId, List<String> serviceAreaIds, List<String> repairCategoryIds, CatalogFailure? failure
});


$CatalogFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ShopFormStateCopyWithImpl<$Res>
    implements $ShopFormStateCopyWith<$Res> {
  _$ShopFormStateCopyWithImpl(this._self, this._then);

  final ShopFormState _self;
  final $Res Function(ShopFormState) _then;

/// Create a copy of ShopFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? categories = null,Object? districts = null,Object? areas = null,Object? primaryDistrictId = freezed,Object? primaryAreaId = freezed,Object? serviceAreaIds = null,Object? repairCategoryIds = null,Object? failure = freezed,}) {
  return _then(ShopFormState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopFormCatalogStatus,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<RepairCategory>,districts: null == districts ? _self.districts : districts // ignore: cast_nullable_to_non_nullable
as List<District>,areas: null == areas ? _self.areas : areas // ignore: cast_nullable_to_non_nullable
as List<Area>,primaryDistrictId: freezed == primaryDistrictId ? _self.primaryDistrictId : primaryDistrictId // ignore: cast_nullable_to_non_nullable
as String?,primaryAreaId: freezed == primaryAreaId ? _self.primaryAreaId : primaryAreaId // ignore: cast_nullable_to_non_nullable
as String?,serviceAreaIds: null == serviceAreaIds ? _self.serviceAreaIds : serviceAreaIds // ignore: cast_nullable_to_non_nullable
as List<String>,repairCategoryIds: null == repairCategoryIds ? _self.repairCategoryIds : repairCategoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CatalogFailure?,
  ));
}
/// Create a copy of ShopFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $CatalogFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShopFormState].
extension ShopFormStatePatterns on ShopFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopFormState value)  $default,){
final _that = this;
switch (_that) {
case _ShopFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopFormState value)?  $default,){
final _that = this;
switch (_that) {
case _ShopFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ShopFormCatalogStatus status,  List<RepairCategory> categories,  List<District> districts,  List<Area> areas,  String? primaryDistrictId,  String? primaryAreaId,  List<String> serviceAreaIds,  List<String> repairCategoryIds,  CatalogFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopFormState() when $default != null:
return $default(_that.status,_that.categories,_that.districts,_that.areas,_that.primaryDistrictId,_that.primaryAreaId,_that.serviceAreaIds,_that.repairCategoryIds,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ShopFormCatalogStatus status,  List<RepairCategory> categories,  List<District> districts,  List<Area> areas,  String? primaryDistrictId,  String? primaryAreaId,  List<String> serviceAreaIds,  List<String> repairCategoryIds,  CatalogFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ShopFormState():
return $default(_that.status,_that.categories,_that.districts,_that.areas,_that.primaryDistrictId,_that.primaryAreaId,_that.serviceAreaIds,_that.repairCategoryIds,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ShopFormCatalogStatus status,  List<RepairCategory> categories,  List<District> districts,  List<Area> areas,  String? primaryDistrictId,  String? primaryAreaId,  List<String> serviceAreaIds,  List<String> repairCategoryIds,  CatalogFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ShopFormState() when $default != null:
return $default(_that.status,_that.categories,_that.districts,_that.areas,_that.primaryDistrictId,_that.primaryAreaId,_that.serviceAreaIds,_that.repairCategoryIds,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ShopFormState extends ShopFormState {
  const _ShopFormState({this.status = ShopFormCatalogStatus.loading,  List<RepairCategory> categories = const <RepairCategory>[],  List<District> districts = const <District>[],  List<Area> areas = const <Area>[], this.primaryDistrictId, this.primaryAreaId,  List<String> serviceAreaIds = const <String>[],  List<String> repairCategoryIds = const <String>[], this.failure}): _categories = categories,_districts = districts,_areas = areas,_serviceAreaIds = serviceAreaIds,_repairCategoryIds = repairCategoryIds,super._();
  

@override@JsonKey() final  ShopFormCatalogStatus status;
 final  List<RepairCategory> _categories;
@override@JsonKey() List<RepairCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<District> _districts;
@override@JsonKey() List<District> get districts {
  if (_districts is EqualUnmodifiableListView) return _districts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_districts);
}

 final  List<Area> _areas;
@override@JsonKey() List<Area> get areas {
  if (_areas is EqualUnmodifiableListView) return _areas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_areas);
}

@override final  String? primaryDistrictId;
@override final  String? primaryAreaId;
 final  List<String> _serviceAreaIds;
@override@JsonKey() List<String> get serviceAreaIds {
  if (_serviceAreaIds is EqualUnmodifiableListView) return _serviceAreaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceAreaIds);
}

 final  List<String> _repairCategoryIds;
@override@JsonKey() List<String> get repairCategoryIds {
  if (_repairCategoryIds is EqualUnmodifiableListView) return _repairCategoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_repairCategoryIds);
}

@override final  CatalogFailure? failure;

/// Create a copy of ShopFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopFormStateCopyWith<_ShopFormState> get copyWith => __$ShopFormStateCopyWithImpl<_ShopFormState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopFormState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.districts, _districts)&&const DeepCollectionEquality().equals(other.areas, _areas)&&(identical(other.primaryDistrictId, primaryDistrictId) || other.primaryDistrictId == primaryDistrictId)&&(identical(other.primaryAreaId, primaryAreaId) || other.primaryAreaId == primaryAreaId)&&const DeepCollectionEquality().equals(other.serviceAreaIds, _serviceAreaIds)&&const DeepCollectionEquality().equals(other.repairCategoryIds, _repairCategoryIds)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_districts),const DeepCollectionEquality().hash(_areas),primaryDistrictId,primaryAreaId,const DeepCollectionEquality().hash(_serviceAreaIds),const DeepCollectionEquality().hash(_repairCategoryIds),failure);
}

@override
String toString() {
    return 'ShopFormState(status: $status, categories: $categories, districts: $districts, areas: $areas, primaryDistrictId: $primaryDistrictId, primaryAreaId: $primaryAreaId, serviceAreaIds: $serviceAreaIds, repairCategoryIds: $repairCategoryIds, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ShopFormStateCopyWith<$Res> implements $ShopFormStateCopyWith<$Res> {
  factory _$ShopFormStateCopyWith(_ShopFormState value, $Res Function(_ShopFormState) _then) = __$ShopFormStateCopyWithImpl;
@override @useResult
$Res call({
 ShopFormCatalogStatus status, List<RepairCategory> categories, List<District> districts, List<Area> areas, String? primaryDistrictId, String? primaryAreaId, List<String> serviceAreaIds, List<String> repairCategoryIds, CatalogFailure? failure
});


@override $CatalogFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ShopFormStateCopyWithImpl<$Res>
    implements _$ShopFormStateCopyWith<$Res> {
  __$ShopFormStateCopyWithImpl(this._self, this._then);

  final _ShopFormState _self;
  final $Res Function(_ShopFormState) _then;

/// Create a copy of ShopFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? categories = null,Object? districts = null,Object? areas = null,Object? primaryDistrictId = freezed,Object? primaryAreaId = freezed,Object? serviceAreaIds = null,Object? repairCategoryIds = null,Object? failure = freezed,}) {
  return _then(_ShopFormState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopFormCatalogStatus,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<RepairCategory>,districts: null == districts ? _self._districts : districts // ignore: cast_nullable_to_non_nullable
as List<District>,areas: null == areas ? _self._areas : areas // ignore: cast_nullable_to_non_nullable
as List<Area>,primaryDistrictId: freezed == primaryDistrictId ? _self.primaryDistrictId : primaryDistrictId // ignore: cast_nullable_to_non_nullable
as String?,primaryAreaId: freezed == primaryAreaId ? _self.primaryAreaId : primaryAreaId // ignore: cast_nullable_to_non_nullable
as String?,serviceAreaIds: null == serviceAreaIds ? _self._serviceAreaIds : serviceAreaIds // ignore: cast_nullable_to_non_nullable
as List<String>,repairCategoryIds: null == repairCategoryIds ? _self._repairCategoryIds : repairCategoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as CatalogFailure?,
  ));
}

/// Create a copy of ShopFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $CatalogFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
