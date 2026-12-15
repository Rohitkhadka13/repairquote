// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestDeviceDto {

 String get id;@JsonKey(name: 'brand_id') String get brandId;@JsonKey(name: 'brand_name') String get brandName; String get name;@JsonKey(name: 'release_year') int? get releaseYear;
/// Create a copy of RequestDeviceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestDeviceDtoCopyWith<RequestDeviceDto> get copyWith => _$RequestDeviceDtoCopyWithImpl<RequestDeviceDto>(this as RequestDeviceDto, _$identity);

  /// Serializes this RequestDeviceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RequestDeviceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestDeviceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.brandId, _this.brandId) || other.brandId == _this.brandId)&&(identical(other.brandName, _this.brandName) || other.brandName == _this.brandName)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.releaseYear, _this.releaseYear) || other.releaseYear == _this.releaseYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RequestDeviceDto;
  return Object.hash(runtimeType,_this.id,_this.brandId,_this.brandName,_this.name,_this.releaseYear);
}

@override
String toString() {
  final _this = this as RequestDeviceDto;
  return 'RequestDeviceDto(id: ${_this.id}, brandId: ${_this.brandId}, brandName: ${_this.brandName}, name: ${_this.name}, releaseYear: ${_this.releaseYear})';
}


}

/// @nodoc
abstract mixin class $RequestDeviceDtoCopyWith<$Res>  {
  factory $RequestDeviceDtoCopyWith(RequestDeviceDto value, $Res Function(RequestDeviceDto) _then) = _$RequestDeviceDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'brand_id') String brandId,@JsonKey(name: 'brand_name') String brandName, String name,@JsonKey(name: 'release_year') int? releaseYear
});




}
/// @nodoc
class _$RequestDeviceDtoCopyWithImpl<$Res>
    implements $RequestDeviceDtoCopyWith<$Res> {
  _$RequestDeviceDtoCopyWithImpl(this._self, this._then);

  final RequestDeviceDto _self;
  final $Res Function(RequestDeviceDto) _then;

/// Create a copy of RequestDeviceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? brandId = null,Object? brandName = null,Object? name = null,Object? releaseYear = freezed,}) {
  return _then(RequestDeviceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,brandId: null == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String,brandName: null == brandName ? _self.brandName : brandName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,releaseYear: freezed == releaseYear ? _self.releaseYear : releaseYear // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RequestDeviceDto].
extension RequestDeviceDtoPatterns on RequestDeviceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestDeviceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestDeviceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestDeviceDto value)  $default,){
final _that = this;
switch (_that) {
case _RequestDeviceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestDeviceDto value)?  $default,){
final _that = this;
switch (_that) {
case _RequestDeviceDto() when $default != null:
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
case _RequestDeviceDto() when $default != null:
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
case _RequestDeviceDto():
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
case _RequestDeviceDto() when $default != null:
return $default(_that.id,_that.brandId,_that.brandName,_that.name,_that.releaseYear);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RequestDeviceDto implements RequestDeviceDto {
  const _RequestDeviceDto({required this.id, @JsonKey(name: 'brand_id') required this.brandId, @JsonKey(name: 'brand_name') required this.brandName, required this.name, @JsonKey(name: 'release_year') this.releaseYear});
  factory _RequestDeviceDto.fromJson(Map<String, dynamic> json) => _$RequestDeviceDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'brand_id') final  String brandId;
@override@JsonKey(name: 'brand_name') final  String brandName;
@override final  String name;
@override@JsonKey(name: 'release_year') final  int? releaseYear;

/// Create a copy of RequestDeviceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestDeviceDtoCopyWith<_RequestDeviceDto> get copyWith => __$RequestDeviceDtoCopyWithImpl<_RequestDeviceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestDeviceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestDeviceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.brandId, brandId) || other.brandId == brandId)&&(identical(other.brandName, brandName) || other.brandName == brandName)&&(identical(other.name, name) || other.name == name)&&(identical(other.releaseYear, releaseYear) || other.releaseYear == releaseYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,brandId,brandName,name,releaseYear);
}

@override
String toString() {
    return 'RequestDeviceDto(id: $id, brandId: $brandId, brandName: $brandName, name: $name, releaseYear: $releaseYear)';
}


}

/// @nodoc
abstract mixin class _$RequestDeviceDtoCopyWith<$Res> implements $RequestDeviceDtoCopyWith<$Res> {
  factory _$RequestDeviceDtoCopyWith(_RequestDeviceDto value, $Res Function(_RequestDeviceDto) _then) = __$RequestDeviceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'brand_id') String brandId,@JsonKey(name: 'brand_name') String brandName, String name,@JsonKey(name: 'release_year') int? releaseYear
});




}
/// @nodoc
class __$RequestDeviceDtoCopyWithImpl<$Res>
    implements _$RequestDeviceDtoCopyWith<$Res> {
  __$RequestDeviceDtoCopyWithImpl(this._self, this._then);

  final _RequestDeviceDto _self;
  final $Res Function(_RequestDeviceDto) _then;

/// Create a copy of RequestDeviceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? brandId = null,Object? brandName = null,Object? name = null,Object? releaseYear = freezed,}) {
  return _then(_RequestDeviceDto(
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
mixin _$RequestCategoryDto {

 String get id; String get name; String get slug;
/// Create a copy of RequestCategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestCategoryDtoCopyWith<RequestCategoryDto> get copyWith => _$RequestCategoryDtoCopyWithImpl<RequestCategoryDto>(this as RequestCategoryDto, _$identity);

  /// Serializes this RequestCategoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RequestCategoryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCategoryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.slug, _this.slug) || other.slug == _this.slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RequestCategoryDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.slug);
}

@override
String toString() {
  final _this = this as RequestCategoryDto;
  return 'RequestCategoryDto(id: ${_this.id}, name: ${_this.name}, slug: ${_this.slug})';
}


}

/// @nodoc
abstract mixin class $RequestCategoryDtoCopyWith<$Res>  {
  factory $RequestCategoryDtoCopyWith(RequestCategoryDto value, $Res Function(RequestCategoryDto) _then) = _$RequestCategoryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug
});




}
/// @nodoc
class _$RequestCategoryDtoCopyWithImpl<$Res>
    implements $RequestCategoryDtoCopyWith<$Res> {
  _$RequestCategoryDtoCopyWithImpl(this._self, this._then);

  final RequestCategoryDto _self;
  final $Res Function(RequestCategoryDto) _then;

/// Create a copy of RequestCategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,}) {
  return _then(RequestCategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RequestCategoryDto].
extension RequestCategoryDtoPatterns on RequestCategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestCategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestCategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestCategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _RequestCategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestCategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _RequestCategoryDto() when $default != null:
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
case _RequestCategoryDto() when $default != null:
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
case _RequestCategoryDto():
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
case _RequestCategoryDto() when $default != null:
return $default(_that.id,_that.name,_that.slug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RequestCategoryDto implements RequestCategoryDto {
  const _RequestCategoryDto({required this.id, required this.name, required this.slug});
  factory _RequestCategoryDto.fromJson(Map<String, dynamic> json) => _$RequestCategoryDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;

/// Create a copy of RequestCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestCategoryDtoCopyWith<_RequestCategoryDto> get copyWith => __$RequestCategoryDtoCopyWithImpl<_RequestCategoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestCategoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestCategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,slug);
}

@override
String toString() {
    return 'RequestCategoryDto(id: $id, name: $name, slug: $slug)';
}


}

/// @nodoc
abstract mixin class _$RequestCategoryDtoCopyWith<$Res> implements $RequestCategoryDtoCopyWith<$Res> {
  factory _$RequestCategoryDtoCopyWith(_RequestCategoryDto value, $Res Function(_RequestCategoryDto) _then) = __$RequestCategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug
});




}
/// @nodoc
class __$RequestCategoryDtoCopyWithImpl<$Res>
    implements _$RequestCategoryDtoCopyWith<$Res> {
  __$RequestCategoryDtoCopyWithImpl(this._self, this._then);

  final _RequestCategoryDto _self;
  final $Res Function(_RequestCategoryDto) _then;

/// Create a copy of RequestCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,}) {
  return _then(_RequestCategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RequestAreaDto {

 String get id;@JsonKey(name: 'district_id') String get districtId;@JsonKey(name: 'district_name') String get districtName; String get name;
/// Create a copy of RequestAreaDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestAreaDtoCopyWith<RequestAreaDto> get copyWith => _$RequestAreaDtoCopyWithImpl<RequestAreaDto>(this as RequestAreaDto, _$identity);

  /// Serializes this RequestAreaDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RequestAreaDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestAreaDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.districtId, _this.districtId) || other.districtId == _this.districtId)&&(identical(other.districtName, _this.districtName) || other.districtName == _this.districtName)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RequestAreaDto;
  return Object.hash(runtimeType,_this.id,_this.districtId,_this.districtName,_this.name);
}

@override
String toString() {
  final _this = this as RequestAreaDto;
  return 'RequestAreaDto(id: ${_this.id}, districtId: ${_this.districtId}, districtName: ${_this.districtName}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $RequestAreaDtoCopyWith<$Res>  {
  factory $RequestAreaDtoCopyWith(RequestAreaDto value, $Res Function(RequestAreaDto) _then) = _$RequestAreaDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'district_id') String districtId,@JsonKey(name: 'district_name') String districtName, String name
});




}
/// @nodoc
class _$RequestAreaDtoCopyWithImpl<$Res>
    implements $RequestAreaDtoCopyWith<$Res> {
  _$RequestAreaDtoCopyWithImpl(this._self, this._then);

  final RequestAreaDto _self;
  final $Res Function(RequestAreaDto) _then;

/// Create a copy of RequestAreaDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? districtId = null,Object? districtName = null,Object? name = null,}) {
  return _then(RequestAreaDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,districtId: null == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as String,districtName: null == districtName ? _self.districtName : districtName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RequestAreaDto].
extension RequestAreaDtoPatterns on RequestAreaDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestAreaDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestAreaDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestAreaDto value)  $default,){
final _that = this;
switch (_that) {
case _RequestAreaDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestAreaDto value)?  $default,){
final _that = this;
switch (_that) {
case _RequestAreaDto() when $default != null:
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
case _RequestAreaDto() when $default != null:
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
case _RequestAreaDto():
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
case _RequestAreaDto() when $default != null:
return $default(_that.id,_that.districtId,_that.districtName,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RequestAreaDto implements RequestAreaDto {
  const _RequestAreaDto({required this.id, @JsonKey(name: 'district_id') required this.districtId, @JsonKey(name: 'district_name') required this.districtName, required this.name});
  factory _RequestAreaDto.fromJson(Map<String, dynamic> json) => _$RequestAreaDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'district_id') final  String districtId;
@override@JsonKey(name: 'district_name') final  String districtName;
@override final  String name;

/// Create a copy of RequestAreaDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestAreaDtoCopyWith<_RequestAreaDto> get copyWith => __$RequestAreaDtoCopyWithImpl<_RequestAreaDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestAreaDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestAreaDto&&(identical(other.id, id) || other.id == id)&&(identical(other.districtId, districtId) || other.districtId == districtId)&&(identical(other.districtName, districtName) || other.districtName == districtName)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,districtId,districtName,name);
}

@override
String toString() {
    return 'RequestAreaDto(id: $id, districtId: $districtId, districtName: $districtName, name: $name)';
}


}

/// @nodoc
abstract mixin class _$RequestAreaDtoCopyWith<$Res> implements $RequestAreaDtoCopyWith<$Res> {
  factory _$RequestAreaDtoCopyWith(_RequestAreaDto value, $Res Function(_RequestAreaDto) _then) = __$RequestAreaDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'district_id') String districtId,@JsonKey(name: 'district_name') String districtName, String name
});




}
/// @nodoc
class __$RequestAreaDtoCopyWithImpl<$Res>
    implements _$RequestAreaDtoCopyWith<$Res> {
  __$RequestAreaDtoCopyWithImpl(this._self, this._then);

  final _RequestAreaDto _self;
  final $Res Function(_RequestAreaDto) _then;

/// Create a copy of RequestAreaDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? districtId = null,Object? districtName = null,Object? name = null,}) {
  return _then(_RequestAreaDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,districtId: null == districtId ? _self.districtId : districtId // ignore: cast_nullable_to_non_nullable
as String,districtName: null == districtName ? _self.districtName : districtName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RequestImageDto {

 String get id; String get url;@JsonKey(name: 'content_type') String get contentType;@JsonKey(name: 'byte_size') int get byteSize; int get width; int get height;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of RequestImageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestImageDtoCopyWith<RequestImageDto> get copyWith => _$RequestImageDtoCopyWithImpl<RequestImageDto>(this as RequestImageDto, _$identity);

  /// Serializes this RequestImageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RequestImageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestImageDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.byteSize, _this.byteSize) || other.byteSize == _this.byteSize)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RequestImageDto;
  return Object.hash(runtimeType,_this.id,_this.url,_this.contentType,_this.byteSize,_this.width,_this.height,_this.createdAt);
}

@override
String toString() {
  final _this = this as RequestImageDto;
  return 'RequestImageDto(id: ${_this.id}, url: ${_this.url}, contentType: ${_this.contentType}, byteSize: ${_this.byteSize}, width: ${_this.width}, height: ${_this.height}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $RequestImageDtoCopyWith<$Res>  {
  factory $RequestImageDtoCopyWith(RequestImageDto value, $Res Function(RequestImageDto) _then) = _$RequestImageDtoCopyWithImpl;
@useResult
$Res call({
 String id, String url,@JsonKey(name: 'content_type') String contentType,@JsonKey(name: 'byte_size') int byteSize, int width, int height,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$RequestImageDtoCopyWithImpl<$Res>
    implements $RequestImageDtoCopyWith<$Res> {
  _$RequestImageDtoCopyWithImpl(this._self, this._then);

  final RequestImageDto _self;
  final $Res Function(RequestImageDto) _then;

/// Create a copy of RequestImageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? url = null,Object? contentType = null,Object? byteSize = null,Object? width = null,Object? height = null,Object? createdAt = null,}) {
  return _then(RequestImageDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,byteSize: null == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [RequestImageDto].
extension RequestImageDtoPatterns on RequestImageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestImageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestImageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestImageDto value)  $default,){
final _that = this;
switch (_that) {
case _RequestImageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestImageDto value)?  $default,){
final _that = this;
switch (_that) {
case _RequestImageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String url, @JsonKey(name: 'content_type')  String contentType, @JsonKey(name: 'byte_size')  int byteSize,  int width,  int height, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestImageDto() when $default != null:
return $default(_that.id,_that.url,_that.contentType,_that.byteSize,_that.width,_that.height,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String url, @JsonKey(name: 'content_type')  String contentType, @JsonKey(name: 'byte_size')  int byteSize,  int width,  int height, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _RequestImageDto():
return $default(_that.id,_that.url,_that.contentType,_that.byteSize,_that.width,_that.height,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String url, @JsonKey(name: 'content_type')  String contentType, @JsonKey(name: 'byte_size')  int byteSize,  int width,  int height, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _RequestImageDto() when $default != null:
return $default(_that.id,_that.url,_that.contentType,_that.byteSize,_that.width,_that.height,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RequestImageDto implements RequestImageDto {
  const _RequestImageDto({required this.id, required this.url, @JsonKey(name: 'content_type') required this.contentType, @JsonKey(name: 'byte_size') required this.byteSize, required this.width, required this.height, @JsonKey(name: 'created_at') required this.createdAt});
  factory _RequestImageDto.fromJson(Map<String, dynamic> json) => _$RequestImageDtoFromJson(json);

@override final  String id;
@override final  String url;
@override@JsonKey(name: 'content_type') final  String contentType;
@override@JsonKey(name: 'byte_size') final  int byteSize;
@override final  int width;
@override final  int height;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of RequestImageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestImageDtoCopyWith<_RequestImageDto> get copyWith => __$RequestImageDtoCopyWithImpl<_RequestImageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestImageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestImageDto&&(identical(other.id, id) || other.id == id)&&(identical(other.url, url) || other.url == url)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.byteSize, byteSize) || other.byteSize == byteSize)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,url,contentType,byteSize,width,height,createdAt);
}

@override
String toString() {
    return 'RequestImageDto(id: $id, url: $url, contentType: $contentType, byteSize: $byteSize, width: $width, height: $height, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$RequestImageDtoCopyWith<$Res> implements $RequestImageDtoCopyWith<$Res> {
  factory _$RequestImageDtoCopyWith(_RequestImageDto value, $Res Function(_RequestImageDto) _then) = __$RequestImageDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String url,@JsonKey(name: 'content_type') String contentType,@JsonKey(name: 'byte_size') int byteSize, int width, int height,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$RequestImageDtoCopyWithImpl<$Res>
    implements _$RequestImageDtoCopyWith<$Res> {
  __$RequestImageDtoCopyWithImpl(this._self, this._then);

  final _RequestImageDto _self;
  final $Res Function(_RequestImageDto) _then;

/// Create a copy of RequestImageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? url = null,Object? contentType = null,Object? byteSize = null,Object? width = null,Object? height = null,Object? createdAt = null,}) {
  return _then(_RequestImageDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,byteSize: null == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$RepairRequestDto {

 String get id;@JsonKey(name: 'client_request_id') String get clientRequestId; String get status;@JsonKey(name: 'device_model') RequestDeviceDto? get deviceModel;@JsonKey(name: 'custom_device_label') String? get customDeviceLabel;@JsonKey(name: 'repair_category') RequestCategoryDto? get repairCategory; String? get description; RequestAreaDto? get area; List<RequestImageDto> get images;@JsonKey(name: 'image_count') int get imageCount;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;@JsonKey(name: 'submitted_at') DateTime? get submittedAt;@JsonKey(name: 'cancelled_at') DateTime? get cancelledAt;@JsonKey(name: 'expired_at') DateTime? get expiredAt;@JsonKey(name: 'expires_at') DateTime? get expiresAt;
/// Create a copy of RepairRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RepairRequestDtoCopyWith<RepairRequestDto> get copyWith => _$RepairRequestDtoCopyWithImpl<RepairRequestDto>(this as RepairRequestDto, _$identity);

  /// Serializes this RepairRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RepairRequestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RepairRequestDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clientRequestId, _this.clientRequestId) || other.clientRequestId == _this.clientRequestId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.deviceModel, _this.deviceModel) || other.deviceModel == _this.deviceModel)&&(identical(other.customDeviceLabel, _this.customDeviceLabel) || other.customDeviceLabel == _this.customDeviceLabel)&&(identical(other.repairCategory, _this.repairCategory) || other.repairCategory == _this.repairCategory)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.area, _this.area) || other.area == _this.area)&&const DeepCollectionEquality().equals(other.images, _this.images)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.cancelledAt, _this.cancelledAt) || other.cancelledAt == _this.cancelledAt)&&(identical(other.expiredAt, _this.expiredAt) || other.expiredAt == _this.expiredAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RepairRequestDto;
  return Object.hash(runtimeType,_this.id,_this.clientRequestId,_this.status,_this.deviceModel,_this.customDeviceLabel,_this.repairCategory,_this.description,_this.area,const DeepCollectionEquality().hash(_this.images),_this.imageCount,_this.createdAt,_this.updatedAt,_this.submittedAt,_this.cancelledAt,_this.expiredAt,_this.expiresAt);
}

@override
String toString() {
  final _this = this as RepairRequestDto;
  return 'RepairRequestDto(id: ${_this.id}, clientRequestId: ${_this.clientRequestId}, status: ${_this.status}, deviceModel: ${_this.deviceModel}, customDeviceLabel: ${_this.customDeviceLabel}, repairCategory: ${_this.repairCategory}, description: ${_this.description}, area: ${_this.area}, images: ${_this.images}, imageCount: ${_this.imageCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, submittedAt: ${_this.submittedAt}, cancelledAt: ${_this.cancelledAt}, expiredAt: ${_this.expiredAt}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $RepairRequestDtoCopyWith<$Res>  {
  factory $RepairRequestDtoCopyWith(RepairRequestDto value, $Res Function(RepairRequestDto) _then) = _$RepairRequestDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'client_request_id') String clientRequestId, String status,@JsonKey(name: 'device_model') RequestDeviceDto? deviceModel,@JsonKey(name: 'custom_device_label') String? customDeviceLabel,@JsonKey(name: 'repair_category') RequestCategoryDto? repairCategory, String? description, RequestAreaDto? area, List<RequestImageDto> images,@JsonKey(name: 'image_count') int imageCount,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'submitted_at') DateTime? submittedAt,@JsonKey(name: 'cancelled_at') DateTime? cancelledAt,@JsonKey(name: 'expired_at') DateTime? expiredAt,@JsonKey(name: 'expires_at') DateTime? expiresAt
});


$RequestDeviceDtoCopyWith<$Res>? get deviceModel;$RequestCategoryDtoCopyWith<$Res>? get repairCategory;$RequestAreaDtoCopyWith<$Res>? get area;

}
/// @nodoc
class _$RepairRequestDtoCopyWithImpl<$Res>
    implements $RepairRequestDtoCopyWith<$Res> {
  _$RepairRequestDtoCopyWithImpl(this._self, this._then);

  final RepairRequestDto _self;
  final $Res Function(RepairRequestDto) _then;

/// Create a copy of RepairRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientRequestId = null,Object? status = null,Object? deviceModel = freezed,Object? customDeviceLabel = freezed,Object? repairCategory = freezed,Object? description = freezed,Object? area = freezed,Object? images = null,Object? imageCount = null,Object? createdAt = null,Object? updatedAt = null,Object? submittedAt = freezed,Object? cancelledAt = freezed,Object? expiredAt = freezed,Object? expiresAt = freezed,}) {
  return _then(RepairRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientRequestId: null == clientRequestId ? _self.clientRequestId : clientRequestId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as RequestDeviceDto?,customDeviceLabel: freezed == customDeviceLabel ? _self.customDeviceLabel : customDeviceLabel // ignore: cast_nullable_to_non_nullable
as String?,repairCategory: freezed == repairCategory ? _self.repairCategory : repairCategory // ignore: cast_nullable_to_non_nullable
as RequestCategoryDto?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as RequestAreaDto?,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<RequestImageDto>,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiredAt: freezed == expiredAt ? _self.expiredAt : expiredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of RepairRequestDto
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
}/// Create a copy of RepairRequestDto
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
}/// Create a copy of RepairRequestDto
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


/// Adds pattern-matching-related methods to [RepairRequestDto].
extension RepairRequestDtoPatterns on RepairRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RepairRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RepairRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RepairRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _RepairRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RepairRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _RepairRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'client_request_id')  String clientRequestId,  String status, @JsonKey(name: 'device_model')  RequestDeviceDto? deviceModel, @JsonKey(name: 'custom_device_label')  String? customDeviceLabel, @JsonKey(name: 'repair_category')  RequestCategoryDto? repairCategory,  String? description,  RequestAreaDto? area,  List<RequestImageDto> images, @JsonKey(name: 'image_count')  int imageCount, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'submitted_at')  DateTime? submittedAt, @JsonKey(name: 'cancelled_at')  DateTime? cancelledAt, @JsonKey(name: 'expired_at')  DateTime? expiredAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RepairRequestDto() when $default != null:
return $default(_that.id,_that.clientRequestId,_that.status,_that.deviceModel,_that.customDeviceLabel,_that.repairCategory,_that.description,_that.area,_that.images,_that.imageCount,_that.createdAt,_that.updatedAt,_that.submittedAt,_that.cancelledAt,_that.expiredAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'client_request_id')  String clientRequestId,  String status, @JsonKey(name: 'device_model')  RequestDeviceDto? deviceModel, @JsonKey(name: 'custom_device_label')  String? customDeviceLabel, @JsonKey(name: 'repair_category')  RequestCategoryDto? repairCategory,  String? description,  RequestAreaDto? area,  List<RequestImageDto> images, @JsonKey(name: 'image_count')  int imageCount, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'submitted_at')  DateTime? submittedAt, @JsonKey(name: 'cancelled_at')  DateTime? cancelledAt, @JsonKey(name: 'expired_at')  DateTime? expiredAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)  $default,) {final _that = this;
switch (_that) {
case _RepairRequestDto():
return $default(_that.id,_that.clientRequestId,_that.status,_that.deviceModel,_that.customDeviceLabel,_that.repairCategory,_that.description,_that.area,_that.images,_that.imageCount,_that.createdAt,_that.updatedAt,_that.submittedAt,_that.cancelledAt,_that.expiredAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'client_request_id')  String clientRequestId,  String status, @JsonKey(name: 'device_model')  RequestDeviceDto? deviceModel, @JsonKey(name: 'custom_device_label')  String? customDeviceLabel, @JsonKey(name: 'repair_category')  RequestCategoryDto? repairCategory,  String? description,  RequestAreaDto? area,  List<RequestImageDto> images, @JsonKey(name: 'image_count')  int imageCount, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'submitted_at')  DateTime? submittedAt, @JsonKey(name: 'cancelled_at')  DateTime? cancelledAt, @JsonKey(name: 'expired_at')  DateTime? expiredAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _RepairRequestDto() when $default != null:
return $default(_that.id,_that.clientRequestId,_that.status,_that.deviceModel,_that.customDeviceLabel,_that.repairCategory,_that.description,_that.area,_that.images,_that.imageCount,_that.createdAt,_that.updatedAt,_that.submittedAt,_that.cancelledAt,_that.expiredAt,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RepairRequestDto implements RepairRequestDto {
  const _RepairRequestDto({required this.id, @JsonKey(name: 'client_request_id') required this.clientRequestId, required this.status, @JsonKey(name: 'device_model') this.deviceModel, @JsonKey(name: 'custom_device_label') this.customDeviceLabel, @JsonKey(name: 'repair_category') this.repairCategory, this.description, this.area,  List<RequestImageDto> images = const <RequestImageDto>[], @JsonKey(name: 'image_count') this.imageCount = 0, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'submitted_at') this.submittedAt, @JsonKey(name: 'cancelled_at') this.cancelledAt, @JsonKey(name: 'expired_at') this.expiredAt, @JsonKey(name: 'expires_at') this.expiresAt}): _images = images;
  factory _RepairRequestDto.fromJson(Map<String, dynamic> json) => _$RepairRequestDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'client_request_id') final  String clientRequestId;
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
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override@JsonKey(name: 'submitted_at') final  DateTime? submittedAt;
@override@JsonKey(name: 'cancelled_at') final  DateTime? cancelledAt;
@override@JsonKey(name: 'expired_at') final  DateTime? expiredAt;
@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;

/// Create a copy of RepairRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RepairRequestDtoCopyWith<_RepairRequestDto> get copyWith => __$RepairRequestDtoCopyWithImpl<_RepairRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RepairRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RepairRequestDto&&(identical(other.id, id) || other.id == id)&&(identical(other.clientRequestId, clientRequestId) || other.clientRequestId == clientRequestId)&&(identical(other.status, status) || other.status == status)&&(identical(other.deviceModel, deviceModel) || other.deviceModel == deviceModel)&&(identical(other.customDeviceLabel, customDeviceLabel) || other.customDeviceLabel == customDeviceLabel)&&(identical(other.repairCategory, repairCategory) || other.repairCategory == repairCategory)&&(identical(other.description, description) || other.description == description)&&(identical(other.area, area) || other.area == area)&&const DeepCollectionEquality().equals(other.images, _images)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.expiredAt, expiredAt) || other.expiredAt == expiredAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clientRequestId,status,deviceModel,customDeviceLabel,repairCategory,description,area,const DeepCollectionEquality().hash(_images),imageCount,createdAt,updatedAt,submittedAt,cancelledAt,expiredAt,expiresAt);
}

@override
String toString() {
    return 'RepairRequestDto(id: $id, clientRequestId: $clientRequestId, status: $status, deviceModel: $deviceModel, customDeviceLabel: $customDeviceLabel, repairCategory: $repairCategory, description: $description, area: $area, images: $images, imageCount: $imageCount, createdAt: $createdAt, updatedAt: $updatedAt, submittedAt: $submittedAt, cancelledAt: $cancelledAt, expiredAt: $expiredAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$RepairRequestDtoCopyWith<$Res> implements $RepairRequestDtoCopyWith<$Res> {
  factory _$RepairRequestDtoCopyWith(_RepairRequestDto value, $Res Function(_RepairRequestDto) _then) = __$RepairRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'client_request_id') String clientRequestId, String status,@JsonKey(name: 'device_model') RequestDeviceDto? deviceModel,@JsonKey(name: 'custom_device_label') String? customDeviceLabel,@JsonKey(name: 'repair_category') RequestCategoryDto? repairCategory, String? description, RequestAreaDto? area, List<RequestImageDto> images,@JsonKey(name: 'image_count') int imageCount,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'submitted_at') DateTime? submittedAt,@JsonKey(name: 'cancelled_at') DateTime? cancelledAt,@JsonKey(name: 'expired_at') DateTime? expiredAt,@JsonKey(name: 'expires_at') DateTime? expiresAt
});


@override $RequestDeviceDtoCopyWith<$Res>? get deviceModel;@override $RequestCategoryDtoCopyWith<$Res>? get repairCategory;@override $RequestAreaDtoCopyWith<$Res>? get area;

}
/// @nodoc
class __$RepairRequestDtoCopyWithImpl<$Res>
    implements _$RepairRequestDtoCopyWith<$Res> {
  __$RepairRequestDtoCopyWithImpl(this._self, this._then);

  final _RepairRequestDto _self;
  final $Res Function(_RepairRequestDto) _then;

/// Create a copy of RepairRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientRequestId = null,Object? status = null,Object? deviceModel = freezed,Object? customDeviceLabel = freezed,Object? repairCategory = freezed,Object? description = freezed,Object? area = freezed,Object? images = null,Object? imageCount = null,Object? createdAt = null,Object? updatedAt = null,Object? submittedAt = freezed,Object? cancelledAt = freezed,Object? expiredAt = freezed,Object? expiresAt = freezed,}) {
  return _then(_RepairRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientRequestId: null == clientRequestId ? _self.clientRequestId : clientRequestId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as RequestDeviceDto?,customDeviceLabel: freezed == customDeviceLabel ? _self.customDeviceLabel : customDeviceLabel // ignore: cast_nullable_to_non_nullable
as String?,repairCategory: freezed == repairCategory ? _self.repairCategory : repairCategory // ignore: cast_nullable_to_non_nullable
as RequestCategoryDto?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as RequestAreaDto?,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<RequestImageDto>,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiredAt: freezed == expiredAt ? _self.expiredAt : expiredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of RepairRequestDto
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
}/// Create a copy of RepairRequestDto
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
}/// Create a copy of RepairRequestDto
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
mixin _$RepairRequestListDto {

 List<RepairRequestDto> get items; int get total; int get limit; int get offset;
/// Create a copy of RepairRequestListDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RepairRequestListDtoCopyWith<RepairRequestListDto> get copyWith => _$RepairRequestListDtoCopyWithImpl<RepairRequestListDto>(this as RepairRequestListDto, _$identity);

  /// Serializes this RepairRequestListDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RepairRequestListDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RepairRequestListDto&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RepairRequestListDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.total,_this.limit,_this.offset);
}

@override
String toString() {
  final _this = this as RepairRequestListDto;
  return 'RepairRequestListDto(items: ${_this.items}, total: ${_this.total}, limit: ${_this.limit}, offset: ${_this.offset})';
}


}

/// @nodoc
abstract mixin class $RepairRequestListDtoCopyWith<$Res>  {
  factory $RepairRequestListDtoCopyWith(RepairRequestListDto value, $Res Function(RepairRequestListDto) _then) = _$RepairRequestListDtoCopyWithImpl;
@useResult
$Res call({
 List<RepairRequestDto> items, int total, int limit, int offset
});




}
/// @nodoc
class _$RepairRequestListDtoCopyWithImpl<$Res>
    implements $RepairRequestListDtoCopyWith<$Res> {
  _$RepairRequestListDtoCopyWithImpl(this._self, this._then);

  final RepairRequestListDto _self;
  final $Res Function(RepairRequestListDto) _then;

/// Create a copy of RepairRequestListDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(RepairRequestListDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<RepairRequestDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RepairRequestListDto].
extension RepairRequestListDtoPatterns on RepairRequestListDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RepairRequestListDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RepairRequestListDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RepairRequestListDto value)  $default,){
final _that = this;
switch (_that) {
case _RepairRequestListDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RepairRequestListDto value)?  $default,){
final _that = this;
switch (_that) {
case _RepairRequestListDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<RepairRequestDto> items,  int total,  int limit,  int offset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RepairRequestListDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<RepairRequestDto> items,  int total,  int limit,  int offset)  $default,) {final _that = this;
switch (_that) {
case _RepairRequestListDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<RepairRequestDto> items,  int total,  int limit,  int offset)?  $default,) {final _that = this;
switch (_that) {
case _RepairRequestListDto() when $default != null:
return $default(_that.items,_that.total,_that.limit,_that.offset);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RepairRequestListDto implements RepairRequestListDto {
  const _RepairRequestListDto({required  List<RepairRequestDto> items, required this.total, required this.limit, required this.offset}): _items = items;
  factory _RepairRequestListDto.fromJson(Map<String, dynamic> json) => _$RepairRequestListDtoFromJson(json);

 final  List<RepairRequestDto> _items;
@override List<RepairRequestDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int total;
@override final  int limit;
@override final  int offset;

/// Create a copy of RepairRequestListDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RepairRequestListDtoCopyWith<_RepairRequestListDto> get copyWith => __$RepairRequestListDtoCopyWithImpl<_RepairRequestListDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RepairRequestListDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RepairRequestListDto&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),total,limit,offset);
}

@override
String toString() {
    return 'RepairRequestListDto(items: $items, total: $total, limit: $limit, offset: $offset)';
}


}

/// @nodoc
abstract mixin class _$RepairRequestListDtoCopyWith<$Res> implements $RepairRequestListDtoCopyWith<$Res> {
  factory _$RepairRequestListDtoCopyWith(_RepairRequestListDto value, $Res Function(_RepairRequestListDto) _then) = __$RepairRequestListDtoCopyWithImpl;
@override @useResult
$Res call({
 List<RepairRequestDto> items, int total, int limit, int offset
});




}
/// @nodoc
class __$RepairRequestListDtoCopyWithImpl<$Res>
    implements _$RepairRequestListDtoCopyWith<$Res> {
  __$RepairRequestListDtoCopyWithImpl(this._self, this._then);

  final _RepairRequestListDto _self;
  final $Res Function(_RepairRequestListDto) _then;

/// Create a copy of RepairRequestListDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(_RepairRequestListDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<RepairRequestDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
