// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BrandDto {

 String get id; String get name; String get slug;
/// Create a copy of BrandDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandDtoCopyWith<BrandDto> get copyWith => _$BrandDtoCopyWithImpl<BrandDto>(this as BrandDto, _$identity);

  /// Serializes this BrandDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BrandDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.slug, _this.slug) || other.slug == _this.slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BrandDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.slug);
}

@override
String toString() {
  final _this = this as BrandDto;
  return 'BrandDto(id: ${_this.id}, name: ${_this.name}, slug: ${_this.slug})';
}


}

/// @nodoc
abstract mixin class $BrandDtoCopyWith<$Res>  {
  factory $BrandDtoCopyWith(BrandDto value, $Res Function(BrandDto) _then) = _$BrandDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug
});




}
/// @nodoc
class _$BrandDtoCopyWithImpl<$Res>
    implements $BrandDtoCopyWith<$Res> {
  _$BrandDtoCopyWithImpl(this._self, this._then);

  final BrandDto _self;
  final $Res Function(BrandDto) _then;

/// Create a copy of BrandDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,}) {
  return _then(BrandDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BrandDto].
extension BrandDtoPatterns on BrandDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BrandDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BrandDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BrandDto value)  $default,){
final _that = this;
switch (_that) {
case _BrandDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BrandDto value)?  $default,){
final _that = this;
switch (_that) {
case _BrandDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BrandDto() when $default != null:
return $default(_that.id,_that.name,_that.slug);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug)  $default,) {final _that = this;
switch (_that) {
case _BrandDto():
return $default(_that.id,_that.name,_that.slug);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug)?  $default,) {final _that = this;
switch (_that) {
case _BrandDto() when $default != null:
return $default(_that.id,_that.name,_that.slug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BrandDto implements BrandDto {
  const _BrandDto({required this.id, required this.name, required this.slug});
  factory _BrandDto.fromJson(Map<String, dynamic> json) => _$BrandDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;

/// Create a copy of BrandDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BrandDtoCopyWith<_BrandDto> get copyWith => __$BrandDtoCopyWithImpl<_BrandDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BrandDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BrandDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,slug);
}

@override
String toString() {
    return 'BrandDto(id: $id, name: $name, slug: $slug)';
}


}

/// @nodoc
abstract mixin class _$BrandDtoCopyWith<$Res> implements $BrandDtoCopyWith<$Res> {
  factory _$BrandDtoCopyWith(_BrandDto value, $Res Function(_BrandDto) _then) = __$BrandDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug
});




}
/// @nodoc
class __$BrandDtoCopyWithImpl<$Res>
    implements _$BrandDtoCopyWith<$Res> {
  __$BrandDtoCopyWithImpl(this._self, this._then);

  final _BrandDto _self;
  final $Res Function(_BrandDto) _then;

/// Create a copy of BrandDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,}) {
  return _then(_BrandDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DeviceModelDto {

 String get id;@JsonKey(name: 'brand_id') String get brandId;@JsonKey(name: 'brand_name') String get brandName; String get name;@JsonKey(name: 'release_year') int? get releaseYear;
/// Create a copy of DeviceModelDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceModelDtoCopyWith<DeviceModelDto> get copyWith => _$DeviceModelDtoCopyWithImpl<DeviceModelDto>(this as DeviceModelDto, _$identity);

  /// Serializes this DeviceModelDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeviceModelDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceModelDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.brandId, _this.brandId) || other.brandId == _this.brandId)&&(identical(other.brandName, _this.brandName) || other.brandName == _this.brandName)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.releaseYear, _this.releaseYear) || other.releaseYear == _this.releaseYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeviceModelDto;
  return Object.hash(runtimeType,_this.id,_this.brandId,_this.brandName,_this.name,_this.releaseYear);
}

@override
String toString() {
  final _this = this as DeviceModelDto;
  return 'DeviceModelDto(id: ${_this.id}, brandId: ${_this.brandId}, brandName: ${_this.brandName}, name: ${_this.name}, releaseYear: ${_this.releaseYear})';
}


}

/// @nodoc
abstract mixin class $DeviceModelDtoCopyWith<$Res>  {
  factory $DeviceModelDtoCopyWith(DeviceModelDto value, $Res Function(DeviceModelDto) _then) = _$DeviceModelDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'brand_id') String brandId,@JsonKey(name: 'brand_name') String brandName, String name,@JsonKey(name: 'release_year') int? releaseYear
});




}
/// @nodoc
class _$DeviceModelDtoCopyWithImpl<$Res>
    implements $DeviceModelDtoCopyWith<$Res> {
  _$DeviceModelDtoCopyWithImpl(this._self, this._then);

  final DeviceModelDto _self;
  final $Res Function(DeviceModelDto) _then;

/// Create a copy of DeviceModelDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? brandId = null,Object? brandName = null,Object? name = null,Object? releaseYear = freezed,}) {
  return _then(DeviceModelDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,brandId: null == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String,brandName: null == brandName ? _self.brandName : brandName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,releaseYear: freezed == releaseYear ? _self.releaseYear : releaseYear // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceModelDto].
extension DeviceModelDtoPatterns on DeviceModelDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceModelDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceModelDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceModelDto value)  $default,){
final _that = this;
switch (_that) {
case _DeviceModelDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceModelDto value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceModelDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'brand_id')  String brandId, @JsonKey(name: 'brand_name')  String brandName,  String name, @JsonKey(name: 'release_year')  int? releaseYear)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceModelDto() when $default != null:
return $default(_that.id,_that.brandId,_that.brandName,_that.name,_that.releaseYear);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'brand_id')  String brandId, @JsonKey(name: 'brand_name')  String brandName,  String name, @JsonKey(name: 'release_year')  int? releaseYear)  $default,) {final _that = this;
switch (_that) {
case _DeviceModelDto():
return $default(_that.id,_that.brandId,_that.brandName,_that.name,_that.releaseYear);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'brand_id')  String brandId, @JsonKey(name: 'brand_name')  String brandName,  String name, @JsonKey(name: 'release_year')  int? releaseYear)?  $default,) {final _that = this;
switch (_that) {
case _DeviceModelDto() when $default != null:
return $default(_that.id,_that.brandId,_that.brandName,_that.name,_that.releaseYear);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceModelDto implements DeviceModelDto {
  const _DeviceModelDto({required this.id, @JsonKey(name: 'brand_id') required this.brandId, @JsonKey(name: 'brand_name') required this.brandName, required this.name, @JsonKey(name: 'release_year') this.releaseYear});
  factory _DeviceModelDto.fromJson(Map<String, dynamic> json) => _$DeviceModelDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'brand_id') final  String brandId;
@override@JsonKey(name: 'brand_name') final  String brandName;
@override final  String name;
@override@JsonKey(name: 'release_year') final  int? releaseYear;

/// Create a copy of DeviceModelDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceModelDtoCopyWith<_DeviceModelDto> get copyWith => __$DeviceModelDtoCopyWithImpl<_DeviceModelDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceModelDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceModelDto&&(identical(other.id, id) || other.id == id)&&(identical(other.brandId, brandId) || other.brandId == brandId)&&(identical(other.brandName, brandName) || other.brandName == brandName)&&(identical(other.name, name) || other.name == name)&&(identical(other.releaseYear, releaseYear) || other.releaseYear == releaseYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,brandId,brandName,name,releaseYear);
}

@override
String toString() {
    return 'DeviceModelDto(id: $id, brandId: $brandId, brandName: $brandName, name: $name, releaseYear: $releaseYear)';
}


}

/// @nodoc
abstract mixin class _$DeviceModelDtoCopyWith<$Res> implements $DeviceModelDtoCopyWith<$Res> {
  factory _$DeviceModelDtoCopyWith(_DeviceModelDto value, $Res Function(_DeviceModelDto) _then) = __$DeviceModelDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'brand_id') String brandId,@JsonKey(name: 'brand_name') String brandName, String name,@JsonKey(name: 'release_year') int? releaseYear
});




}
/// @nodoc
class __$DeviceModelDtoCopyWithImpl<$Res>
    implements _$DeviceModelDtoCopyWith<$Res> {
  __$DeviceModelDtoCopyWithImpl(this._self, this._then);

  final _DeviceModelDto _self;
  final $Res Function(_DeviceModelDto) _then;

/// Create a copy of DeviceModelDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? brandId = null,Object? brandName = null,Object? name = null,Object? releaseYear = freezed,}) {
  return _then(_DeviceModelDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,brandId: null == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String,brandName: null == brandName ? _self.brandName : brandName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,releaseYear: freezed == releaseYear ? _self.releaseYear : releaseYear // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$RepairCategoryDto {

 String get id; String get name; String get slug; String? get description;
/// Create a copy of RepairCategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RepairCategoryDtoCopyWith<RepairCategoryDto> get copyWith => _$RepairCategoryDtoCopyWithImpl<RepairCategoryDto>(this as RepairCategoryDto, _$identity);

  /// Serializes this RepairCategoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RepairCategoryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RepairCategoryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RepairCategoryDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.slug,_this.description);
}

@override
String toString() {
  final _this = this as RepairCategoryDto;
  return 'RepairCategoryDto(id: ${_this.id}, name: ${_this.name}, slug: ${_this.slug}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $RepairCategoryDtoCopyWith<$Res>  {
  factory $RepairCategoryDtoCopyWith(RepairCategoryDto value, $Res Function(RepairCategoryDto) _then) = _$RepairCategoryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, String? description
});




}
/// @nodoc
class _$RepairCategoryDtoCopyWithImpl<$Res>
    implements $RepairCategoryDtoCopyWith<$Res> {
  _$RepairCategoryDtoCopyWithImpl(this._self, this._then);

  final RepairCategoryDto _self;
  final $Res Function(RepairCategoryDto) _then;

/// Create a copy of RepairCategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? description = freezed,}) {
  return _then(RepairCategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RepairCategoryDto].
extension RepairCategoryDtoPatterns on RepairCategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RepairCategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RepairCategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RepairCategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _RepairCategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RepairCategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _RepairCategoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RepairCategoryDto() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String? description)  $default,) {final _that = this;
switch (_that) {
case _RepairCategoryDto():
return $default(_that.id,_that.name,_that.slug,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _RepairCategoryDto() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RepairCategoryDto implements RepairCategoryDto {
  const _RepairCategoryDto({required this.id, required this.name, required this.slug, this.description});
  factory _RepairCategoryDto.fromJson(Map<String, dynamic> json) => _$RepairCategoryDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override final  String? description;

/// Create a copy of RepairCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RepairCategoryDtoCopyWith<_RepairCategoryDto> get copyWith => __$RepairCategoryDtoCopyWithImpl<_RepairCategoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RepairCategoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RepairCategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,slug,description);
}

@override
String toString() {
    return 'RepairCategoryDto(id: $id, name: $name, slug: $slug, description: $description)';
}


}

/// @nodoc
abstract mixin class _$RepairCategoryDtoCopyWith<$Res> implements $RepairCategoryDtoCopyWith<$Res> {
  factory _$RepairCategoryDtoCopyWith(_RepairCategoryDto value, $Res Function(_RepairCategoryDto) _then) = __$RepairCategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, String? description
});




}
/// @nodoc
class __$RepairCategoryDtoCopyWithImpl<$Res>
    implements _$RepairCategoryDtoCopyWith<$Res> {
  __$RepairCategoryDtoCopyWithImpl(this._self, this._then);

  final _RepairCategoryDto _self;
  final $Res Function(_RepairCategoryDto) _then;

/// Create a copy of RepairCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? description = freezed,}) {
  return _then(_RepairCategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DistrictDto {

 String get id; String get name;
/// Create a copy of DistrictDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DistrictDtoCopyWith<DistrictDto> get copyWith => _$DistrictDtoCopyWithImpl<DistrictDto>(this as DistrictDto, _$identity);

  /// Serializes this DistrictDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DistrictDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DistrictDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DistrictDto;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as DistrictDto;
  return 'DistrictDto(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $DistrictDtoCopyWith<$Res>  {
  factory $DistrictDtoCopyWith(DistrictDto value, $Res Function(DistrictDto) _then) = _$DistrictDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$DistrictDtoCopyWithImpl<$Res>
    implements $DistrictDtoCopyWith<$Res> {
  _$DistrictDtoCopyWithImpl(this._self, this._then);

  final DistrictDto _self;
  final $Res Function(DistrictDto) _then;

/// Create a copy of DistrictDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(DistrictDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DistrictDto].
extension DistrictDtoPatterns on DistrictDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DistrictDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DistrictDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DistrictDto value)  $default,){
final _that = this;
switch (_that) {
case _DistrictDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DistrictDto value)?  $default,){
final _that = this;
switch (_that) {
case _DistrictDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DistrictDto() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name)  $default,) {final _that = this;
switch (_that) {
case _DistrictDto():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _DistrictDto() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DistrictDto implements DistrictDto {
  const _DistrictDto({required this.id, required this.name});
  factory _DistrictDto.fromJson(Map<String, dynamic> json) => _$DistrictDtoFromJson(json);

@override final  String id;
@override final  String name;

/// Create a copy of DistrictDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DistrictDtoCopyWith<_DistrictDto> get copyWith => __$DistrictDtoCopyWithImpl<_DistrictDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DistrictDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DistrictDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'DistrictDto(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$DistrictDtoCopyWith<$Res> implements $DistrictDtoCopyWith<$Res> {
  factory _$DistrictDtoCopyWith(_DistrictDto value, $Res Function(_DistrictDto) _then) = __$DistrictDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$DistrictDtoCopyWithImpl<$Res>
    implements _$DistrictDtoCopyWith<$Res> {
  __$DistrictDtoCopyWithImpl(this._self, this._then);

  final _DistrictDto _self;
  final $Res Function(_DistrictDto) _then;

/// Create a copy of DistrictDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_DistrictDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AreaDto {

 String get id;@JsonKey(name: 'district_id') String get districtId; String get name;
/// Create a copy of AreaDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AreaDtoCopyWith<AreaDto> get copyWith => _$AreaDtoCopyWithImpl<AreaDto>(this as AreaDto, _$identity);

  /// Serializes this AreaDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AreaDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AreaDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.districtId, _this.districtId) || other.districtId == _this.districtId)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AreaDto;
  return Object.hash(runtimeType,_this.id,_this.districtId,_this.name);
}

@override
String toString() {
  final _this = this as AreaDto;
  return 'AreaDto(id: ${_this.id}, districtId: ${_this.districtId}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $AreaDtoCopyWith<$Res>  {
  factory $AreaDtoCopyWith(AreaDto value, $Res Function(AreaDto) _then) = _$AreaDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'district_id') String districtId, String name
});




}
/// @nodoc
class _$AreaDtoCopyWithImpl<$Res>
    implements $AreaDtoCopyWith<$Res> {
  _$AreaDtoCopyWithImpl(this._self, this._then);

  final AreaDto _self;
  final $Res Function(AreaDto) _then;

/// Create a copy of AreaDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? districtId = null,Object? name = null,}) {
  return _then(AreaDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,districtId: null == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AreaDto].
extension AreaDtoPatterns on AreaDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AreaDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AreaDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AreaDto value)  $default,){
final _that = this;
switch (_that) {
case _AreaDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AreaDto value)?  $default,){
final _that = this;
switch (_that) {
case _AreaDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'district_id')  String districtId,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AreaDto() when $default != null:
return $default(_that.id,_that.districtId,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'district_id')  String districtId,  String name)  $default,) {final _that = this;
switch (_that) {
case _AreaDto():
return $default(_that.id,_that.districtId,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'district_id')  String districtId,  String name)?  $default,) {final _that = this;
switch (_that) {
case _AreaDto() when $default != null:
return $default(_that.id,_that.districtId,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AreaDto implements AreaDto {
  const _AreaDto({required this.id, @JsonKey(name: 'district_id') required this.districtId, required this.name});
  factory _AreaDto.fromJson(Map<String, dynamic> json) => _$AreaDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'district_id') final  String districtId;
@override final  String name;

/// Create a copy of AreaDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AreaDtoCopyWith<_AreaDto> get copyWith => __$AreaDtoCopyWithImpl<_AreaDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AreaDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AreaDto&&(identical(other.id, id) || other.id == id)&&(identical(other.districtId, districtId) || other.districtId == districtId)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,districtId,name);
}

@override
String toString() {
    return 'AreaDto(id: $id, districtId: $districtId, name: $name)';
}


}

/// @nodoc
abstract mixin class _$AreaDtoCopyWith<$Res> implements $AreaDtoCopyWith<$Res> {
  factory _$AreaDtoCopyWith(_AreaDto value, $Res Function(_AreaDto) _then) = __$AreaDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'district_id') String districtId, String name
});




}
/// @nodoc
class __$AreaDtoCopyWithImpl<$Res>
    implements _$AreaDtoCopyWith<$Res> {
  __$AreaDtoCopyWithImpl(this._self, this._then);

  final _AreaDto _self;
  final $Res Function(_AreaDto) _then;

/// Create a copy of AreaDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? districtId = null,Object? name = null,}) {
  return _then(_AreaDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,districtId: null == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
