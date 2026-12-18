// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShopAreaDto {

 String get id;@JsonKey(name: 'district_id') String get districtId;@JsonKey(name: 'district_name') String get districtName; String get name;
/// Create a copy of ShopAreaDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopAreaDtoCopyWith<ShopAreaDto> get copyWith => _$ShopAreaDtoCopyWithImpl<ShopAreaDto>(this as ShopAreaDto, _$identity);

  /// Serializes this ShopAreaDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShopAreaDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopAreaDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.districtId, _this.districtId) || other.districtId == _this.districtId)&&(identical(other.districtName, _this.districtName) || other.districtName == _this.districtName)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShopAreaDto;
  return Object.hash(runtimeType,_this.id,_this.districtId,_this.districtName,_this.name);
}

@override
String toString() {
  final _this = this as ShopAreaDto;
  return 'ShopAreaDto(id: ${_this.id}, districtId: ${_this.districtId}, districtName: ${_this.districtName}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $ShopAreaDtoCopyWith<$Res>  {
  factory $ShopAreaDtoCopyWith(ShopAreaDto value, $Res Function(ShopAreaDto) _then) = _$ShopAreaDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'district_id') String districtId,@JsonKey(name: 'district_name') String districtName, String name
});




}
/// @nodoc
class _$ShopAreaDtoCopyWithImpl<$Res>
    implements $ShopAreaDtoCopyWith<$Res> {
  _$ShopAreaDtoCopyWithImpl(this._self, this._then);

  final ShopAreaDto _self;
  final $Res Function(ShopAreaDto) _then;

/// Create a copy of ShopAreaDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? districtId = null,Object? districtName = null,Object? name = null,}) {
  return _then(ShopAreaDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,districtId: null == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as String,districtName: null == districtName ? _self.districtName : districtName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ShopAreaDto].
extension ShopAreaDtoPatterns on ShopAreaDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopAreaDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopAreaDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopAreaDto value)  $default,){
final _that = this;
switch (_that) {
case _ShopAreaDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopAreaDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShopAreaDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'district_id')  String districtId, @JsonKey(name: 'district_name')  String districtName,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopAreaDto() when $default != null:
return $default(_that.id,_that.districtId,_that.districtName,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'district_id')  String districtId, @JsonKey(name: 'district_name')  String districtName,  String name)  $default,) {final _that = this;
switch (_that) {
case _ShopAreaDto():
return $default(_that.id,_that.districtId,_that.districtName,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'district_id')  String districtId, @JsonKey(name: 'district_name')  String districtName,  String name)?  $default,) {final _that = this;
switch (_that) {
case _ShopAreaDto() when $default != null:
return $default(_that.id,_that.districtId,_that.districtName,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopAreaDto implements ShopAreaDto {
  const _ShopAreaDto({required this.id, @JsonKey(name: 'district_id') required this.districtId, @JsonKey(name: 'district_name') required this.districtName, required this.name});
  factory _ShopAreaDto.fromJson(Map<String, dynamic> json) => _$ShopAreaDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'district_id') final  String districtId;
@override@JsonKey(name: 'district_name') final  String districtName;
@override final  String name;

/// Create a copy of ShopAreaDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopAreaDtoCopyWith<_ShopAreaDto> get copyWith => __$ShopAreaDtoCopyWithImpl<_ShopAreaDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopAreaDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopAreaDto&&(identical(other.id, id) || other.id == id)&&(identical(other.districtId, districtId) || other.districtId == districtId)&&(identical(other.districtName, districtName) || other.districtName == districtName)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,districtId,districtName,name);
}

@override
String toString() {
    return 'ShopAreaDto(id: $id, districtId: $districtId, districtName: $districtName, name: $name)';
}


}

/// @nodoc
abstract mixin class _$ShopAreaDtoCopyWith<$Res> implements $ShopAreaDtoCopyWith<$Res> {
  factory _$ShopAreaDtoCopyWith(_ShopAreaDto value, $Res Function(_ShopAreaDto) _then) = __$ShopAreaDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'district_id') String districtId,@JsonKey(name: 'district_name') String districtName, String name
});




}
/// @nodoc
class __$ShopAreaDtoCopyWithImpl<$Res>
    implements _$ShopAreaDtoCopyWith<$Res> {
  __$ShopAreaDtoCopyWithImpl(this._self, this._then);

  final _ShopAreaDto _self;
  final $Res Function(_ShopAreaDto) _then;

/// Create a copy of ShopAreaDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? districtId = null,Object? districtName = null,Object? name = null,}) {
  return _then(_ShopAreaDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,districtId: null == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as String,districtName: null == districtName ? _self.districtName : districtName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ShopCategoryDto {

 String get id; String get name; String get slug;
/// Create a copy of ShopCategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopCategoryDtoCopyWith<ShopCategoryDto> get copyWith => _$ShopCategoryDtoCopyWithImpl<ShopCategoryDto>(this as ShopCategoryDto, _$identity);

  /// Serializes this ShopCategoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShopCategoryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopCategoryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.slug, _this.slug) || other.slug == _this.slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShopCategoryDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.slug);
}

@override
String toString() {
  final _this = this as ShopCategoryDto;
  return 'ShopCategoryDto(id: ${_this.id}, name: ${_this.name}, slug: ${_this.slug})';
}


}

/// @nodoc
abstract mixin class $ShopCategoryDtoCopyWith<$Res>  {
  factory $ShopCategoryDtoCopyWith(ShopCategoryDto value, $Res Function(ShopCategoryDto) _then) = _$ShopCategoryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug
});




}
/// @nodoc
class _$ShopCategoryDtoCopyWithImpl<$Res>
    implements $ShopCategoryDtoCopyWith<$Res> {
  _$ShopCategoryDtoCopyWithImpl(this._self, this._then);

  final ShopCategoryDto _self;
  final $Res Function(ShopCategoryDto) _then;

/// Create a copy of ShopCategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,}) {
  return _then(ShopCategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ShopCategoryDto].
extension ShopCategoryDtoPatterns on ShopCategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopCategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopCategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopCategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _ShopCategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopCategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShopCategoryDto() when $default != null:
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
case _ShopCategoryDto() when $default != null:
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
case _ShopCategoryDto():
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
case _ShopCategoryDto() when $default != null:
return $default(_that.id,_that.name,_that.slug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopCategoryDto implements ShopCategoryDto {
  const _ShopCategoryDto({required this.id, required this.name, required this.slug});
  factory _ShopCategoryDto.fromJson(Map<String, dynamic> json) => _$ShopCategoryDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;

/// Create a copy of ShopCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopCategoryDtoCopyWith<_ShopCategoryDto> get copyWith => __$ShopCategoryDtoCopyWithImpl<_ShopCategoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopCategoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopCategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,slug);
}

@override
String toString() {
    return 'ShopCategoryDto(id: $id, name: $name, slug: $slug)';
}


}

/// @nodoc
abstract mixin class _$ShopCategoryDtoCopyWith<$Res> implements $ShopCategoryDtoCopyWith<$Res> {
  factory _$ShopCategoryDtoCopyWith(_ShopCategoryDto value, $Res Function(_ShopCategoryDto) _then) = __$ShopCategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug
});




}
/// @nodoc
class __$ShopCategoryDtoCopyWithImpl<$Res>
    implements _$ShopCategoryDtoCopyWith<$Res> {
  __$ShopCategoryDtoCopyWithImpl(this._self, this._then);

  final _ShopCategoryDto _self;
  final $Res Function(_ShopCategoryDto) _then;

/// Create a copy of ShopCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,}) {
  return _then(_ShopCategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ShopLocationDto {

 String get id; ShopAreaDto get area;@JsonKey(name: 'address_line') String? get addressLine; String? get landmark;@JsonKey(name: 'is_primary') bool get isPrimary;
/// Create a copy of ShopLocationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopLocationDtoCopyWith<ShopLocationDto> get copyWith => _$ShopLocationDtoCopyWithImpl<ShopLocationDto>(this as ShopLocationDto, _$identity);

  /// Serializes this ShopLocationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShopLocationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopLocationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.area, _this.area) || other.area == _this.area)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.isPrimary, _this.isPrimary) || other.isPrimary == _this.isPrimary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShopLocationDto;
  return Object.hash(runtimeType,_this.id,_this.area,_this.addressLine,_this.landmark,_this.isPrimary);
}

@override
String toString() {
  final _this = this as ShopLocationDto;
  return 'ShopLocationDto(id: ${_this.id}, area: ${_this.area}, addressLine: ${_this.addressLine}, landmark: ${_this.landmark}, isPrimary: ${_this.isPrimary})';
}


}

/// @nodoc
abstract mixin class $ShopLocationDtoCopyWith<$Res>  {
  factory $ShopLocationDtoCopyWith(ShopLocationDto value, $Res Function(ShopLocationDto) _then) = _$ShopLocationDtoCopyWithImpl;
@useResult
$Res call({
 String id, ShopAreaDto area,@JsonKey(name: 'address_line') String? addressLine, String? landmark,@JsonKey(name: 'is_primary') bool isPrimary
});


$ShopAreaDtoCopyWith<$Res> get area;

}
/// @nodoc
class _$ShopLocationDtoCopyWithImpl<$Res>
    implements $ShopLocationDtoCopyWith<$Res> {
  _$ShopLocationDtoCopyWithImpl(this._self, this._then);

  final ShopLocationDto _self;
  final $Res Function(ShopLocationDto) _then;

/// Create a copy of ShopLocationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? area = null,Object? addressLine = freezed,Object? landmark = freezed,Object? isPrimary = null,}) {
  return _then(ShopLocationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as ShopAreaDto,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,isPrimary: null == isPrimary ? _self.isPrimary : isPrimary // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ShopLocationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopAreaDtoCopyWith<$Res> get area {
  
  return $ShopAreaDtoCopyWith<$Res>(_self.area, (value) {
    return _then(_self.copyWith(area: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShopLocationDto].
extension ShopLocationDtoPatterns on ShopLocationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopLocationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopLocationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopLocationDto value)  $default,){
final _that = this;
switch (_that) {
case _ShopLocationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopLocationDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShopLocationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ShopAreaDto area, @JsonKey(name: 'address_line')  String? addressLine,  String? landmark, @JsonKey(name: 'is_primary')  bool isPrimary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopLocationDto() when $default != null:
return $default(_that.id,_that.area,_that.addressLine,_that.landmark,_that.isPrimary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ShopAreaDto area, @JsonKey(name: 'address_line')  String? addressLine,  String? landmark, @JsonKey(name: 'is_primary')  bool isPrimary)  $default,) {final _that = this;
switch (_that) {
case _ShopLocationDto():
return $default(_that.id,_that.area,_that.addressLine,_that.landmark,_that.isPrimary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ShopAreaDto area, @JsonKey(name: 'address_line')  String? addressLine,  String? landmark, @JsonKey(name: 'is_primary')  bool isPrimary)?  $default,) {final _that = this;
switch (_that) {
case _ShopLocationDto() when $default != null:
return $default(_that.id,_that.area,_that.addressLine,_that.landmark,_that.isPrimary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopLocationDto implements ShopLocationDto {
  const _ShopLocationDto({required this.id, required this.area, @JsonKey(name: 'address_line') this.addressLine, this.landmark, @JsonKey(name: 'is_primary') required this.isPrimary});
  factory _ShopLocationDto.fromJson(Map<String, dynamic> json) => _$ShopLocationDtoFromJson(json);

@override final  String id;
@override final  ShopAreaDto area;
@override@JsonKey(name: 'address_line') final  String? addressLine;
@override final  String? landmark;
@override@JsonKey(name: 'is_primary') final  bool isPrimary;

/// Create a copy of ShopLocationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopLocationDtoCopyWith<_ShopLocationDto> get copyWith => __$ShopLocationDtoCopyWithImpl<_ShopLocationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopLocationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopLocationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.area, area) || other.area == area)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.landmark, landmark) || other.landmark == landmark)&&(identical(other.isPrimary, isPrimary) || other.isPrimary == isPrimary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,area,addressLine,landmark,isPrimary);
}

@override
String toString() {
    return 'ShopLocationDto(id: $id, area: $area, addressLine: $addressLine, landmark: $landmark, isPrimary: $isPrimary)';
}


}

/// @nodoc
abstract mixin class _$ShopLocationDtoCopyWith<$Res> implements $ShopLocationDtoCopyWith<$Res> {
  factory _$ShopLocationDtoCopyWith(_ShopLocationDto value, $Res Function(_ShopLocationDto) _then) = __$ShopLocationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, ShopAreaDto area,@JsonKey(name: 'address_line') String? addressLine, String? landmark,@JsonKey(name: 'is_primary') bool isPrimary
});


@override $ShopAreaDtoCopyWith<$Res> get area;

}
/// @nodoc
class __$ShopLocationDtoCopyWithImpl<$Res>
    implements _$ShopLocationDtoCopyWith<$Res> {
  __$ShopLocationDtoCopyWithImpl(this._self, this._then);

  final _ShopLocationDto _self;
  final $Res Function(_ShopLocationDto) _then;

/// Create a copy of ShopLocationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? area = null,Object? addressLine = freezed,Object? landmark = freezed,Object? isPrimary = null,}) {
  return _then(_ShopLocationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as ShopAreaDto,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,isPrimary: null == isPrimary ? _self.isPrimary : isPrimary // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ShopLocationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopAreaDtoCopyWith<$Res> get area {
  
  return $ShopAreaDtoCopyWith<$Res>(_self.area, (value) {
    return _then(_self.copyWith(area: value));
  });
}
}


/// @nodoc
mixin _$BusinessDto {

 String get id; String get name; String? get description; String get phone; String get status; ShopLocationDto? get location;@JsonKey(name: 'service_areas') List<ShopAreaDto> get serviceAreas;@JsonKey(name: 'repair_categories') List<ShopCategoryDto> get repairCategories;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;@JsonKey(name: 'approved_at') DateTime? get approvedAt;
/// Create a copy of BusinessDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessDtoCopyWith<BusinessDto> get copyWith => _$BusinessDtoCopyWithImpl<BusinessDto>(this as BusinessDto, _$identity);

  /// Serializes this BusinessDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BusinessDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.location, _this.location) || other.location == _this.location)&&const DeepCollectionEquality().equals(other.serviceAreas, _this.serviceAreas)&&const DeepCollectionEquality().equals(other.repairCategories, _this.repairCategories)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.approvedAt, _this.approvedAt) || other.approvedAt == _this.approvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BusinessDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.phone,_this.status,_this.location,const DeepCollectionEquality().hash(_this.serviceAreas),const DeepCollectionEquality().hash(_this.repairCategories),_this.createdAt,_this.updatedAt,_this.approvedAt);
}

@override
String toString() {
  final _this = this as BusinessDto;
  return 'BusinessDto(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, phone: ${_this.phone}, status: ${_this.status}, location: ${_this.location}, serviceAreas: ${_this.serviceAreas}, repairCategories: ${_this.repairCategories}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, approvedAt: ${_this.approvedAt})';
}


}

/// @nodoc
abstract mixin class $BusinessDtoCopyWith<$Res>  {
  factory $BusinessDtoCopyWith(BusinessDto value, $Res Function(BusinessDto) _then) = _$BusinessDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String phone, String status, ShopLocationDto? location,@JsonKey(name: 'service_areas') List<ShopAreaDto> serviceAreas,@JsonKey(name: 'repair_categories') List<ShopCategoryDto> repairCategories,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'approved_at') DateTime? approvedAt
});


$ShopLocationDtoCopyWith<$Res>? get location;

}
/// @nodoc
class _$BusinessDtoCopyWithImpl<$Res>
    implements $BusinessDtoCopyWith<$Res> {
  _$BusinessDtoCopyWithImpl(this._self, this._then);

  final BusinessDto _self;
  final $Res Function(BusinessDto) _then;

/// Create a copy of BusinessDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? phone = null,Object? status = null,Object? location = freezed,Object? serviceAreas = null,Object? repairCategories = null,Object? createdAt = null,Object? updatedAt = null,Object? approvedAt = freezed,}) {
  return _then(BusinessDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as ShopLocationDto?,serviceAreas: null == serviceAreas ? _self.serviceAreas : serviceAreas // ignore: cast_nullable_to_non_nullable
as List<ShopAreaDto>,repairCategories: null == repairCategories ? _self.repairCategories : repairCategories // ignore: cast_nullable_to_non_nullable
as List<ShopCategoryDto>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of BusinessDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopLocationDtoCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $ShopLocationDtoCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// Adds pattern-matching-related methods to [BusinessDto].
extension BusinessDtoPatterns on BusinessDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusinessDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusinessDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusinessDto value)  $default,){
final _that = this;
switch (_that) {
case _BusinessDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusinessDto value)?  $default,){
final _that = this;
switch (_that) {
case _BusinessDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String phone,  String status,  ShopLocationDto? location, @JsonKey(name: 'service_areas')  List<ShopAreaDto> serviceAreas, @JsonKey(name: 'repair_categories')  List<ShopCategoryDto> repairCategories, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'approved_at')  DateTime? approvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusinessDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.phone,_that.status,_that.location,_that.serviceAreas,_that.repairCategories,_that.createdAt,_that.updatedAt,_that.approvedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String phone,  String status,  ShopLocationDto? location, @JsonKey(name: 'service_areas')  List<ShopAreaDto> serviceAreas, @JsonKey(name: 'repair_categories')  List<ShopCategoryDto> repairCategories, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'approved_at')  DateTime? approvedAt)  $default,) {final _that = this;
switch (_that) {
case _BusinessDto():
return $default(_that.id,_that.name,_that.description,_that.phone,_that.status,_that.location,_that.serviceAreas,_that.repairCategories,_that.createdAt,_that.updatedAt,_that.approvedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String phone,  String status,  ShopLocationDto? location, @JsonKey(name: 'service_areas')  List<ShopAreaDto> serviceAreas, @JsonKey(name: 'repair_categories')  List<ShopCategoryDto> repairCategories, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'approved_at')  DateTime? approvedAt)?  $default,) {final _that = this;
switch (_that) {
case _BusinessDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.phone,_that.status,_that.location,_that.serviceAreas,_that.repairCategories,_that.createdAt,_that.updatedAt,_that.approvedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BusinessDto implements BusinessDto {
  const _BusinessDto({required this.id, required this.name, this.description, required this.phone, required this.status, this.location, @JsonKey(name: 'service_areas')  List<ShopAreaDto> serviceAreas = const <ShopAreaDto>[], @JsonKey(name: 'repair_categories')  List<ShopCategoryDto> repairCategories = const <ShopCategoryDto>[], @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'approved_at') this.approvedAt}): _serviceAreas = serviceAreas,_repairCategories = repairCategories;
  factory _BusinessDto.fromJson(Map<String, dynamic> json) => _$BusinessDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String phone;
@override final  String status;
@override final  ShopLocationDto? location;
 final  List<ShopAreaDto> _serviceAreas;
@override@JsonKey(name: 'service_areas') List<ShopAreaDto> get serviceAreas {
  if (_serviceAreas is EqualUnmodifiableListView) return _serviceAreas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceAreas);
}

 final  List<ShopCategoryDto> _repairCategories;
@override@JsonKey(name: 'repair_categories') List<ShopCategoryDto> get repairCategories {
  if (_repairCategories is EqualUnmodifiableListView) return _repairCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_repairCategories);
}

@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override@JsonKey(name: 'approved_at') final  DateTime? approvedAt;

/// Create a copy of BusinessDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusinessDtoCopyWith<_BusinessDto> get copyWith => __$BusinessDtoCopyWithImpl<_BusinessDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BusinessDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusinessDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.status, status) || other.status == status)&&(identical(other.location, location) || other.location == location)&&const DeepCollectionEquality().equals(other.serviceAreas, _serviceAreas)&&const DeepCollectionEquality().equals(other.repairCategories, _repairCategories)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,phone,status,location,const DeepCollectionEquality().hash(_serviceAreas),const DeepCollectionEquality().hash(_repairCategories),createdAt,updatedAt,approvedAt);
}

@override
String toString() {
    return 'BusinessDto(id: $id, name: $name, description: $description, phone: $phone, status: $status, location: $location, serviceAreas: $serviceAreas, repairCategories: $repairCategories, createdAt: $createdAt, updatedAt: $updatedAt, approvedAt: $approvedAt)';
}


}

/// @nodoc
abstract mixin class _$BusinessDtoCopyWith<$Res> implements $BusinessDtoCopyWith<$Res> {
  factory _$BusinessDtoCopyWith(_BusinessDto value, $Res Function(_BusinessDto) _then) = __$BusinessDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String phone, String status, ShopLocationDto? location,@JsonKey(name: 'service_areas') List<ShopAreaDto> serviceAreas,@JsonKey(name: 'repair_categories') List<ShopCategoryDto> repairCategories,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'approved_at') DateTime? approvedAt
});


@override $ShopLocationDtoCopyWith<$Res>? get location;

}
/// @nodoc
class __$BusinessDtoCopyWithImpl<$Res>
    implements _$BusinessDtoCopyWith<$Res> {
  __$BusinessDtoCopyWithImpl(this._self, this._then);

  final _BusinessDto _self;
  final $Res Function(_BusinessDto) _then;

/// Create a copy of BusinessDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? phone = null,Object? status = null,Object? location = freezed,Object? serviceAreas = null,Object? repairCategories = null,Object? createdAt = null,Object? updatedAt = null,Object? approvedAt = freezed,}) {
  return _then(_BusinessDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as ShopLocationDto?,serviceAreas: null == serviceAreas ? _self._serviceAreas : serviceAreas // ignore: cast_nullable_to_non_nullable
as List<ShopAreaDto>,repairCategories: null == repairCategories ? _self._repairCategories : repairCategories // ignore: cast_nullable_to_non_nullable
as List<ShopCategoryDto>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of BusinessDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopLocationDtoCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $ShopLocationDtoCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// @nodoc
mixin _$ShopRequestDto {

 String get id; String get status;@JsonKey(name: 'device_model') RequestDeviceDto? get deviceModel;@JsonKey(name: 'custom_device_label') String? get customDeviceLabel;@JsonKey(name: 'repair_category') RequestCategoryDto? get repairCategory; String? get description; RequestAreaDto? get area; List<RequestImageDto> get images;@JsonKey(name: 'image_count') int get imageCount;@JsonKey(name: 'submitted_at') DateTime? get submittedAt;@JsonKey(name: 'expires_at') DateTime? get expiresAt;
/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopRequestDtoCopyWith<ShopRequestDto> get copyWith => _$ShopRequestDtoCopyWithImpl<ShopRequestDto>(this as ShopRequestDto, _$identity);

  /// Serializes this ShopRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShopRequestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopRequestDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.deviceModel, _this.deviceModel) || other.deviceModel == _this.deviceModel)&&(identical(other.customDeviceLabel, _this.customDeviceLabel) || other.customDeviceLabel == _this.customDeviceLabel)&&(identical(other.repairCategory, _this.repairCategory) || other.repairCategory == _this.repairCategory)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.area, _this.area) || other.area == _this.area)&&const DeepCollectionEquality().equals(other.images, _this.images)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShopRequestDto;
  return Object.hash(runtimeType,_this.id,_this.status,_this.deviceModel,_this.customDeviceLabel,_this.repairCategory,_this.description,_this.area,const DeepCollectionEquality().hash(_this.images),_this.imageCount,_this.submittedAt,_this.expiresAt);
}

@override
String toString() {
  final _this = this as ShopRequestDto;
  return 'ShopRequestDto(id: ${_this.id}, status: ${_this.status}, deviceModel: ${_this.deviceModel}, customDeviceLabel: ${_this.customDeviceLabel}, repairCategory: ${_this.repairCategory}, description: ${_this.description}, area: ${_this.area}, images: ${_this.images}, imageCount: ${_this.imageCount}, submittedAt: ${_this.submittedAt}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $ShopRequestDtoCopyWith<$Res>  {
  factory $ShopRequestDtoCopyWith(ShopRequestDto value, $Res Function(ShopRequestDto) _then) = _$ShopRequestDtoCopyWithImpl;
@useResult
$Res call({
 String id, String status,@JsonKey(name: 'device_model') RequestDeviceDto? deviceModel,@JsonKey(name: 'custom_device_label') String? customDeviceLabel,@JsonKey(name: 'repair_category') RequestCategoryDto? repairCategory, String? description, RequestAreaDto? area, List<RequestImageDto> images,@JsonKey(name: 'image_count') int imageCount,@JsonKey(name: 'submitted_at') DateTime? submittedAt,@JsonKey(name: 'expires_at') DateTime? expiresAt
});


$RequestDeviceDtoCopyWith<$Res>? get deviceModel;$RequestCategoryDtoCopyWith<$Res>? get repairCategory;$RequestAreaDtoCopyWith<$Res>? get area;

}
/// @nodoc
class _$ShopRequestDtoCopyWithImpl<$Res>
    implements $ShopRequestDtoCopyWith<$Res> {
  _$ShopRequestDtoCopyWithImpl(this._self, this._then);

  final ShopRequestDto _self;
  final $Res Function(ShopRequestDto) _then;

/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? deviceModel = freezed,Object? customDeviceLabel = freezed,Object? repairCategory = freezed,Object? description = freezed,Object? area = freezed,Object? images = null,Object? imageCount = null,Object? submittedAt = freezed,Object? expiresAt = freezed,}) {
  return _then(ShopRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as RequestDeviceDto?,customDeviceLabel: freezed == customDeviceLabel ? _self.customDeviceLabel : customDeviceLabel // ignore: cast_nullable_to_non_nullable
as String?,repairCategory: freezed == repairCategory ? _self.repairCategory : repairCategory // ignore: cast_nullable_to_non_nullable
as RequestCategoryDto?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as RequestAreaDto?,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<RequestImageDto>,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestDeviceDtoCopyWith<$Res>? get deviceModel {
    if (_self.deviceModel == null) {
    return null;
  }

  return $RequestDeviceDtoCopyWith<$Res>(_self.deviceModel!, (value) {
    return _then(_self.copyWith(deviceModel: value));
  });
}/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestCategoryDtoCopyWith<$Res>? get repairCategory {
    if (_self.repairCategory == null) {
    return null;
  }

  return $RequestCategoryDtoCopyWith<$Res>(_self.repairCategory!, (value) {
    return _then(_self.copyWith(repairCategory: value));
  });
}/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestAreaDtoCopyWith<$Res>? get area {
    if (_self.area == null) {
    return null;
  }

  return $RequestAreaDtoCopyWith<$Res>(_self.area!, (value) {
    return _then(_self.copyWith(area: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShopRequestDto].
extension ShopRequestDtoPatterns on ShopRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _ShopRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShopRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String status, @JsonKey(name: 'device_model')  RequestDeviceDto? deviceModel, @JsonKey(name: 'custom_device_label')  String? customDeviceLabel, @JsonKey(name: 'repair_category')  RequestCategoryDto? repairCategory,  String? description,  RequestAreaDto? area,  List<RequestImageDto> images, @JsonKey(name: 'image_count')  int imageCount, @JsonKey(name: 'submitted_at')  DateTime? submittedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopRequestDto() when $default != null:
return $default(_that.id,_that.status,_that.deviceModel,_that.customDeviceLabel,_that.repairCategory,_that.description,_that.area,_that.images,_that.imageCount,_that.submittedAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String status, @JsonKey(name: 'device_model')  RequestDeviceDto? deviceModel, @JsonKey(name: 'custom_device_label')  String? customDeviceLabel, @JsonKey(name: 'repair_category')  RequestCategoryDto? repairCategory,  String? description,  RequestAreaDto? area,  List<RequestImageDto> images, @JsonKey(name: 'image_count')  int imageCount, @JsonKey(name: 'submitted_at')  DateTime? submittedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)  $default,) {final _that = this;
switch (_that) {
case _ShopRequestDto():
return $default(_that.id,_that.status,_that.deviceModel,_that.customDeviceLabel,_that.repairCategory,_that.description,_that.area,_that.images,_that.imageCount,_that.submittedAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String status, @JsonKey(name: 'device_model')  RequestDeviceDto? deviceModel, @JsonKey(name: 'custom_device_label')  String? customDeviceLabel, @JsonKey(name: 'repair_category')  RequestCategoryDto? repairCategory,  String? description,  RequestAreaDto? area,  List<RequestImageDto> images, @JsonKey(name: 'image_count')  int imageCount, @JsonKey(name: 'submitted_at')  DateTime? submittedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _ShopRequestDto() when $default != null:
return $default(_that.id,_that.status,_that.deviceModel,_that.customDeviceLabel,_that.repairCategory,_that.description,_that.area,_that.images,_that.imageCount,_that.submittedAt,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopRequestDto implements ShopRequestDto {
  const _ShopRequestDto({required this.id, required this.status, @JsonKey(name: 'device_model') this.deviceModel, @JsonKey(name: 'custom_device_label') this.customDeviceLabel, @JsonKey(name: 'repair_category') this.repairCategory, this.description, this.area,  List<RequestImageDto> images = const <RequestImageDto>[], @JsonKey(name: 'image_count') this.imageCount = 0, @JsonKey(name: 'submitted_at') this.submittedAt, @JsonKey(name: 'expires_at') this.expiresAt}): _images = images;
  factory _ShopRequestDto.fromJson(Map<String, dynamic> json) => _$ShopRequestDtoFromJson(json);

@override final  String id;
@override final  String status;
@override@JsonKey(name: 'device_model') final  RequestDeviceDto? deviceModel;
@override@JsonKey(name: 'custom_device_label') final  String? customDeviceLabel;
@override@JsonKey(name: 'repair_category') final  RequestCategoryDto? repairCategory;
@override final  String? description;
@override final  RequestAreaDto? area;
 final  List<RequestImageDto> _images;
@override@JsonKey() List<RequestImageDto> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

@override@JsonKey(name: 'image_count') final  int imageCount;
@override@JsonKey(name: 'submitted_at') final  DateTime? submittedAt;
@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;

/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopRequestDtoCopyWith<_ShopRequestDto> get copyWith => __$ShopRequestDtoCopyWithImpl<_ShopRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopRequestDto&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.deviceModel, deviceModel) || other.deviceModel == deviceModel)&&(identical(other.customDeviceLabel, customDeviceLabel) || other.customDeviceLabel == customDeviceLabel)&&(identical(other.repairCategory, repairCategory) || other.repairCategory == repairCategory)&&(identical(other.description, description) || other.description == description)&&(identical(other.area, area) || other.area == area)&&const DeepCollectionEquality().equals(other.images, _images)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,deviceModel,customDeviceLabel,repairCategory,description,area,const DeepCollectionEquality().hash(_images),imageCount,submittedAt,expiresAt);
}

@override
String toString() {
    return 'ShopRequestDto(id: $id, status: $status, deviceModel: $deviceModel, customDeviceLabel: $customDeviceLabel, repairCategory: $repairCategory, description: $description, area: $area, images: $images, imageCount: $imageCount, submittedAt: $submittedAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$ShopRequestDtoCopyWith<$Res> implements $ShopRequestDtoCopyWith<$Res> {
  factory _$ShopRequestDtoCopyWith(_ShopRequestDto value, $Res Function(_ShopRequestDto) _then) = __$ShopRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String status,@JsonKey(name: 'device_model') RequestDeviceDto? deviceModel,@JsonKey(name: 'custom_device_label') String? customDeviceLabel,@JsonKey(name: 'repair_category') RequestCategoryDto? repairCategory, String? description, RequestAreaDto? area, List<RequestImageDto> images,@JsonKey(name: 'image_count') int imageCount,@JsonKey(name: 'submitted_at') DateTime? submittedAt,@JsonKey(name: 'expires_at') DateTime? expiresAt
});


@override $RequestDeviceDtoCopyWith<$Res>? get deviceModel;@override $RequestCategoryDtoCopyWith<$Res>? get repairCategory;@override $RequestAreaDtoCopyWith<$Res>? get area;

}
/// @nodoc
class __$ShopRequestDtoCopyWithImpl<$Res>
    implements _$ShopRequestDtoCopyWith<$Res> {
  __$ShopRequestDtoCopyWithImpl(this._self, this._then);

  final _ShopRequestDto _self;
  final $Res Function(_ShopRequestDto) _then;

/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? deviceModel = freezed,Object? customDeviceLabel = freezed,Object? repairCategory = freezed,Object? description = freezed,Object? area = freezed,Object? images = null,Object? imageCount = null,Object? submittedAt = freezed,Object? expiresAt = freezed,}) {
  return _then(_ShopRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as RequestDeviceDto?,customDeviceLabel: freezed == customDeviceLabel ? _self.customDeviceLabel : customDeviceLabel // ignore: cast_nullable_to_non_nullable
as String?,repairCategory: freezed == repairCategory ? _self.repairCategory : repairCategory // ignore: cast_nullable_to_non_nullable
as RequestCategoryDto?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as RequestAreaDto?,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<RequestImageDto>,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestDeviceDtoCopyWith<$Res>? get deviceModel {
    if (_self.deviceModel == null) {
    return null;
  }

  return $RequestDeviceDtoCopyWith<$Res>(_self.deviceModel!, (value) {
    return _then(_self.copyWith(deviceModel: value));
  });
}/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestCategoryDtoCopyWith<$Res>? get repairCategory {
    if (_self.repairCategory == null) {
    return null;
  }

  return $RequestCategoryDtoCopyWith<$Res>(_self.repairCategory!, (value) {
    return _then(_self.copyWith(repairCategory: value));
  });
}/// Create a copy of ShopRequestDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestAreaDtoCopyWith<$Res>? get area {
    if (_self.area == null) {
    return null;
  }

  return $RequestAreaDtoCopyWith<$Res>(_self.area!, (value) {
    return _then(_self.copyWith(area: value));
  });
}
}


/// @nodoc
mixin _$ShopRequestListDto {

 List<ShopRequestDto> get items; int get total; int get limit; int get offset;
/// Create a copy of ShopRequestListDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopRequestListDtoCopyWith<ShopRequestListDto> get copyWith => _$ShopRequestListDtoCopyWithImpl<ShopRequestListDto>(this as ShopRequestListDto, _$identity);

  /// Serializes this ShopRequestListDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShopRequestListDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopRequestListDto&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShopRequestListDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.total,_this.limit,_this.offset);
}

@override
String toString() {
  final _this = this as ShopRequestListDto;
  return 'ShopRequestListDto(items: ${_this.items}, total: ${_this.total}, limit: ${_this.limit}, offset: ${_this.offset})';
}


}

/// @nodoc
abstract mixin class $ShopRequestListDtoCopyWith<$Res>  {
  factory $ShopRequestListDtoCopyWith(ShopRequestListDto value, $Res Function(ShopRequestListDto) _then) = _$ShopRequestListDtoCopyWithImpl;
@useResult
$Res call({
 List<ShopRequestDto> items, int total, int limit, int offset
});




}
/// @nodoc
class _$ShopRequestListDtoCopyWithImpl<$Res>
    implements $ShopRequestListDtoCopyWith<$Res> {
  _$ShopRequestListDtoCopyWithImpl(this._self, this._then);

  final ShopRequestListDto _self;
  final $Res Function(ShopRequestListDto) _then;

/// Create a copy of ShopRequestListDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(ShopRequestListDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ShopRequestDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ShopRequestListDto].
extension ShopRequestListDtoPatterns on ShopRequestListDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopRequestListDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopRequestListDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopRequestListDto value)  $default,){
final _that = this;
switch (_that) {
case _ShopRequestListDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopRequestListDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShopRequestListDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ShopRequestDto> items,  int total,  int limit,  int offset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopRequestListDto() when $default != null:
return $default(_that.items,_that.total,_that.limit,_that.offset);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ShopRequestDto> items,  int total,  int limit,  int offset)  $default,) {final _that = this;
switch (_that) {
case _ShopRequestListDto():
return $default(_that.items,_that.total,_that.limit,_that.offset);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ShopRequestDto> items,  int total,  int limit,  int offset)?  $default,) {final _that = this;
switch (_that) {
case _ShopRequestListDto() when $default != null:
return $default(_that.items,_that.total,_that.limit,_that.offset);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopRequestListDto implements ShopRequestListDto {
  const _ShopRequestListDto({required  List<ShopRequestDto> items, required this.total, required this.limit, required this.offset}): _items = items;
  factory _ShopRequestListDto.fromJson(Map<String, dynamic> json) => _$ShopRequestListDtoFromJson(json);

 final  List<ShopRequestDto> _items;
@override List<ShopRequestDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int total;
@override final  int limit;
@override final  int offset;

/// Create a copy of ShopRequestListDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopRequestListDtoCopyWith<_ShopRequestListDto> get copyWith => __$ShopRequestListDtoCopyWithImpl<_ShopRequestListDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopRequestListDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopRequestListDto&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),total,limit,offset);
}

@override
String toString() {
    return 'ShopRequestListDto(items: $items, total: $total, limit: $limit, offset: $offset)';
}


}

/// @nodoc
abstract mixin class _$ShopRequestListDtoCopyWith<$Res> implements $ShopRequestListDtoCopyWith<$Res> {
  factory _$ShopRequestListDtoCopyWith(_ShopRequestListDto value, $Res Function(_ShopRequestListDto) _then) = __$ShopRequestListDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ShopRequestDto> items, int total, int limit, int offset
});




}
/// @nodoc
class __$ShopRequestListDtoCopyWithImpl<$Res>
    implements _$ShopRequestListDtoCopyWith<$Res> {
  __$ShopRequestListDtoCopyWithImpl(this._self, this._then);

  final _ShopRequestListDto _self;
  final $Res Function(_ShopRequestListDto) _then;

/// Create a copy of ShopRequestListDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(_ShopRequestListDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ShopRequestDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
