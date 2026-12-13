// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogState {

 CatalogLoadStatus get loadStatus; List<DeviceBrand> get brands; List<RepairCategory> get repairCategories; List<District> get districts; List<DeviceModel> get models; List<Area> get areas; CatalogSectionStatus get modelStatus; CatalogSectionStatus get areaStatus; CatalogFailure? get loadFailure; CatalogFailure? get modelFailure; CatalogFailure? get areaFailure; DeviceBrand? get selectedBrand; DeviceModel? get selectedModel; RepairCategory? get selectedCategory; District? get selectedDistrict; Area? get selectedArea; String get customDeviceLabel; bool get isCustomDevice; String get modelQuery; int get modelTotal; int get areaTotal;
/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogStateCopyWith<CatalogState> get copyWith => _$CatalogStateCopyWithImpl<CatalogState>(this as CatalogState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogState&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&const DeepCollectionEquality().equals(other.brands, _this.brands)&&const DeepCollectionEquality().equals(other.repairCategories, _this.repairCategories)&&const DeepCollectionEquality().equals(other.districts, _this.districts)&&const DeepCollectionEquality().equals(other.models, _this.models)&&const DeepCollectionEquality().equals(other.areas, _this.areas)&&(identical(other.modelStatus, _this.modelStatus) || other.modelStatus == _this.modelStatus)&&(identical(other.areaStatus, _this.areaStatus) || other.areaStatus == _this.areaStatus)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.modelFailure, _this.modelFailure) || other.modelFailure == _this.modelFailure)&&(identical(other.areaFailure, _this.areaFailure) || other.areaFailure == _this.areaFailure)&&(identical(other.selectedBrand, _this.selectedBrand) || other.selectedBrand == _this.selectedBrand)&&(identical(other.selectedModel, _this.selectedModel) || other.selectedModel == _this.selectedModel)&&(identical(other.selectedCategory, _this.selectedCategory) || other.selectedCategory == _this.selectedCategory)&&(identical(other.selectedDistrict, _this.selectedDistrict) || other.selectedDistrict == _this.selectedDistrict)&&(identical(other.selectedArea, _this.selectedArea) || other.selectedArea == _this.selectedArea)&&(identical(other.customDeviceLabel, _this.customDeviceLabel) || other.customDeviceLabel == _this.customDeviceLabel)&&(identical(other.isCustomDevice, _this.isCustomDevice) || other.isCustomDevice == _this.isCustomDevice)&&(identical(other.modelQuery, _this.modelQuery) || other.modelQuery == _this.modelQuery)&&(identical(other.modelTotal, _this.modelTotal) || other.modelTotal == _this.modelTotal)&&(identical(other.areaTotal, _this.areaTotal) || other.areaTotal == _this.areaTotal));
}


@override
int get hashCode {
  final _this = this as CatalogState;
  return Object.hashAll([runtimeType,_this.loadStatus,const DeepCollectionEquality().hash(_this.brands),const DeepCollectionEquality().hash(_this.repairCategories),const DeepCollectionEquality().hash(_this.districts),const DeepCollectionEquality().hash(_this.models),const DeepCollectionEquality().hash(_this.areas),_this.modelStatus,_this.areaStatus,_this.loadFailure,_this.modelFailure,_this.areaFailure,_this.selectedBrand,_this.selectedModel,_this.selectedCategory,_this.selectedDistrict,_this.selectedArea,_this.customDeviceLabel,_this.isCustomDevice,_this.modelQuery,_this.modelTotal,_this.areaTotal]);
}

@override
String toString() {
  final _this = this as CatalogState;
  return 'CatalogState(loadStatus: ${_this.loadStatus}, brands: ${_this.brands}, repairCategories: ${_this.repairCategories}, districts: ${_this.districts}, models: ${_this.models}, areas: ${_this.areas}, modelStatus: ${_this.modelStatus}, areaStatus: ${_this.areaStatus}, loadFailure: ${_this.loadFailure}, modelFailure: ${_this.modelFailure}, areaFailure: ${_this.areaFailure}, selectedBrand: ${_this.selectedBrand}, selectedModel: ${_this.selectedModel}, selectedCategory: ${_this.selectedCategory}, selectedDistrict: ${_this.selectedDistrict}, selectedArea: ${_this.selectedArea}, customDeviceLabel: ${_this.customDeviceLabel}, isCustomDevice: ${_this.isCustomDevice}, modelQuery: ${_this.modelQuery}, modelTotal: ${_this.modelTotal}, areaTotal: ${_this.areaTotal})';
}


}

/// @nodoc
abstract mixin class $CatalogStateCopyWith<$Res>  {
  factory $CatalogStateCopyWith(CatalogState value, $Res Function(CatalogState) _then) = _$CatalogStateCopyWithImpl;
@useResult
$Res call({
 CatalogLoadStatus loadStatus, List<DeviceBrand> brands, List<RepairCategory> repairCategories, List<District> districts, List<DeviceModel> models, List<Area> areas, CatalogSectionStatus modelStatus, CatalogSectionStatus areaStatus, CatalogFailure? loadFailure, CatalogFailure? modelFailure, CatalogFailure? areaFailure, DeviceBrand? selectedBrand, DeviceModel? selectedModel, RepairCategory? selectedCategory, District? selectedDistrict, Area? selectedArea, String customDeviceLabel, bool isCustomDevice, String modelQuery, int modelTotal, int areaTotal
});


$CatalogFailureCopyWith<$Res>? get loadFailure;$CatalogFailureCopyWith<$Res>? get modelFailure;$CatalogFailureCopyWith<$Res>? get areaFailure;

}
/// @nodoc
class _$CatalogStateCopyWithImpl<$Res>
    implements $CatalogStateCopyWith<$Res> {
  _$CatalogStateCopyWithImpl(this._self, this._then);

  final CatalogState _self;
  final $Res Function(CatalogState) _then;

/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loadStatus = null,Object? brands = null,Object? repairCategories = null,Object? districts = null,Object? models = null,Object? areas = null,Object? modelStatus = null,Object? areaStatus = null,Object? loadFailure = freezed,Object? modelFailure = freezed,Object? areaFailure = freezed,Object? selectedBrand = freezed,Object? selectedModel = freezed,Object? selectedCategory = freezed,Object? selectedDistrict = freezed,Object? selectedArea = freezed,Object? customDeviceLabel = null,Object? isCustomDevice = null,Object? modelQuery = null,Object? modelTotal = null,Object? areaTotal = null,}) {
  return _then(CatalogState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as CatalogLoadStatus,brands: null == brands ? _self.brands : brands // ignore: cast_nullable_to_non_nullable
as List<DeviceBrand>,repairCategories: null == repairCategories ? _self.repairCategories : repairCategories // ignore: cast_nullable_to_non_nullable
as List<RepairCategory>,districts: null == districts ? _self.districts : districts // ignore: cast_nullable_to_non_nullable
as List<District>,models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as List<DeviceModel>,areas: null == areas ? _self.areas : areas // ignore: cast_nullable_to_non_nullable
as List<Area>,modelStatus: null == modelStatus ? _self.modelStatus : modelStatus // ignore: cast_nullable_to_non_nullable
as CatalogSectionStatus,areaStatus: null == areaStatus ? _self.areaStatus : areaStatus // ignore: cast_nullable_to_non_nullable
as CatalogSectionStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as CatalogFailure?,modelFailure: freezed == modelFailure ? _self.modelFailure : modelFailure // ignore: cast_nullable_to_non_nullable
as CatalogFailure?,areaFailure: freezed == areaFailure ? _self.areaFailure : areaFailure // ignore: cast_nullable_to_non_nullable
as CatalogFailure?,selectedBrand: freezed == selectedBrand ? _self.selectedBrand : selectedBrand // ignore: cast_nullable_to_non_nullable
as DeviceBrand?,selectedModel: freezed == selectedModel ? _self.selectedModel : selectedModel // ignore: cast_nullable_to_non_nullable
as DeviceModel?,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as RepairCategory?,selectedDistrict: freezed == selectedDistrict ? _self.selectedDistrict : selectedDistrict // ignore: cast_nullable_to_non_nullable
as District?,selectedArea: freezed == selectedArea ? _self.selectedArea : selectedArea // ignore: cast_nullable_to_non_nullable
as Area?,customDeviceLabel: null == customDeviceLabel ? _self.customDeviceLabel : customDeviceLabel // ignore: cast_nullable_to_non_nullable
as String,isCustomDevice: null == isCustomDevice ? _self.isCustomDevice : isCustomDevice // ignore: cast_nullable_to_non_nullable
as bool,modelQuery: null == modelQuery ? _self.modelQuery : modelQuery // ignore: cast_nullable_to_non_nullable
as String,modelTotal: null == modelTotal ? _self.modelTotal : modelTotal // ignore: cast_nullable_to_non_nullable
as int,areaTotal: null == areaTotal ? _self.areaTotal : areaTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogFailureCopyWith<$Res>? get loadFailure {
    if (_self.loadFailure == null) {
    return null;
  }

  return $CatalogFailureCopyWith<$Res>(_self.loadFailure!, (value) {
    return _then(_self.copyWith(loadFailure: value));
  });
}/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogFailureCopyWith<$Res>? get modelFailure {
    if (_self.modelFailure == null) {
    return null;
  }

  return $CatalogFailureCopyWith<$Res>(_self.modelFailure!, (value) {
    return _then(_self.copyWith(modelFailure: value));
  });
}/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogFailureCopyWith<$Res>? get areaFailure {
    if (_self.areaFailure == null) {
    return null;
  }

  return $CatalogFailureCopyWith<$Res>(_self.areaFailure!, (value) {
    return _then(_self.copyWith(areaFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [CatalogState].
extension CatalogStatePatterns on CatalogState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogState value)  $default,){
final _that = this;
switch (_that) {
case _CatalogState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogState value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogLoadStatus loadStatus,  List<DeviceBrand> brands,  List<RepairCategory> repairCategories,  List<District> districts,  List<DeviceModel> models,  List<Area> areas,  CatalogSectionStatus modelStatus,  CatalogSectionStatus areaStatus,  CatalogFailure? loadFailure,  CatalogFailure? modelFailure,  CatalogFailure? areaFailure,  DeviceBrand? selectedBrand,  DeviceModel? selectedModel,  RepairCategory? selectedCategory,  District? selectedDistrict,  Area? selectedArea,  String customDeviceLabel,  bool isCustomDevice,  String modelQuery,  int modelTotal,  int areaTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogState() when $default != null:
return $default(_that.loadStatus,_that.brands,_that.repairCategories,_that.districts,_that.models,_that.areas,_that.modelStatus,_that.areaStatus,_that.loadFailure,_that.modelFailure,_that.areaFailure,_that.selectedBrand,_that.selectedModel,_that.selectedCategory,_that.selectedDistrict,_that.selectedArea,_that.customDeviceLabel,_that.isCustomDevice,_that.modelQuery,_that.modelTotal,_that.areaTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogLoadStatus loadStatus,  List<DeviceBrand> brands,  List<RepairCategory> repairCategories,  List<District> districts,  List<DeviceModel> models,  List<Area> areas,  CatalogSectionStatus modelStatus,  CatalogSectionStatus areaStatus,  CatalogFailure? loadFailure,  CatalogFailure? modelFailure,  CatalogFailure? areaFailure,  DeviceBrand? selectedBrand,  DeviceModel? selectedModel,  RepairCategory? selectedCategory,  District? selectedDistrict,  Area? selectedArea,  String customDeviceLabel,  bool isCustomDevice,  String modelQuery,  int modelTotal,  int areaTotal)  $default,) {final _that = this;
switch (_that) {
case _CatalogState():
return $default(_that.loadStatus,_that.brands,_that.repairCategories,_that.districts,_that.models,_that.areas,_that.modelStatus,_that.areaStatus,_that.loadFailure,_that.modelFailure,_that.areaFailure,_that.selectedBrand,_that.selectedModel,_that.selectedCategory,_that.selectedDistrict,_that.selectedArea,_that.customDeviceLabel,_that.isCustomDevice,_that.modelQuery,_that.modelTotal,_that.areaTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogLoadStatus loadStatus,  List<DeviceBrand> brands,  List<RepairCategory> repairCategories,  List<District> districts,  List<DeviceModel> models,  List<Area> areas,  CatalogSectionStatus modelStatus,  CatalogSectionStatus areaStatus,  CatalogFailure? loadFailure,  CatalogFailure? modelFailure,  CatalogFailure? areaFailure,  DeviceBrand? selectedBrand,  DeviceModel? selectedModel,  RepairCategory? selectedCategory,  District? selectedDistrict,  Area? selectedArea,  String customDeviceLabel,  bool isCustomDevice,  String modelQuery,  int modelTotal,  int areaTotal)?  $default,) {final _that = this;
switch (_that) {
case _CatalogState() when $default != null:
return $default(_that.loadStatus,_that.brands,_that.repairCategories,_that.districts,_that.models,_that.areas,_that.modelStatus,_that.areaStatus,_that.loadFailure,_that.modelFailure,_that.areaFailure,_that.selectedBrand,_that.selectedModel,_that.selectedCategory,_that.selectedDistrict,_that.selectedArea,_that.customDeviceLabel,_that.isCustomDevice,_that.modelQuery,_that.modelTotal,_that.areaTotal);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogState extends CatalogState {
  const _CatalogState({this.loadStatus = CatalogLoadStatus.initial,  List<DeviceBrand> brands = const <DeviceBrand>[],  List<RepairCategory> repairCategories = const <RepairCategory>[],  List<District> districts = const <District>[],  List<DeviceModel> models = const <DeviceModel>[],  List<Area> areas = const <Area>[], this.modelStatus = CatalogSectionStatus.idle, this.areaStatus = CatalogSectionStatus.idle, this.loadFailure, this.modelFailure, this.areaFailure, this.selectedBrand, this.selectedModel, this.selectedCategory, this.selectedDistrict, this.selectedArea, this.customDeviceLabel = '', this.isCustomDevice = false, this.modelQuery = '', this.modelTotal = 0, this.areaTotal = 0}): _brands = brands,_repairCategories = repairCategories,_districts = districts,_models = models,_areas = areas,super._();
  

@override@JsonKey() final  CatalogLoadStatus loadStatus;
 final  List<DeviceBrand> _brands;
@override@JsonKey() List<DeviceBrand> get brands {
  if (_brands is EqualUnmodifiableListView) return _brands;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_brands);
}

 final  List<RepairCategory> _repairCategories;
@override@JsonKey() List<RepairCategory> get repairCategories {
  if (_repairCategories is EqualUnmodifiableListView) return _repairCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_repairCategories);
}

 final  List<District> _districts;
@override@JsonKey() List<District> get districts {
  if (_districts is EqualUnmodifiableListView) return _districts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_districts);
}

 final  List<DeviceModel> _models;
@override@JsonKey() List<DeviceModel> get models {
  if (_models is EqualUnmodifiableListView) return _models;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_models);
}

 final  List<Area> _areas;
@override@JsonKey() List<Area> get areas {
  if (_areas is EqualUnmodifiableListView) return _areas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_areas);
}

@override@JsonKey() final  CatalogSectionStatus modelStatus;
@override@JsonKey() final  CatalogSectionStatus areaStatus;
@override final  CatalogFailure? loadFailure;
@override final  CatalogFailure? modelFailure;
@override final  CatalogFailure? areaFailure;
@override final  DeviceBrand? selectedBrand;
@override final  DeviceModel? selectedModel;
@override final  RepairCategory? selectedCategory;
@override final  District? selectedDistrict;
@override final  Area? selectedArea;
@override@JsonKey() final  String customDeviceLabel;
@override@JsonKey() final  bool isCustomDevice;
@override@JsonKey() final  String modelQuery;
@override@JsonKey() final  int modelTotal;
@override@JsonKey() final  int areaTotal;

/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogStateCopyWith<_CatalogState> get copyWith => __$CatalogStateCopyWithImpl<_CatalogState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogState&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&const DeepCollectionEquality().equals(other.brands, _brands)&&const DeepCollectionEquality().equals(other.repairCategories, _repairCategories)&&const DeepCollectionEquality().equals(other.districts, _districts)&&const DeepCollectionEquality().equals(other.models, _models)&&const DeepCollectionEquality().equals(other.areas, _areas)&&(identical(other.modelStatus, modelStatus) || other.modelStatus == modelStatus)&&(identical(other.areaStatus, areaStatus) || other.areaStatus == areaStatus)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.modelFailure, modelFailure) || other.modelFailure == modelFailure)&&(identical(other.areaFailure, areaFailure) || other.areaFailure == areaFailure)&&(identical(other.selectedBrand, selectedBrand) || other.selectedBrand == selectedBrand)&&(identical(other.selectedModel, selectedModel) || other.selectedModel == selectedModel)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&(identical(other.selectedDistrict, selectedDistrict) || other.selectedDistrict == selectedDistrict)&&(identical(other.selectedArea, selectedArea) || other.selectedArea == selectedArea)&&(identical(other.customDeviceLabel, customDeviceLabel) || other.customDeviceLabel == customDeviceLabel)&&(identical(other.isCustomDevice, isCustomDevice) || other.isCustomDevice == isCustomDevice)&&(identical(other.modelQuery, modelQuery) || other.modelQuery == modelQuery)&&(identical(other.modelTotal, modelTotal) || other.modelTotal == modelTotal)&&(identical(other.areaTotal, areaTotal) || other.areaTotal == areaTotal));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,loadStatus,const DeepCollectionEquality().hash(_brands),const DeepCollectionEquality().hash(_repairCategories),const DeepCollectionEquality().hash(_districts),const DeepCollectionEquality().hash(_models),const DeepCollectionEquality().hash(_areas),modelStatus,areaStatus,loadFailure,modelFailure,areaFailure,selectedBrand,selectedModel,selectedCategory,selectedDistrict,selectedArea,customDeviceLabel,isCustomDevice,modelQuery,modelTotal,areaTotal]);
}

@override
String toString() {
    return 'CatalogState(loadStatus: $loadStatus, brands: $brands, repairCategories: $repairCategories, districts: $districts, models: $models, areas: $areas, modelStatus: $modelStatus, areaStatus: $areaStatus, loadFailure: $loadFailure, modelFailure: $modelFailure, areaFailure: $areaFailure, selectedBrand: $selectedBrand, selectedModel: $selectedModel, selectedCategory: $selectedCategory, selectedDistrict: $selectedDistrict, selectedArea: $selectedArea, customDeviceLabel: $customDeviceLabel, isCustomDevice: $isCustomDevice, modelQuery: $modelQuery, modelTotal: $modelTotal, areaTotal: $areaTotal)';
}


}

/// @nodoc
abstract mixin class _$CatalogStateCopyWith<$Res> implements $CatalogStateCopyWith<$Res> {
  factory _$CatalogStateCopyWith(_CatalogState value, $Res Function(_CatalogState) _then) = __$CatalogStateCopyWithImpl;
@override @useResult
$Res call({
 CatalogLoadStatus loadStatus, List<DeviceBrand> brands, List<RepairCategory> repairCategories, List<District> districts, List<DeviceModel> models, List<Area> areas, CatalogSectionStatus modelStatus, CatalogSectionStatus areaStatus, CatalogFailure? loadFailure, CatalogFailure? modelFailure, CatalogFailure? areaFailure, DeviceBrand? selectedBrand, DeviceModel? selectedModel, RepairCategory? selectedCategory, District? selectedDistrict, Area? selectedArea, String customDeviceLabel, bool isCustomDevice, String modelQuery, int modelTotal, int areaTotal
});


@override $CatalogFailureCopyWith<$Res>? get loadFailure;@override $CatalogFailureCopyWith<$Res>? get modelFailure;@override $CatalogFailureCopyWith<$Res>? get areaFailure;

}
/// @nodoc
class __$CatalogStateCopyWithImpl<$Res>
    implements _$CatalogStateCopyWith<$Res> {
  __$CatalogStateCopyWithImpl(this._self, this._then);

  final _CatalogState _self;
  final $Res Function(_CatalogState) _then;

/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loadStatus = null,Object? brands = null,Object? repairCategories = null,Object? districts = null,Object? models = null,Object? areas = null,Object? modelStatus = null,Object? areaStatus = null,Object? loadFailure = freezed,Object? modelFailure = freezed,Object? areaFailure = freezed,Object? selectedBrand = freezed,Object? selectedModel = freezed,Object? selectedCategory = freezed,Object? selectedDistrict = freezed,Object? selectedArea = freezed,Object? customDeviceLabel = null,Object? isCustomDevice = null,Object? modelQuery = null,Object? modelTotal = null,Object? areaTotal = null,}) {
  return _then(_CatalogState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as CatalogLoadStatus,brands: null == brands ? _self._brands : brands // ignore: cast_nullable_to_non_nullable
as List<DeviceBrand>,repairCategories: null == repairCategories ? _self._repairCategories : repairCategories // ignore: cast_nullable_to_non_nullable
as List<RepairCategory>,districts: null == districts ? _self._districts : districts // ignore: cast_nullable_to_non_nullable
as List<District>,models: null == models ? _self._models : models // ignore: cast_nullable_to_non_nullable
as List<DeviceModel>,areas: null == areas ? _self._areas : areas // ignore: cast_nullable_to_non_nullable
as List<Area>,modelStatus: null == modelStatus ? _self.modelStatus : modelStatus // ignore: cast_nullable_to_non_nullable
as CatalogSectionStatus,areaStatus: null == areaStatus ? _self.areaStatus : areaStatus // ignore: cast_nullable_to_non_nullable
as CatalogSectionStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as CatalogFailure?,modelFailure: freezed == modelFailure ? _self.modelFailure : modelFailure // ignore: cast_nullable_to_non_nullable
as CatalogFailure?,areaFailure: freezed == areaFailure ? _self.areaFailure : areaFailure // ignore: cast_nullable_to_non_nullable
as CatalogFailure?,selectedBrand: freezed == selectedBrand ? _self.selectedBrand : selectedBrand // ignore: cast_nullable_to_non_nullable
as DeviceBrand?,selectedModel: freezed == selectedModel ? _self.selectedModel : selectedModel // ignore: cast_nullable_to_non_nullable
as DeviceModel?,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as RepairCategory?,selectedDistrict: freezed == selectedDistrict ? _self.selectedDistrict : selectedDistrict // ignore: cast_nullable_to_non_nullable
as District?,selectedArea: freezed == selectedArea ? _self.selectedArea : selectedArea // ignore: cast_nullable_to_non_nullable
as Area?,customDeviceLabel: null == customDeviceLabel ? _self.customDeviceLabel : customDeviceLabel // ignore: cast_nullable_to_non_nullable
as String,isCustomDevice: null == isCustomDevice ? _self.isCustomDevice : isCustomDevice // ignore: cast_nullable_to_non_nullable
as bool,modelQuery: null == modelQuery ? _self.modelQuery : modelQuery // ignore: cast_nullable_to_non_nullable
as String,modelTotal: null == modelTotal ? _self.modelTotal : modelTotal // ignore: cast_nullable_to_non_nullable
as int,areaTotal: null == areaTotal ? _self.areaTotal : areaTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogFailureCopyWith<$Res>? get loadFailure {
    if (_self.loadFailure == null) {
    return null;
  }

  return $CatalogFailureCopyWith<$Res>(_self.loadFailure!, (value) {
    return _then(_self.copyWith(loadFailure: value));
  });
}/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogFailureCopyWith<$Res>? get modelFailure {
    if (_self.modelFailure == null) {
    return null;
  }

  return $CatalogFailureCopyWith<$Res>(_self.modelFailure!, (value) {
    return _then(_self.copyWith(modelFailure: value));
  });
}/// Create a copy of CatalogState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogFailureCopyWith<$Res>? get areaFailure {
    if (_self.areaFailure == null) {
    return null;
  }

  return $CatalogFailureCopyWith<$Res>(_self.areaFailure!, (value) {
    return _then(_self.copyWith(areaFailure: value));
  });
}
}

// dart format on
