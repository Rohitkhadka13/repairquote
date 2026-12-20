// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quote_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QuoteBusinessSummaryDto {

 String get id; String get name; String get phone;@JsonKey(name: 'primary_area') RequestAreaDto? get primaryArea;
/// Create a copy of QuoteBusinessSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteBusinessSummaryDtoCopyWith<QuoteBusinessSummaryDto> get copyWith => _$QuoteBusinessSummaryDtoCopyWithImpl<QuoteBusinessSummaryDto>(this as QuoteBusinessSummaryDto, _$identity);

  /// Serializes this QuoteBusinessSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuoteBusinessSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteBusinessSummaryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.primaryArea, _this.primaryArea) || other.primaryArea == _this.primaryArea));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuoteBusinessSummaryDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.phone,_this.primaryArea);
}

@override
String toString() {
  final _this = this as QuoteBusinessSummaryDto;
  return 'QuoteBusinessSummaryDto(id: ${_this.id}, name: ${_this.name}, phone: ${_this.phone}, primaryArea: ${_this.primaryArea})';
}


}

/// @nodoc
abstract mixin class $QuoteBusinessSummaryDtoCopyWith<$Res>  {
  factory $QuoteBusinessSummaryDtoCopyWith(QuoteBusinessSummaryDto value, $Res Function(QuoteBusinessSummaryDto) _then) = _$QuoteBusinessSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String phone,@JsonKey(name: 'primary_area') RequestAreaDto? primaryArea
});


$RequestAreaDtoCopyWith<$Res>? get primaryArea;

}
/// @nodoc
class _$QuoteBusinessSummaryDtoCopyWithImpl<$Res>
    implements $QuoteBusinessSummaryDtoCopyWith<$Res> {
  _$QuoteBusinessSummaryDtoCopyWithImpl(this._self, this._then);

  final QuoteBusinessSummaryDto _self;
  final $Res Function(QuoteBusinessSummaryDto) _then;

/// Create a copy of QuoteBusinessSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? phone = null,Object? primaryArea = freezed,}) {
  return _then(QuoteBusinessSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,primaryArea: freezed == primaryArea ? _self.primaryArea : primaryArea // ignore: cast_nullable_to_non_nullable
as RequestAreaDto?,
  ));
}
/// Create a copy of QuoteBusinessSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestAreaDtoCopyWith<$Res>? get primaryArea {
    if (_self.primaryArea == null) {
    return null;
  }

  return $RequestAreaDtoCopyWith<$Res>(_self.primaryArea!, (value) {
    return _then(_self.copyWith(primaryArea: value));
  });
}
}


/// Adds pattern-matching-related methods to [QuoteBusinessSummaryDto].
extension QuoteBusinessSummaryDtoPatterns on QuoteBusinessSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuoteBusinessSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuoteBusinessSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuoteBusinessSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _QuoteBusinessSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuoteBusinessSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _QuoteBusinessSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String phone, @JsonKey(name: 'primary_area')  RequestAreaDto? primaryArea)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuoteBusinessSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.phone,_that.primaryArea);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String phone, @JsonKey(name: 'primary_area')  RequestAreaDto? primaryArea)  $default,) {final _that = this;
switch (_that) {
case _QuoteBusinessSummaryDto():
return $default(_that.id,_that.name,_that.phone,_that.primaryArea);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String phone, @JsonKey(name: 'primary_area')  RequestAreaDto? primaryArea)?  $default,) {final _that = this;
switch (_that) {
case _QuoteBusinessSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.phone,_that.primaryArea);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuoteBusinessSummaryDto implements QuoteBusinessSummaryDto {
  const _QuoteBusinessSummaryDto({required this.id, required this.name, required this.phone, @JsonKey(name: 'primary_area') this.primaryArea});
  factory _QuoteBusinessSummaryDto.fromJson(Map<String, dynamic> json) => _$QuoteBusinessSummaryDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String phone;
@override@JsonKey(name: 'primary_area') final  RequestAreaDto? primaryArea;

/// Create a copy of QuoteBusinessSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteBusinessSummaryDtoCopyWith<_QuoteBusinessSummaryDto> get copyWith => __$QuoteBusinessSummaryDtoCopyWithImpl<_QuoteBusinessSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuoteBusinessSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuoteBusinessSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.primaryArea, primaryArea) || other.primaryArea == primaryArea));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,phone,primaryArea);
}

@override
String toString() {
    return 'QuoteBusinessSummaryDto(id: $id, name: $name, phone: $phone, primaryArea: $primaryArea)';
}


}

/// @nodoc
abstract mixin class _$QuoteBusinessSummaryDtoCopyWith<$Res> implements $QuoteBusinessSummaryDtoCopyWith<$Res> {
  factory _$QuoteBusinessSummaryDtoCopyWith(_QuoteBusinessSummaryDto value, $Res Function(_QuoteBusinessSummaryDto) _then) = __$QuoteBusinessSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String phone,@JsonKey(name: 'primary_area') RequestAreaDto? primaryArea
});


@override $RequestAreaDtoCopyWith<$Res>? get primaryArea;

}
/// @nodoc
class __$QuoteBusinessSummaryDtoCopyWithImpl<$Res>
    implements _$QuoteBusinessSummaryDtoCopyWith<$Res> {
  __$QuoteBusinessSummaryDtoCopyWithImpl(this._self, this._then);

  final _QuoteBusinessSummaryDto _self;
  final $Res Function(_QuoteBusinessSummaryDto) _then;

/// Create a copy of QuoteBusinessSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? phone = null,Object? primaryArea = freezed,}) {
  return _then(_QuoteBusinessSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,primaryArea: freezed == primaryArea ? _self.primaryArea : primaryArea // ignore: cast_nullable_to_non_nullable
as RequestAreaDto?,
  ));
}

/// Create a copy of QuoteBusinessSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestAreaDtoCopyWith<$Res>? get primaryArea {
    if (_self.primaryArea == null) {
    return null;
  }

  return $RequestAreaDtoCopyWith<$Res>(_self.primaryArea!, (value) {
    return _then(_self.copyWith(primaryArea: value));
  });
}
}


/// @nodoc
mixin _$QuoteSupersedesDto {

 String get id;@JsonKey(name: 'revision_no') int get revisionNo; String get status;@JsonKey(name: 'total_cost_npr') int get totalCostNpr;
/// Create a copy of QuoteSupersedesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteSupersedesDtoCopyWith<QuoteSupersedesDto> get copyWith => _$QuoteSupersedesDtoCopyWithImpl<QuoteSupersedesDto>(this as QuoteSupersedesDto, _$identity);

  /// Serializes this QuoteSupersedesDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuoteSupersedesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteSupersedesDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.revisionNo, _this.revisionNo) || other.revisionNo == _this.revisionNo)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.totalCostNpr, _this.totalCostNpr) || other.totalCostNpr == _this.totalCostNpr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuoteSupersedesDto;
  return Object.hash(runtimeType,_this.id,_this.revisionNo,_this.status,_this.totalCostNpr);
}

@override
String toString() {
  final _this = this as QuoteSupersedesDto;
  return 'QuoteSupersedesDto(id: ${_this.id}, revisionNo: ${_this.revisionNo}, status: ${_this.status}, totalCostNpr: ${_this.totalCostNpr})';
}


}

/// @nodoc
abstract mixin class $QuoteSupersedesDtoCopyWith<$Res>  {
  factory $QuoteSupersedesDtoCopyWith(QuoteSupersedesDto value, $Res Function(QuoteSupersedesDto) _then) = _$QuoteSupersedesDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'revision_no') int revisionNo, String status,@JsonKey(name: 'total_cost_npr') int totalCostNpr
});




}
/// @nodoc
class _$QuoteSupersedesDtoCopyWithImpl<$Res>
    implements $QuoteSupersedesDtoCopyWith<$Res> {
  _$QuoteSupersedesDtoCopyWithImpl(this._self, this._then);

  final QuoteSupersedesDto _self;
  final $Res Function(QuoteSupersedesDto) _then;

/// Create a copy of QuoteSupersedesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? revisionNo = null,Object? status = null,Object? totalCostNpr = null,}) {
  return _then(QuoteSupersedesDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,revisionNo: null == revisionNo ? _self.revisionNo : revisionNo // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,totalCostNpr: null == totalCostNpr ? _self.totalCostNpr : totalCostNpr // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [QuoteSupersedesDto].
extension QuoteSupersedesDtoPatterns on QuoteSupersedesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuoteSupersedesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuoteSupersedesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuoteSupersedesDto value)  $default,){
final _that = this;
switch (_that) {
case _QuoteSupersedesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuoteSupersedesDto value)?  $default,){
final _that = this;
switch (_that) {
case _QuoteSupersedesDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'revision_no')  int revisionNo,  String status, @JsonKey(name: 'total_cost_npr')  int totalCostNpr)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuoteSupersedesDto() when $default != null:
return $default(_that.id,_that.revisionNo,_that.status,_that.totalCostNpr);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'revision_no')  int revisionNo,  String status, @JsonKey(name: 'total_cost_npr')  int totalCostNpr)  $default,) {final _that = this;
switch (_that) {
case _QuoteSupersedesDto():
return $default(_that.id,_that.revisionNo,_that.status,_that.totalCostNpr);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'revision_no')  int revisionNo,  String status, @JsonKey(name: 'total_cost_npr')  int totalCostNpr)?  $default,) {final _that = this;
switch (_that) {
case _QuoteSupersedesDto() when $default != null:
return $default(_that.id,_that.revisionNo,_that.status,_that.totalCostNpr);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuoteSupersedesDto implements QuoteSupersedesDto {
  const _QuoteSupersedesDto({required this.id, @JsonKey(name: 'revision_no') required this.revisionNo, required this.status, @JsonKey(name: 'total_cost_npr') required this.totalCostNpr});
  factory _QuoteSupersedesDto.fromJson(Map<String, dynamic> json) => _$QuoteSupersedesDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'revision_no') final  int revisionNo;
@override final  String status;
@override@JsonKey(name: 'total_cost_npr') final  int totalCostNpr;

/// Create a copy of QuoteSupersedesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteSupersedesDtoCopyWith<_QuoteSupersedesDto> get copyWith => __$QuoteSupersedesDtoCopyWithImpl<_QuoteSupersedesDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuoteSupersedesDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuoteSupersedesDto&&(identical(other.id, id) || other.id == id)&&(identical(other.revisionNo, revisionNo) || other.revisionNo == revisionNo)&&(identical(other.status, status) || other.status == status)&&(identical(other.totalCostNpr, totalCostNpr) || other.totalCostNpr == totalCostNpr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,revisionNo,status,totalCostNpr);
}

@override
String toString() {
    return 'QuoteSupersedesDto(id: $id, revisionNo: $revisionNo, status: $status, totalCostNpr: $totalCostNpr)';
}


}

/// @nodoc
abstract mixin class _$QuoteSupersedesDtoCopyWith<$Res> implements $QuoteSupersedesDtoCopyWith<$Res> {
  factory _$QuoteSupersedesDtoCopyWith(_QuoteSupersedesDto value, $Res Function(_QuoteSupersedesDto) _then) = __$QuoteSupersedesDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'revision_no') int revisionNo, String status,@JsonKey(name: 'total_cost_npr') int totalCostNpr
});




}
/// @nodoc
class __$QuoteSupersedesDtoCopyWithImpl<$Res>
    implements _$QuoteSupersedesDtoCopyWith<$Res> {
  __$QuoteSupersedesDtoCopyWithImpl(this._self, this._then);

  final _QuoteSupersedesDto _self;
  final $Res Function(_QuoteSupersedesDto) _then;

/// Create a copy of QuoteSupersedesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? revisionNo = null,Object? status = null,Object? totalCostNpr = null,}) {
  return _then(_QuoteSupersedesDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,revisionNo: null == revisionNo ? _self.revisionNo : revisionNo // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,totalCostNpr: null == totalCostNpr ? _self.totalCostNpr : totalCostNpr // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CustomerQuoteDto {

 String get id;@JsonKey(name: 'repair_request_id') String get repairRequestId;@JsonKey(name: 'request_status') String get requestStatus; String get status;@JsonKey(name: 'revision_no') int get revisionNo;@JsonKey(name: 'supersedes_quote') QuoteSupersedesDto? get supersedesQuote;@JsonKey(name: 'revision_reason') String? get revisionReason; QuoteBusinessSummaryDto get business;@JsonKey(name: 'labour_cost_npr') int get labourCostNpr;@JsonKey(name: 'parts_cost_npr') int get partsCostNpr;@JsonKey(name: 'total_cost_npr') int get totalCostNpr;@JsonKey(name: 'part_quality') String get partQuality;@JsonKey(name: 'estimated_days_min') int get estimatedDaysMin;@JsonKey(name: 'estimated_days_max') int get estimatedDaysMax;@JsonKey(name: 'expires_at') DateTime get expiresAt;@JsonKey(name: 'warranty_days') int? get warrantyDays;@JsonKey(name: 'warranty_text') String? get warrantyText; String? get notes; String? get conditions;@JsonKey(name: 'viewed_at') DateTime? get viewedAt;@JsonKey(name: 'accepted_at') DateTime? get acceptedAt;@JsonKey(name: 'declined_at') DateTime? get declinedAt;@JsonKey(name: 'withdrawn_at') DateTime? get withdrawnAt;@JsonKey(name: 'share_phone') bool get sharePhone;@JsonKey(name: 'contact_share_consent_at') DateTime? get contactShareConsentAt;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;
/// Create a copy of CustomerQuoteDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerQuoteDtoCopyWith<CustomerQuoteDto> get copyWith => _$CustomerQuoteDtoCopyWithImpl<CustomerQuoteDto>(this as CustomerQuoteDto, _$identity);

  /// Serializes this CustomerQuoteDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerQuoteDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerQuoteDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.repairRequestId, _this.repairRequestId) || other.repairRequestId == _this.repairRequestId)&&(identical(other.requestStatus, _this.requestStatus) || other.requestStatus == _this.requestStatus)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.revisionNo, _this.revisionNo) || other.revisionNo == _this.revisionNo)&&(identical(other.supersedesQuote, _this.supersedesQuote) || other.supersedesQuote == _this.supersedesQuote)&&(identical(other.revisionReason, _this.revisionReason) || other.revisionReason == _this.revisionReason)&&(identical(other.business, _this.business) || other.business == _this.business)&&(identical(other.labourCostNpr, _this.labourCostNpr) || other.labourCostNpr == _this.labourCostNpr)&&(identical(other.partsCostNpr, _this.partsCostNpr) || other.partsCostNpr == _this.partsCostNpr)&&(identical(other.totalCostNpr, _this.totalCostNpr) || other.totalCostNpr == _this.totalCostNpr)&&(identical(other.partQuality, _this.partQuality) || other.partQuality == _this.partQuality)&&(identical(other.estimatedDaysMin, _this.estimatedDaysMin) || other.estimatedDaysMin == _this.estimatedDaysMin)&&(identical(other.estimatedDaysMax, _this.estimatedDaysMax) || other.estimatedDaysMax == _this.estimatedDaysMax)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.warrantyDays, _this.warrantyDays) || other.warrantyDays == _this.warrantyDays)&&(identical(other.warrantyText, _this.warrantyText) || other.warrantyText == _this.warrantyText)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.conditions, _this.conditions) || other.conditions == _this.conditions)&&(identical(other.viewedAt, _this.viewedAt) || other.viewedAt == _this.viewedAt)&&(identical(other.acceptedAt, _this.acceptedAt) || other.acceptedAt == _this.acceptedAt)&&(identical(other.declinedAt, _this.declinedAt) || other.declinedAt == _this.declinedAt)&&(identical(other.withdrawnAt, _this.withdrawnAt) || other.withdrawnAt == _this.withdrawnAt)&&(identical(other.sharePhone, _this.sharePhone) || other.sharePhone == _this.sharePhone)&&(identical(other.contactShareConsentAt, _this.contactShareConsentAt) || other.contactShareConsentAt == _this.contactShareConsentAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerQuoteDto;
  return Object.hashAll([runtimeType,_this.id,_this.repairRequestId,_this.requestStatus,_this.status,_this.revisionNo,_this.supersedesQuote,_this.revisionReason,_this.business,_this.labourCostNpr,_this.partsCostNpr,_this.totalCostNpr,_this.partQuality,_this.estimatedDaysMin,_this.estimatedDaysMax,_this.expiresAt,_this.warrantyDays,_this.warrantyText,_this.notes,_this.conditions,_this.viewedAt,_this.acceptedAt,_this.declinedAt,_this.withdrawnAt,_this.sharePhone,_this.contactShareConsentAt,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as CustomerQuoteDto;
  return 'CustomerQuoteDto(id: ${_this.id}, repairRequestId: ${_this.repairRequestId}, requestStatus: ${_this.requestStatus}, status: ${_this.status}, revisionNo: ${_this.revisionNo}, supersedesQuote: ${_this.supersedesQuote}, revisionReason: ${_this.revisionReason}, business: ${_this.business}, labourCostNpr: ${_this.labourCostNpr}, partsCostNpr: ${_this.partsCostNpr}, totalCostNpr: ${_this.totalCostNpr}, partQuality: ${_this.partQuality}, estimatedDaysMin: ${_this.estimatedDaysMin}, estimatedDaysMax: ${_this.estimatedDaysMax}, expiresAt: ${_this.expiresAt}, warrantyDays: ${_this.warrantyDays}, warrantyText: ${_this.warrantyText}, notes: ${_this.notes}, conditions: ${_this.conditions}, viewedAt: ${_this.viewedAt}, acceptedAt: ${_this.acceptedAt}, declinedAt: ${_this.declinedAt}, withdrawnAt: ${_this.withdrawnAt}, sharePhone: ${_this.sharePhone}, contactShareConsentAt: ${_this.contactShareConsentAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CustomerQuoteDtoCopyWith<$Res>  {
  factory $CustomerQuoteDtoCopyWith(CustomerQuoteDto value, $Res Function(CustomerQuoteDto) _then) = _$CustomerQuoteDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'repair_request_id') String repairRequestId,@JsonKey(name: 'request_status') String requestStatus, String status,@JsonKey(name: 'revision_no') int revisionNo,@JsonKey(name: 'supersedes_quote') QuoteSupersedesDto? supersedesQuote,@JsonKey(name: 'revision_reason') String? revisionReason, QuoteBusinessSummaryDto business,@JsonKey(name: 'labour_cost_npr') int labourCostNpr,@JsonKey(name: 'parts_cost_npr') int partsCostNpr,@JsonKey(name: 'total_cost_npr') int totalCostNpr,@JsonKey(name: 'part_quality') String partQuality,@JsonKey(name: 'estimated_days_min') int estimatedDaysMin,@JsonKey(name: 'estimated_days_max') int estimatedDaysMax,@JsonKey(name: 'expires_at') DateTime expiresAt,@JsonKey(name: 'warranty_days') int? warrantyDays,@JsonKey(name: 'warranty_text') String? warrantyText, String? notes, String? conditions,@JsonKey(name: 'viewed_at') DateTime? viewedAt,@JsonKey(name: 'accepted_at') DateTime? acceptedAt,@JsonKey(name: 'declined_at') DateTime? declinedAt,@JsonKey(name: 'withdrawn_at') DateTime? withdrawnAt,@JsonKey(name: 'share_phone') bool sharePhone,@JsonKey(name: 'contact_share_consent_at') DateTime? contactShareConsentAt,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt
});


$QuoteSupersedesDtoCopyWith<$Res>? get supersedesQuote;$QuoteBusinessSummaryDtoCopyWith<$Res> get business;

}
/// @nodoc
class _$CustomerQuoteDtoCopyWithImpl<$Res>
    implements $CustomerQuoteDtoCopyWith<$Res> {
  _$CustomerQuoteDtoCopyWithImpl(this._self, this._then);

  final CustomerQuoteDto _self;
  final $Res Function(CustomerQuoteDto) _then;

/// Create a copy of CustomerQuoteDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? repairRequestId = null,Object? requestStatus = null,Object? status = null,Object? revisionNo = null,Object? supersedesQuote = freezed,Object? revisionReason = freezed,Object? business = null,Object? labourCostNpr = null,Object? partsCostNpr = null,Object? totalCostNpr = null,Object? partQuality = null,Object? estimatedDaysMin = null,Object? estimatedDaysMax = null,Object? expiresAt = null,Object? warrantyDays = freezed,Object? warrantyText = freezed,Object? notes = freezed,Object? conditions = freezed,Object? viewedAt = freezed,Object? acceptedAt = freezed,Object? declinedAt = freezed,Object? withdrawnAt = freezed,Object? sharePhone = null,Object? contactShareConsentAt = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(CustomerQuoteDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,repairRequestId: null == repairRequestId ? _self.repairRequestId : repairRequestId // ignore: cast_nullable_to_non_nullable
as String,requestStatus: null == requestStatus ? _self.requestStatus : requestStatus // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,revisionNo: null == revisionNo ? _self.revisionNo : revisionNo // ignore: cast_nullable_to_non_nullable
as int,supersedesQuote: freezed == supersedesQuote ? _self.supersedesQuote : supersedesQuote // ignore: cast_nullable_to_non_nullable
as QuoteSupersedesDto?,revisionReason: freezed == revisionReason ? _self.revisionReason : revisionReason // ignore: cast_nullable_to_non_nullable
as String?,business: null == business ? _self.business : business // ignore: cast_nullable_to_non_nullable
as QuoteBusinessSummaryDto,labourCostNpr: null == labourCostNpr ? _self.labourCostNpr : labourCostNpr // ignore: cast_nullable_to_non_nullable
as int,partsCostNpr: null == partsCostNpr ? _self.partsCostNpr : partsCostNpr // ignore: cast_nullable_to_non_nullable
as int,totalCostNpr: null == totalCostNpr ? _self.totalCostNpr : totalCostNpr // ignore: cast_nullable_to_non_nullable
as int,partQuality: null == partQuality ? _self.partQuality : partQuality // ignore: cast_nullable_to_non_nullable
as String,estimatedDaysMin: null == estimatedDaysMin ? _self.estimatedDaysMin : estimatedDaysMin // ignore: cast_nullable_to_non_nullable
as int,estimatedDaysMax: null == estimatedDaysMax ? _self.estimatedDaysMax : estimatedDaysMax // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,warrantyDays: freezed == warrantyDays ? _self.warrantyDays : warrantyDays // ignore: cast_nullable_to_non_nullable
as int?,warrantyText: freezed == warrantyText ? _self.warrantyText : warrantyText // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,conditions: freezed == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as String?,viewedAt: freezed == viewedAt ? _self.viewedAt : viewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,declinedAt: freezed == declinedAt ? _self.declinedAt : declinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,withdrawnAt: freezed == withdrawnAt ? _self.withdrawnAt : withdrawnAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sharePhone: null == sharePhone ? _self.sharePhone : sharePhone // ignore: cast_nullable_to_non_nullable
as bool,contactShareConsentAt: freezed == contactShareConsentAt ? _self.contactShareConsentAt : contactShareConsentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of CustomerQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteSupersedesDtoCopyWith<$Res>? get supersedesQuote {
    if (_self.supersedesQuote == null) {
    return null;
  }

  return $QuoteSupersedesDtoCopyWith<$Res>(_self.supersedesQuote!, (value) {
    return _then(_self.copyWith(supersedesQuote: value));
  });
}/// Create a copy of CustomerQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteBusinessSummaryDtoCopyWith<$Res> get business {
  
  return $QuoteBusinessSummaryDtoCopyWith<$Res>(_self.business, (value) {
    return _then(_self.copyWith(business: value));
  });
}
}


/// Adds pattern-matching-related methods to [CustomerQuoteDto].
extension CustomerQuoteDtoPatterns on CustomerQuoteDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerQuoteDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerQuoteDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerQuoteDto value)  $default,){
final _that = this;
switch (_that) {
case _CustomerQuoteDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerQuoteDto value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerQuoteDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'repair_request_id')  String repairRequestId, @JsonKey(name: 'request_status')  String requestStatus,  String status, @JsonKey(name: 'revision_no')  int revisionNo, @JsonKey(name: 'supersedes_quote')  QuoteSupersedesDto? supersedesQuote, @JsonKey(name: 'revision_reason')  String? revisionReason,  QuoteBusinessSummaryDto business, @JsonKey(name: 'labour_cost_npr')  int labourCostNpr, @JsonKey(name: 'parts_cost_npr')  int partsCostNpr, @JsonKey(name: 'total_cost_npr')  int totalCostNpr, @JsonKey(name: 'part_quality')  String partQuality, @JsonKey(name: 'estimated_days_min')  int estimatedDaysMin, @JsonKey(name: 'estimated_days_max')  int estimatedDaysMax, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'warranty_days')  int? warrantyDays, @JsonKey(name: 'warranty_text')  String? warrantyText,  String? notes,  String? conditions, @JsonKey(name: 'viewed_at')  DateTime? viewedAt, @JsonKey(name: 'accepted_at')  DateTime? acceptedAt, @JsonKey(name: 'declined_at')  DateTime? declinedAt, @JsonKey(name: 'withdrawn_at')  DateTime? withdrawnAt, @JsonKey(name: 'share_phone')  bool sharePhone, @JsonKey(name: 'contact_share_consent_at')  DateTime? contactShareConsentAt, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerQuoteDto() when $default != null:
return $default(_that.id,_that.repairRequestId,_that.requestStatus,_that.status,_that.revisionNo,_that.supersedesQuote,_that.revisionReason,_that.business,_that.labourCostNpr,_that.partsCostNpr,_that.totalCostNpr,_that.partQuality,_that.estimatedDaysMin,_that.estimatedDaysMax,_that.expiresAt,_that.warrantyDays,_that.warrantyText,_that.notes,_that.conditions,_that.viewedAt,_that.acceptedAt,_that.declinedAt,_that.withdrawnAt,_that.sharePhone,_that.contactShareConsentAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'repair_request_id')  String repairRequestId, @JsonKey(name: 'request_status')  String requestStatus,  String status, @JsonKey(name: 'revision_no')  int revisionNo, @JsonKey(name: 'supersedes_quote')  QuoteSupersedesDto? supersedesQuote, @JsonKey(name: 'revision_reason')  String? revisionReason,  QuoteBusinessSummaryDto business, @JsonKey(name: 'labour_cost_npr')  int labourCostNpr, @JsonKey(name: 'parts_cost_npr')  int partsCostNpr, @JsonKey(name: 'total_cost_npr')  int totalCostNpr, @JsonKey(name: 'part_quality')  String partQuality, @JsonKey(name: 'estimated_days_min')  int estimatedDaysMin, @JsonKey(name: 'estimated_days_max')  int estimatedDaysMax, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'warranty_days')  int? warrantyDays, @JsonKey(name: 'warranty_text')  String? warrantyText,  String? notes,  String? conditions, @JsonKey(name: 'viewed_at')  DateTime? viewedAt, @JsonKey(name: 'accepted_at')  DateTime? acceptedAt, @JsonKey(name: 'declined_at')  DateTime? declinedAt, @JsonKey(name: 'withdrawn_at')  DateTime? withdrawnAt, @JsonKey(name: 'share_phone')  bool sharePhone, @JsonKey(name: 'contact_share_consent_at')  DateTime? contactShareConsentAt, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CustomerQuoteDto():
return $default(_that.id,_that.repairRequestId,_that.requestStatus,_that.status,_that.revisionNo,_that.supersedesQuote,_that.revisionReason,_that.business,_that.labourCostNpr,_that.partsCostNpr,_that.totalCostNpr,_that.partQuality,_that.estimatedDaysMin,_that.estimatedDaysMax,_that.expiresAt,_that.warrantyDays,_that.warrantyText,_that.notes,_that.conditions,_that.viewedAt,_that.acceptedAt,_that.declinedAt,_that.withdrawnAt,_that.sharePhone,_that.contactShareConsentAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'repair_request_id')  String repairRequestId, @JsonKey(name: 'request_status')  String requestStatus,  String status, @JsonKey(name: 'revision_no')  int revisionNo, @JsonKey(name: 'supersedes_quote')  QuoteSupersedesDto? supersedesQuote, @JsonKey(name: 'revision_reason')  String? revisionReason,  QuoteBusinessSummaryDto business, @JsonKey(name: 'labour_cost_npr')  int labourCostNpr, @JsonKey(name: 'parts_cost_npr')  int partsCostNpr, @JsonKey(name: 'total_cost_npr')  int totalCostNpr, @JsonKey(name: 'part_quality')  String partQuality, @JsonKey(name: 'estimated_days_min')  int estimatedDaysMin, @JsonKey(name: 'estimated_days_max')  int estimatedDaysMax, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'warranty_days')  int? warrantyDays, @JsonKey(name: 'warranty_text')  String? warrantyText,  String? notes,  String? conditions, @JsonKey(name: 'viewed_at')  DateTime? viewedAt, @JsonKey(name: 'accepted_at')  DateTime? acceptedAt, @JsonKey(name: 'declined_at')  DateTime? declinedAt, @JsonKey(name: 'withdrawn_at')  DateTime? withdrawnAt, @JsonKey(name: 'share_phone')  bool sharePhone, @JsonKey(name: 'contact_share_consent_at')  DateTime? contactShareConsentAt, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CustomerQuoteDto() when $default != null:
return $default(_that.id,_that.repairRequestId,_that.requestStatus,_that.status,_that.revisionNo,_that.supersedesQuote,_that.revisionReason,_that.business,_that.labourCostNpr,_that.partsCostNpr,_that.totalCostNpr,_that.partQuality,_that.estimatedDaysMin,_that.estimatedDaysMax,_that.expiresAt,_that.warrantyDays,_that.warrantyText,_that.notes,_that.conditions,_that.viewedAt,_that.acceptedAt,_that.declinedAt,_that.withdrawnAt,_that.sharePhone,_that.contactShareConsentAt,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerQuoteDto implements CustomerQuoteDto {
  const _CustomerQuoteDto({required this.id, @JsonKey(name: 'repair_request_id') required this.repairRequestId, @JsonKey(name: 'request_status') required this.requestStatus, required this.status, @JsonKey(name: 'revision_no') required this.revisionNo, @JsonKey(name: 'supersedes_quote') this.supersedesQuote, @JsonKey(name: 'revision_reason') this.revisionReason, required this.business, @JsonKey(name: 'labour_cost_npr') required this.labourCostNpr, @JsonKey(name: 'parts_cost_npr') required this.partsCostNpr, @JsonKey(name: 'total_cost_npr') required this.totalCostNpr, @JsonKey(name: 'part_quality') required this.partQuality, @JsonKey(name: 'estimated_days_min') required this.estimatedDaysMin, @JsonKey(name: 'estimated_days_max') required this.estimatedDaysMax, @JsonKey(name: 'expires_at') required this.expiresAt, @JsonKey(name: 'warranty_days') this.warrantyDays, @JsonKey(name: 'warranty_text') this.warrantyText, this.notes, this.conditions, @JsonKey(name: 'viewed_at') this.viewedAt, @JsonKey(name: 'accepted_at') this.acceptedAt, @JsonKey(name: 'declined_at') this.declinedAt, @JsonKey(name: 'withdrawn_at') this.withdrawnAt, @JsonKey(name: 'share_phone') this.sharePhone = false, @JsonKey(name: 'contact_share_consent_at') this.contactShareConsentAt, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt});
  factory _CustomerQuoteDto.fromJson(Map<String, dynamic> json) => _$CustomerQuoteDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'repair_request_id') final  String repairRequestId;
@override@JsonKey(name: 'request_status') final  String requestStatus;
@override final  String status;
@override@JsonKey(name: 'revision_no') final  int revisionNo;
@override@JsonKey(name: 'supersedes_quote') final  QuoteSupersedesDto? supersedesQuote;
@override@JsonKey(name: 'revision_reason') final  String? revisionReason;
@override final  QuoteBusinessSummaryDto business;
@override@JsonKey(name: 'labour_cost_npr') final  int labourCostNpr;
@override@JsonKey(name: 'parts_cost_npr') final  int partsCostNpr;
@override@JsonKey(name: 'total_cost_npr') final  int totalCostNpr;
@override@JsonKey(name: 'part_quality') final  String partQuality;
@override@JsonKey(name: 'estimated_days_min') final  int estimatedDaysMin;
@override@JsonKey(name: 'estimated_days_max') final  int estimatedDaysMax;
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;
@override@JsonKey(name: 'warranty_days') final  int? warrantyDays;
@override@JsonKey(name: 'warranty_text') final  String? warrantyText;
@override final  String? notes;
@override final  String? conditions;
@override@JsonKey(name: 'viewed_at') final  DateTime? viewedAt;
@override@JsonKey(name: 'accepted_at') final  DateTime? acceptedAt;
@override@JsonKey(name: 'declined_at') final  DateTime? declinedAt;
@override@JsonKey(name: 'withdrawn_at') final  DateTime? withdrawnAt;
@override@JsonKey(name: 'share_phone') final  bool sharePhone;
@override@JsonKey(name: 'contact_share_consent_at') final  DateTime? contactShareConsentAt;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;

/// Create a copy of CustomerQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerQuoteDtoCopyWith<_CustomerQuoteDto> get copyWith => __$CustomerQuoteDtoCopyWithImpl<_CustomerQuoteDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerQuoteDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerQuoteDto&&(identical(other.id, id) || other.id == id)&&(identical(other.repairRequestId, repairRequestId) || other.repairRequestId == repairRequestId)&&(identical(other.requestStatus, requestStatus) || other.requestStatus == requestStatus)&&(identical(other.status, status) || other.status == status)&&(identical(other.revisionNo, revisionNo) || other.revisionNo == revisionNo)&&(identical(other.supersedesQuote, supersedesQuote) || other.supersedesQuote == supersedesQuote)&&(identical(other.revisionReason, revisionReason) || other.revisionReason == revisionReason)&&(identical(other.business, business) || other.business == business)&&(identical(other.labourCostNpr, labourCostNpr) || other.labourCostNpr == labourCostNpr)&&(identical(other.partsCostNpr, partsCostNpr) || other.partsCostNpr == partsCostNpr)&&(identical(other.totalCostNpr, totalCostNpr) || other.totalCostNpr == totalCostNpr)&&(identical(other.partQuality, partQuality) || other.partQuality == partQuality)&&(identical(other.estimatedDaysMin, estimatedDaysMin) || other.estimatedDaysMin == estimatedDaysMin)&&(identical(other.estimatedDaysMax, estimatedDaysMax) || other.estimatedDaysMax == estimatedDaysMax)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.warrantyDays, warrantyDays) || other.warrantyDays == warrantyDays)&&(identical(other.warrantyText, warrantyText) || other.warrantyText == warrantyText)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.conditions, conditions) || other.conditions == conditions)&&(identical(other.viewedAt, viewedAt) || other.viewedAt == viewedAt)&&(identical(other.acceptedAt, acceptedAt) || other.acceptedAt == acceptedAt)&&(identical(other.declinedAt, declinedAt) || other.declinedAt == declinedAt)&&(identical(other.withdrawnAt, withdrawnAt) || other.withdrawnAt == withdrawnAt)&&(identical(other.sharePhone, sharePhone) || other.sharePhone == sharePhone)&&(identical(other.contactShareConsentAt, contactShareConsentAt) || other.contactShareConsentAt == contactShareConsentAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,repairRequestId,requestStatus,status,revisionNo,supersedesQuote,revisionReason,business,labourCostNpr,partsCostNpr,totalCostNpr,partQuality,estimatedDaysMin,estimatedDaysMax,expiresAt,warrantyDays,warrantyText,notes,conditions,viewedAt,acceptedAt,declinedAt,withdrawnAt,sharePhone,contactShareConsentAt,createdAt,updatedAt]);
}

@override
String toString() {
    return 'CustomerQuoteDto(id: $id, repairRequestId: $repairRequestId, requestStatus: $requestStatus, status: $status, revisionNo: $revisionNo, supersedesQuote: $supersedesQuote, revisionReason: $revisionReason, business: $business, labourCostNpr: $labourCostNpr, partsCostNpr: $partsCostNpr, totalCostNpr: $totalCostNpr, partQuality: $partQuality, estimatedDaysMin: $estimatedDaysMin, estimatedDaysMax: $estimatedDaysMax, expiresAt: $expiresAt, warrantyDays: $warrantyDays, warrantyText: $warrantyText, notes: $notes, conditions: $conditions, viewedAt: $viewedAt, acceptedAt: $acceptedAt, declinedAt: $declinedAt, withdrawnAt: $withdrawnAt, sharePhone: $sharePhone, contactShareConsentAt: $contactShareConsentAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CustomerQuoteDtoCopyWith<$Res> implements $CustomerQuoteDtoCopyWith<$Res> {
  factory _$CustomerQuoteDtoCopyWith(_CustomerQuoteDto value, $Res Function(_CustomerQuoteDto) _then) = __$CustomerQuoteDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'repair_request_id') String repairRequestId,@JsonKey(name: 'request_status') String requestStatus, String status,@JsonKey(name: 'revision_no') int revisionNo,@JsonKey(name: 'supersedes_quote') QuoteSupersedesDto? supersedesQuote,@JsonKey(name: 'revision_reason') String? revisionReason, QuoteBusinessSummaryDto business,@JsonKey(name: 'labour_cost_npr') int labourCostNpr,@JsonKey(name: 'parts_cost_npr') int partsCostNpr,@JsonKey(name: 'total_cost_npr') int totalCostNpr,@JsonKey(name: 'part_quality') String partQuality,@JsonKey(name: 'estimated_days_min') int estimatedDaysMin,@JsonKey(name: 'estimated_days_max') int estimatedDaysMax,@JsonKey(name: 'expires_at') DateTime expiresAt,@JsonKey(name: 'warranty_days') int? warrantyDays,@JsonKey(name: 'warranty_text') String? warrantyText, String? notes, String? conditions,@JsonKey(name: 'viewed_at') DateTime? viewedAt,@JsonKey(name: 'accepted_at') DateTime? acceptedAt,@JsonKey(name: 'declined_at') DateTime? declinedAt,@JsonKey(name: 'withdrawn_at') DateTime? withdrawnAt,@JsonKey(name: 'share_phone') bool sharePhone,@JsonKey(name: 'contact_share_consent_at') DateTime? contactShareConsentAt,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt
});


@override $QuoteSupersedesDtoCopyWith<$Res>? get supersedesQuote;@override $QuoteBusinessSummaryDtoCopyWith<$Res> get business;

}
/// @nodoc
class __$CustomerQuoteDtoCopyWithImpl<$Res>
    implements _$CustomerQuoteDtoCopyWith<$Res> {
  __$CustomerQuoteDtoCopyWithImpl(this._self, this._then);

  final _CustomerQuoteDto _self;
  final $Res Function(_CustomerQuoteDto) _then;

/// Create a copy of CustomerQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? repairRequestId = null,Object? requestStatus = null,Object? status = null,Object? revisionNo = null,Object? supersedesQuote = freezed,Object? revisionReason = freezed,Object? business = null,Object? labourCostNpr = null,Object? partsCostNpr = null,Object? totalCostNpr = null,Object? partQuality = null,Object? estimatedDaysMin = null,Object? estimatedDaysMax = null,Object? expiresAt = null,Object? warrantyDays = freezed,Object? warrantyText = freezed,Object? notes = freezed,Object? conditions = freezed,Object? viewedAt = freezed,Object? acceptedAt = freezed,Object? declinedAt = freezed,Object? withdrawnAt = freezed,Object? sharePhone = null,Object? contactShareConsentAt = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_CustomerQuoteDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,repairRequestId: null == repairRequestId ? _self.repairRequestId : repairRequestId // ignore: cast_nullable_to_non_nullable
as String,requestStatus: null == requestStatus ? _self.requestStatus : requestStatus // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,revisionNo: null == revisionNo ? _self.revisionNo : revisionNo // ignore: cast_nullable_to_non_nullable
as int,supersedesQuote: freezed == supersedesQuote ? _self.supersedesQuote : supersedesQuote // ignore: cast_nullable_to_non_nullable
as QuoteSupersedesDto?,revisionReason: freezed == revisionReason ? _self.revisionReason : revisionReason // ignore: cast_nullable_to_non_nullable
as String?,business: null == business ? _self.business : business // ignore: cast_nullable_to_non_nullable
as QuoteBusinessSummaryDto,labourCostNpr: null == labourCostNpr ? _self.labourCostNpr : labourCostNpr // ignore: cast_nullable_to_non_nullable
as int,partsCostNpr: null == partsCostNpr ? _self.partsCostNpr : partsCostNpr // ignore: cast_nullable_to_non_nullable
as int,totalCostNpr: null == totalCostNpr ? _self.totalCostNpr : totalCostNpr // ignore: cast_nullable_to_non_nullable
as int,partQuality: null == partQuality ? _self.partQuality : partQuality // ignore: cast_nullable_to_non_nullable
as String,estimatedDaysMin: null == estimatedDaysMin ? _self.estimatedDaysMin : estimatedDaysMin // ignore: cast_nullable_to_non_nullable
as int,estimatedDaysMax: null == estimatedDaysMax ? _self.estimatedDaysMax : estimatedDaysMax // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,warrantyDays: freezed == warrantyDays ? _self.warrantyDays : warrantyDays // ignore: cast_nullable_to_non_nullable
as int?,warrantyText: freezed == warrantyText ? _self.warrantyText : warrantyText // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,conditions: freezed == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as String?,viewedAt: freezed == viewedAt ? _self.viewedAt : viewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,declinedAt: freezed == declinedAt ? _self.declinedAt : declinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,withdrawnAt: freezed == withdrawnAt ? _self.withdrawnAt : withdrawnAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sharePhone: null == sharePhone ? _self.sharePhone : sharePhone // ignore: cast_nullable_to_non_nullable
as bool,contactShareConsentAt: freezed == contactShareConsentAt ? _self.contactShareConsentAt : contactShareConsentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of CustomerQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteSupersedesDtoCopyWith<$Res>? get supersedesQuote {
    if (_self.supersedesQuote == null) {
    return null;
  }

  return $QuoteSupersedesDtoCopyWith<$Res>(_self.supersedesQuote!, (value) {
    return _then(_self.copyWith(supersedesQuote: value));
  });
}/// Create a copy of CustomerQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteBusinessSummaryDtoCopyWith<$Res> get business {
  
  return $QuoteBusinessSummaryDtoCopyWith<$Res>(_self.business, (value) {
    return _then(_self.copyWith(business: value));
  });
}
}


/// @nodoc
mixin _$CustomerQuoteListDto {

 List<CustomerQuoteDto> get items; int get total; int get limit; int get offset;
/// Create a copy of CustomerQuoteListDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerQuoteListDtoCopyWith<CustomerQuoteListDto> get copyWith => _$CustomerQuoteListDtoCopyWithImpl<CustomerQuoteListDto>(this as CustomerQuoteListDto, _$identity);

  /// Serializes this CustomerQuoteListDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerQuoteListDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerQuoteListDto&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerQuoteListDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.total,_this.limit,_this.offset);
}

@override
String toString() {
  final _this = this as CustomerQuoteListDto;
  return 'CustomerQuoteListDto(items: ${_this.items}, total: ${_this.total}, limit: ${_this.limit}, offset: ${_this.offset})';
}


}

/// @nodoc
abstract mixin class $CustomerQuoteListDtoCopyWith<$Res>  {
  factory $CustomerQuoteListDtoCopyWith(CustomerQuoteListDto value, $Res Function(CustomerQuoteListDto) _then) = _$CustomerQuoteListDtoCopyWithImpl;
@useResult
$Res call({
 List<CustomerQuoteDto> items, int total, int limit, int offset
});




}
/// @nodoc
class _$CustomerQuoteListDtoCopyWithImpl<$Res>
    implements $CustomerQuoteListDtoCopyWith<$Res> {
  _$CustomerQuoteListDtoCopyWithImpl(this._self, this._then);

  final CustomerQuoteListDto _self;
  final $Res Function(CustomerQuoteListDto) _then;

/// Create a copy of CustomerQuoteListDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(CustomerQuoteListDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CustomerQuoteDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerQuoteListDto].
extension CustomerQuoteListDtoPatterns on CustomerQuoteListDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerQuoteListDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerQuoteListDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerQuoteListDto value)  $default,){
final _that = this;
switch (_that) {
case _CustomerQuoteListDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerQuoteListDto value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerQuoteListDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CustomerQuoteDto> items,  int total,  int limit,  int offset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerQuoteListDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CustomerQuoteDto> items,  int total,  int limit,  int offset)  $default,) {final _that = this;
switch (_that) {
case _CustomerQuoteListDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CustomerQuoteDto> items,  int total,  int limit,  int offset)?  $default,) {final _that = this;
switch (_that) {
case _CustomerQuoteListDto() when $default != null:
return $default(_that.items,_that.total,_that.limit,_that.offset);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerQuoteListDto implements CustomerQuoteListDto {
  const _CustomerQuoteListDto({required  List<CustomerQuoteDto> items, required this.total, required this.limit, required this.offset}): _items = items;
  factory _CustomerQuoteListDto.fromJson(Map<String, dynamic> json) => _$CustomerQuoteListDtoFromJson(json);

 final  List<CustomerQuoteDto> _items;
@override List<CustomerQuoteDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int total;
@override final  int limit;
@override final  int offset;

/// Create a copy of CustomerQuoteListDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerQuoteListDtoCopyWith<_CustomerQuoteListDto> get copyWith => __$CustomerQuoteListDtoCopyWithImpl<_CustomerQuoteListDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerQuoteListDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerQuoteListDto&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),total,limit,offset);
}

@override
String toString() {
    return 'CustomerQuoteListDto(items: $items, total: $total, limit: $limit, offset: $offset)';
}


}

/// @nodoc
abstract mixin class _$CustomerQuoteListDtoCopyWith<$Res> implements $CustomerQuoteListDtoCopyWith<$Res> {
  factory _$CustomerQuoteListDtoCopyWith(_CustomerQuoteListDto value, $Res Function(_CustomerQuoteListDto) _then) = __$CustomerQuoteListDtoCopyWithImpl;
@override @useResult
$Res call({
 List<CustomerQuoteDto> items, int total, int limit, int offset
});




}
/// @nodoc
class __$CustomerQuoteListDtoCopyWithImpl<$Res>
    implements _$CustomerQuoteListDtoCopyWith<$Res> {
  __$CustomerQuoteListDtoCopyWithImpl(this._self, this._then);

  final _CustomerQuoteListDto _self;
  final $Res Function(_CustomerQuoteListDto) _then;

/// Create a copy of CustomerQuoteListDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(_CustomerQuoteListDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CustomerQuoteDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ShopQuoteRequestSummaryDto {

 String get id; String get status;@JsonKey(name: 'device_model') RequestDeviceDto? get deviceModel;@JsonKey(name: 'custom_device_label') String? get customDeviceLabel;@JsonKey(name: 'repair_category') RequestCategoryDto? get repairCategory; RequestAreaDto? get area;@JsonKey(name: 'submitted_at') DateTime? get submittedAt;@JsonKey(name: 'expires_at') DateTime? get expiresAt;
/// Create a copy of ShopQuoteRequestSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopQuoteRequestSummaryDtoCopyWith<ShopQuoteRequestSummaryDto> get copyWith => _$ShopQuoteRequestSummaryDtoCopyWithImpl<ShopQuoteRequestSummaryDto>(this as ShopQuoteRequestSummaryDto, _$identity);

  /// Serializes this ShopQuoteRequestSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShopQuoteRequestSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopQuoteRequestSummaryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.deviceModel, _this.deviceModel) || other.deviceModel == _this.deviceModel)&&(identical(other.customDeviceLabel, _this.customDeviceLabel) || other.customDeviceLabel == _this.customDeviceLabel)&&(identical(other.repairCategory, _this.repairCategory) || other.repairCategory == _this.repairCategory)&&(identical(other.area, _this.area) || other.area == _this.area)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShopQuoteRequestSummaryDto;
  return Object.hash(runtimeType,_this.id,_this.status,_this.deviceModel,_this.customDeviceLabel,_this.repairCategory,_this.area,_this.submittedAt,_this.expiresAt);
}

@override
String toString() {
  final _this = this as ShopQuoteRequestSummaryDto;
  return 'ShopQuoteRequestSummaryDto(id: ${_this.id}, status: ${_this.status}, deviceModel: ${_this.deviceModel}, customDeviceLabel: ${_this.customDeviceLabel}, repairCategory: ${_this.repairCategory}, area: ${_this.area}, submittedAt: ${_this.submittedAt}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $ShopQuoteRequestSummaryDtoCopyWith<$Res>  {
  factory $ShopQuoteRequestSummaryDtoCopyWith(ShopQuoteRequestSummaryDto value, $Res Function(ShopQuoteRequestSummaryDto) _then) = _$ShopQuoteRequestSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String status,@JsonKey(name: 'device_model') RequestDeviceDto? deviceModel,@JsonKey(name: 'custom_device_label') String? customDeviceLabel,@JsonKey(name: 'repair_category') RequestCategoryDto? repairCategory, RequestAreaDto? area,@JsonKey(name: 'submitted_at') DateTime? submittedAt,@JsonKey(name: 'expires_at') DateTime? expiresAt
});


$RequestDeviceDtoCopyWith<$Res>? get deviceModel;$RequestCategoryDtoCopyWith<$Res>? get repairCategory;$RequestAreaDtoCopyWith<$Res>? get area;

}
/// @nodoc
class _$ShopQuoteRequestSummaryDtoCopyWithImpl<$Res>
    implements $ShopQuoteRequestSummaryDtoCopyWith<$Res> {
  _$ShopQuoteRequestSummaryDtoCopyWithImpl(this._self, this._then);

  final ShopQuoteRequestSummaryDto _self;
  final $Res Function(ShopQuoteRequestSummaryDto) _then;

/// Create a copy of ShopQuoteRequestSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? deviceModel = freezed,Object? customDeviceLabel = freezed,Object? repairCategory = freezed,Object? area = freezed,Object? submittedAt = freezed,Object? expiresAt = freezed,}) {
  return _then(ShopQuoteRequestSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as RequestDeviceDto?,customDeviceLabel: freezed == customDeviceLabel ? _self.customDeviceLabel : customDeviceLabel // ignore: cast_nullable_to_non_nullable
as String?,repairCategory: freezed == repairCategory ? _self.repairCategory : repairCategory // ignore: cast_nullable_to_non_nullable
as RequestCategoryDto?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as RequestAreaDto?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of ShopQuoteRequestSummaryDto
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
}/// Create a copy of ShopQuoteRequestSummaryDto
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
}/// Create a copy of ShopQuoteRequestSummaryDto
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


/// Adds pattern-matching-related methods to [ShopQuoteRequestSummaryDto].
extension ShopQuoteRequestSummaryDtoPatterns on ShopQuoteRequestSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopQuoteRequestSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopQuoteRequestSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopQuoteRequestSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteRequestSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopQuoteRequestSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteRequestSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String status, @JsonKey(name: 'device_model')  RequestDeviceDto? deviceModel, @JsonKey(name: 'custom_device_label')  String? customDeviceLabel, @JsonKey(name: 'repair_category')  RequestCategoryDto? repairCategory,  RequestAreaDto? area, @JsonKey(name: 'submitted_at')  DateTime? submittedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopQuoteRequestSummaryDto() when $default != null:
return $default(_that.id,_that.status,_that.deviceModel,_that.customDeviceLabel,_that.repairCategory,_that.area,_that.submittedAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String status, @JsonKey(name: 'device_model')  RequestDeviceDto? deviceModel, @JsonKey(name: 'custom_device_label')  String? customDeviceLabel, @JsonKey(name: 'repair_category')  RequestCategoryDto? repairCategory,  RequestAreaDto? area, @JsonKey(name: 'submitted_at')  DateTime? submittedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteRequestSummaryDto():
return $default(_that.id,_that.status,_that.deviceModel,_that.customDeviceLabel,_that.repairCategory,_that.area,_that.submittedAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String status, @JsonKey(name: 'device_model')  RequestDeviceDto? deviceModel, @JsonKey(name: 'custom_device_label')  String? customDeviceLabel, @JsonKey(name: 'repair_category')  RequestCategoryDto? repairCategory,  RequestAreaDto? area, @JsonKey(name: 'submitted_at')  DateTime? submittedAt, @JsonKey(name: 'expires_at')  DateTime? expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteRequestSummaryDto() when $default != null:
return $default(_that.id,_that.status,_that.deviceModel,_that.customDeviceLabel,_that.repairCategory,_that.area,_that.submittedAt,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopQuoteRequestSummaryDto implements ShopQuoteRequestSummaryDto {
  const _ShopQuoteRequestSummaryDto({required this.id, required this.status, @JsonKey(name: 'device_model') this.deviceModel, @JsonKey(name: 'custom_device_label') this.customDeviceLabel, @JsonKey(name: 'repair_category') this.repairCategory, this.area, @JsonKey(name: 'submitted_at') this.submittedAt, @JsonKey(name: 'expires_at') this.expiresAt});
  factory _ShopQuoteRequestSummaryDto.fromJson(Map<String, dynamic> json) => _$ShopQuoteRequestSummaryDtoFromJson(json);

@override final  String id;
@override final  String status;
@override@JsonKey(name: 'device_model') final  RequestDeviceDto? deviceModel;
@override@JsonKey(name: 'custom_device_label') final  String? customDeviceLabel;
@override@JsonKey(name: 'repair_category') final  RequestCategoryDto? repairCategory;
@override final  RequestAreaDto? area;
@override@JsonKey(name: 'submitted_at') final  DateTime? submittedAt;
@override@JsonKey(name: 'expires_at') final  DateTime? expiresAt;

/// Create a copy of ShopQuoteRequestSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopQuoteRequestSummaryDtoCopyWith<_ShopQuoteRequestSummaryDto> get copyWith => __$ShopQuoteRequestSummaryDtoCopyWithImpl<_ShopQuoteRequestSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopQuoteRequestSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopQuoteRequestSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.deviceModel, deviceModel) || other.deviceModel == deviceModel)&&(identical(other.customDeviceLabel, customDeviceLabel) || other.customDeviceLabel == customDeviceLabel)&&(identical(other.repairCategory, repairCategory) || other.repairCategory == repairCategory)&&(identical(other.area, area) || other.area == area)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,deviceModel,customDeviceLabel,repairCategory,area,submittedAt,expiresAt);
}

@override
String toString() {
    return 'ShopQuoteRequestSummaryDto(id: $id, status: $status, deviceModel: $deviceModel, customDeviceLabel: $customDeviceLabel, repairCategory: $repairCategory, area: $area, submittedAt: $submittedAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$ShopQuoteRequestSummaryDtoCopyWith<$Res> implements $ShopQuoteRequestSummaryDtoCopyWith<$Res> {
  factory _$ShopQuoteRequestSummaryDtoCopyWith(_ShopQuoteRequestSummaryDto value, $Res Function(_ShopQuoteRequestSummaryDto) _then) = __$ShopQuoteRequestSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String status,@JsonKey(name: 'device_model') RequestDeviceDto? deviceModel,@JsonKey(name: 'custom_device_label') String? customDeviceLabel,@JsonKey(name: 'repair_category') RequestCategoryDto? repairCategory, RequestAreaDto? area,@JsonKey(name: 'submitted_at') DateTime? submittedAt,@JsonKey(name: 'expires_at') DateTime? expiresAt
});


@override $RequestDeviceDtoCopyWith<$Res>? get deviceModel;@override $RequestCategoryDtoCopyWith<$Res>? get repairCategory;@override $RequestAreaDtoCopyWith<$Res>? get area;

}
/// @nodoc
class __$ShopQuoteRequestSummaryDtoCopyWithImpl<$Res>
    implements _$ShopQuoteRequestSummaryDtoCopyWith<$Res> {
  __$ShopQuoteRequestSummaryDtoCopyWithImpl(this._self, this._then);

  final _ShopQuoteRequestSummaryDto _self;
  final $Res Function(_ShopQuoteRequestSummaryDto) _then;

/// Create a copy of ShopQuoteRequestSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? deviceModel = freezed,Object? customDeviceLabel = freezed,Object? repairCategory = freezed,Object? area = freezed,Object? submittedAt = freezed,Object? expiresAt = freezed,}) {
  return _then(_ShopQuoteRequestSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as RequestDeviceDto?,customDeviceLabel: freezed == customDeviceLabel ? _self.customDeviceLabel : customDeviceLabel // ignore: cast_nullable_to_non_nullable
as String?,repairCategory: freezed == repairCategory ? _self.repairCategory : repairCategory // ignore: cast_nullable_to_non_nullable
as RequestCategoryDto?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as RequestAreaDto?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of ShopQuoteRequestSummaryDto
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
}/// Create a copy of ShopQuoteRequestSummaryDto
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
}/// Create a copy of ShopQuoteRequestSummaryDto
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
mixin _$CustomerContactDto {

@JsonKey(name: 'full_name') String get fullName; String get phone;
/// Create a copy of CustomerContactDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerContactDtoCopyWith<CustomerContactDto> get copyWith => _$CustomerContactDtoCopyWithImpl<CustomerContactDto>(this as CustomerContactDto, _$identity);

  /// Serializes this CustomerContactDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerContactDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerContactDto&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerContactDto;
  return Object.hash(runtimeType,_this.fullName,_this.phone);
}

@override
String toString() {
  final _this = this as CustomerContactDto;
  return 'CustomerContactDto(fullName: ${_this.fullName}, phone: ${_this.phone})';
}


}

/// @nodoc
abstract mixin class $CustomerContactDtoCopyWith<$Res>  {
  factory $CustomerContactDtoCopyWith(CustomerContactDto value, $Res Function(CustomerContactDto) _then) = _$CustomerContactDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'full_name') String fullName, String phone
});




}
/// @nodoc
class _$CustomerContactDtoCopyWithImpl<$Res>
    implements $CustomerContactDtoCopyWith<$Res> {
  _$CustomerContactDtoCopyWithImpl(this._self, this._then);

  final CustomerContactDto _self;
  final $Res Function(CustomerContactDto) _then;

/// Create a copy of CustomerContactDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? phone = null,}) {
  return _then(CustomerContactDto(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerContactDto].
extension CustomerContactDtoPatterns on CustomerContactDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerContactDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerContactDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerContactDto value)  $default,){
final _that = this;
switch (_that) {
case _CustomerContactDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerContactDto value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerContactDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'full_name')  String fullName,  String phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerContactDto() when $default != null:
return $default(_that.fullName,_that.phone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'full_name')  String fullName,  String phone)  $default,) {final _that = this;
switch (_that) {
case _CustomerContactDto():
return $default(_that.fullName,_that.phone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'full_name')  String fullName,  String phone)?  $default,) {final _that = this;
switch (_that) {
case _CustomerContactDto() when $default != null:
return $default(_that.fullName,_that.phone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerContactDto implements CustomerContactDto {
  const _CustomerContactDto({@JsonKey(name: 'full_name') required this.fullName, required this.phone});
  factory _CustomerContactDto.fromJson(Map<String, dynamic> json) => _$CustomerContactDtoFromJson(json);

@override@JsonKey(name: 'full_name') final  String fullName;
@override final  String phone;

/// Create a copy of CustomerContactDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerContactDtoCopyWith<_CustomerContactDto> get copyWith => __$CustomerContactDtoCopyWithImpl<_CustomerContactDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerContactDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerContactDto&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fullName,phone);
}

@override
String toString() {
    return 'CustomerContactDto(fullName: $fullName, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$CustomerContactDtoCopyWith<$Res> implements $CustomerContactDtoCopyWith<$Res> {
  factory _$CustomerContactDtoCopyWith(_CustomerContactDto value, $Res Function(_CustomerContactDto) _then) = __$CustomerContactDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'full_name') String fullName, String phone
});




}
/// @nodoc
class __$CustomerContactDtoCopyWithImpl<$Res>
    implements _$CustomerContactDtoCopyWith<$Res> {
  __$CustomerContactDtoCopyWithImpl(this._self, this._then);

  final _CustomerContactDto _self;
  final $Res Function(_CustomerContactDto) _then;

/// Create a copy of CustomerContactDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? phone = null,}) {
  return _then(_CustomerContactDto(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ShopQuoteDto {

 String get id;@JsonKey(name: 'repair_request_id') String get repairRequestId; ShopQuoteRequestSummaryDto get request; String get status;@JsonKey(name: 'revision_no') int get revisionNo;@JsonKey(name: 'supersedes_quote') QuoteSupersedesDto? get supersedesQuote;@JsonKey(name: 'revision_reason') String? get revisionReason;@JsonKey(name: 'labour_cost_npr') int get labourCostNpr;@JsonKey(name: 'parts_cost_npr') int get partsCostNpr;@JsonKey(name: 'total_cost_npr') int get totalCostNpr;@JsonKey(name: 'part_quality') String get partQuality;@JsonKey(name: 'estimated_days_min') int get estimatedDaysMin;@JsonKey(name: 'estimated_days_max') int get estimatedDaysMax;@JsonKey(name: 'expires_at') DateTime get expiresAt;@JsonKey(name: 'warranty_days') int? get warrantyDays;@JsonKey(name: 'warranty_text') String? get warrantyText; String? get notes; String? get conditions;@JsonKey(name: 'viewed_at') DateTime? get viewedAt;@JsonKey(name: 'accepted_at') DateTime? get acceptedAt;@JsonKey(name: 'declined_at') DateTime? get declinedAt;@JsonKey(name: 'withdrawn_at') DateTime? get withdrawnAt;@JsonKey(name: 'share_phone') bool get sharePhone;@JsonKey(name: 'contact_share_consent_at') DateTime? get contactShareConsentAt;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;@JsonKey(name: 'customer_contact') CustomerContactDto? get customerContact;
/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopQuoteDtoCopyWith<ShopQuoteDto> get copyWith => _$ShopQuoteDtoCopyWithImpl<ShopQuoteDto>(this as ShopQuoteDto, _$identity);

  /// Serializes this ShopQuoteDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShopQuoteDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopQuoteDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.repairRequestId, _this.repairRequestId) || other.repairRequestId == _this.repairRequestId)&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.revisionNo, _this.revisionNo) || other.revisionNo == _this.revisionNo)&&(identical(other.supersedesQuote, _this.supersedesQuote) || other.supersedesQuote == _this.supersedesQuote)&&(identical(other.revisionReason, _this.revisionReason) || other.revisionReason == _this.revisionReason)&&(identical(other.labourCostNpr, _this.labourCostNpr) || other.labourCostNpr == _this.labourCostNpr)&&(identical(other.partsCostNpr, _this.partsCostNpr) || other.partsCostNpr == _this.partsCostNpr)&&(identical(other.totalCostNpr, _this.totalCostNpr) || other.totalCostNpr == _this.totalCostNpr)&&(identical(other.partQuality, _this.partQuality) || other.partQuality == _this.partQuality)&&(identical(other.estimatedDaysMin, _this.estimatedDaysMin) || other.estimatedDaysMin == _this.estimatedDaysMin)&&(identical(other.estimatedDaysMax, _this.estimatedDaysMax) || other.estimatedDaysMax == _this.estimatedDaysMax)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.warrantyDays, _this.warrantyDays) || other.warrantyDays == _this.warrantyDays)&&(identical(other.warrantyText, _this.warrantyText) || other.warrantyText == _this.warrantyText)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.conditions, _this.conditions) || other.conditions == _this.conditions)&&(identical(other.viewedAt, _this.viewedAt) || other.viewedAt == _this.viewedAt)&&(identical(other.acceptedAt, _this.acceptedAt) || other.acceptedAt == _this.acceptedAt)&&(identical(other.declinedAt, _this.declinedAt) || other.declinedAt == _this.declinedAt)&&(identical(other.withdrawnAt, _this.withdrawnAt) || other.withdrawnAt == _this.withdrawnAt)&&(identical(other.sharePhone, _this.sharePhone) || other.sharePhone == _this.sharePhone)&&(identical(other.contactShareConsentAt, _this.contactShareConsentAt) || other.contactShareConsentAt == _this.contactShareConsentAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.customerContact, _this.customerContact) || other.customerContact == _this.customerContact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShopQuoteDto;
  return Object.hashAll([runtimeType,_this.id,_this.repairRequestId,_this.request,_this.status,_this.revisionNo,_this.supersedesQuote,_this.revisionReason,_this.labourCostNpr,_this.partsCostNpr,_this.totalCostNpr,_this.partQuality,_this.estimatedDaysMin,_this.estimatedDaysMax,_this.expiresAt,_this.warrantyDays,_this.warrantyText,_this.notes,_this.conditions,_this.viewedAt,_this.acceptedAt,_this.declinedAt,_this.withdrawnAt,_this.sharePhone,_this.contactShareConsentAt,_this.createdAt,_this.updatedAt,_this.customerContact]);
}

@override
String toString() {
  final _this = this as ShopQuoteDto;
  return 'ShopQuoteDto(id: ${_this.id}, repairRequestId: ${_this.repairRequestId}, request: ${_this.request}, status: ${_this.status}, revisionNo: ${_this.revisionNo}, supersedesQuote: ${_this.supersedesQuote}, revisionReason: ${_this.revisionReason}, labourCostNpr: ${_this.labourCostNpr}, partsCostNpr: ${_this.partsCostNpr}, totalCostNpr: ${_this.totalCostNpr}, partQuality: ${_this.partQuality}, estimatedDaysMin: ${_this.estimatedDaysMin}, estimatedDaysMax: ${_this.estimatedDaysMax}, expiresAt: ${_this.expiresAt}, warrantyDays: ${_this.warrantyDays}, warrantyText: ${_this.warrantyText}, notes: ${_this.notes}, conditions: ${_this.conditions}, viewedAt: ${_this.viewedAt}, acceptedAt: ${_this.acceptedAt}, declinedAt: ${_this.declinedAt}, withdrawnAt: ${_this.withdrawnAt}, sharePhone: ${_this.sharePhone}, contactShareConsentAt: ${_this.contactShareConsentAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, customerContact: ${_this.customerContact})';
}


}

/// @nodoc
abstract mixin class $ShopQuoteDtoCopyWith<$Res>  {
  factory $ShopQuoteDtoCopyWith(ShopQuoteDto value, $Res Function(ShopQuoteDto) _then) = _$ShopQuoteDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'repair_request_id') String repairRequestId, ShopQuoteRequestSummaryDto request, String status,@JsonKey(name: 'revision_no') int revisionNo,@JsonKey(name: 'supersedes_quote') QuoteSupersedesDto? supersedesQuote,@JsonKey(name: 'revision_reason') String? revisionReason,@JsonKey(name: 'labour_cost_npr') int labourCostNpr,@JsonKey(name: 'parts_cost_npr') int partsCostNpr,@JsonKey(name: 'total_cost_npr') int totalCostNpr,@JsonKey(name: 'part_quality') String partQuality,@JsonKey(name: 'estimated_days_min') int estimatedDaysMin,@JsonKey(name: 'estimated_days_max') int estimatedDaysMax,@JsonKey(name: 'expires_at') DateTime expiresAt,@JsonKey(name: 'warranty_days') int? warrantyDays,@JsonKey(name: 'warranty_text') String? warrantyText, String? notes, String? conditions,@JsonKey(name: 'viewed_at') DateTime? viewedAt,@JsonKey(name: 'accepted_at') DateTime? acceptedAt,@JsonKey(name: 'declined_at') DateTime? declinedAt,@JsonKey(name: 'withdrawn_at') DateTime? withdrawnAt,@JsonKey(name: 'share_phone') bool sharePhone,@JsonKey(name: 'contact_share_consent_at') DateTime? contactShareConsentAt,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'customer_contact') CustomerContactDto? customerContact
});


$ShopQuoteRequestSummaryDtoCopyWith<$Res> get request;$QuoteSupersedesDtoCopyWith<$Res>? get supersedesQuote;$CustomerContactDtoCopyWith<$Res>? get customerContact;

}
/// @nodoc
class _$ShopQuoteDtoCopyWithImpl<$Res>
    implements $ShopQuoteDtoCopyWith<$Res> {
  _$ShopQuoteDtoCopyWithImpl(this._self, this._then);

  final ShopQuoteDto _self;
  final $Res Function(ShopQuoteDto) _then;

/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? repairRequestId = null,Object? request = null,Object? status = null,Object? revisionNo = null,Object? supersedesQuote = freezed,Object? revisionReason = freezed,Object? labourCostNpr = null,Object? partsCostNpr = null,Object? totalCostNpr = null,Object? partQuality = null,Object? estimatedDaysMin = null,Object? estimatedDaysMax = null,Object? expiresAt = null,Object? warrantyDays = freezed,Object? warrantyText = freezed,Object? notes = freezed,Object? conditions = freezed,Object? viewedAt = freezed,Object? acceptedAt = freezed,Object? declinedAt = freezed,Object? withdrawnAt = freezed,Object? sharePhone = null,Object? contactShareConsentAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? customerContact = freezed,}) {
  return _then(ShopQuoteDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,repairRequestId: null == repairRequestId ? _self.repairRequestId : repairRequestId // ignore: cast_nullable_to_non_nullable
as String,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as ShopQuoteRequestSummaryDto,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,revisionNo: null == revisionNo ? _self.revisionNo : revisionNo // ignore: cast_nullable_to_non_nullable
as int,supersedesQuote: freezed == supersedesQuote ? _self.supersedesQuote : supersedesQuote // ignore: cast_nullable_to_non_nullable
as QuoteSupersedesDto?,revisionReason: freezed == revisionReason ? _self.revisionReason : revisionReason // ignore: cast_nullable_to_non_nullable
as String?,labourCostNpr: null == labourCostNpr ? _self.labourCostNpr : labourCostNpr // ignore: cast_nullable_to_non_nullable
as int,partsCostNpr: null == partsCostNpr ? _self.partsCostNpr : partsCostNpr // ignore: cast_nullable_to_non_nullable
as int,totalCostNpr: null == totalCostNpr ? _self.totalCostNpr : totalCostNpr // ignore: cast_nullable_to_non_nullable
as int,partQuality: null == partQuality ? _self.partQuality : partQuality // ignore: cast_nullable_to_non_nullable
as String,estimatedDaysMin: null == estimatedDaysMin ? _self.estimatedDaysMin : estimatedDaysMin // ignore: cast_nullable_to_non_nullable
as int,estimatedDaysMax: null == estimatedDaysMax ? _self.estimatedDaysMax : estimatedDaysMax // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,warrantyDays: freezed == warrantyDays ? _self.warrantyDays : warrantyDays // ignore: cast_nullable_to_non_nullable
as int?,warrantyText: freezed == warrantyText ? _self.warrantyText : warrantyText // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,conditions: freezed == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as String?,viewedAt: freezed == viewedAt ? _self.viewedAt : viewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,declinedAt: freezed == declinedAt ? _self.declinedAt : declinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,withdrawnAt: freezed == withdrawnAt ? _self.withdrawnAt : withdrawnAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sharePhone: null == sharePhone ? _self.sharePhone : sharePhone // ignore: cast_nullable_to_non_nullable
as bool,contactShareConsentAt: freezed == contactShareConsentAt ? _self.contactShareConsentAt : contactShareConsentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,customerContact: freezed == customerContact ? _self.customerContact : customerContact // ignore: cast_nullable_to_non_nullable
as CustomerContactDto?,
  ));
}
/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopQuoteRequestSummaryDtoCopyWith<$Res> get request {
  
  return $ShopQuoteRequestSummaryDtoCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteSupersedesDtoCopyWith<$Res>? get supersedesQuote {
    if (_self.supersedesQuote == null) {
    return null;
  }

  return $QuoteSupersedesDtoCopyWith<$Res>(_self.supersedesQuote!, (value) {
    return _then(_self.copyWith(supersedesQuote: value));
  });
}/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerContactDtoCopyWith<$Res>? get customerContact {
    if (_self.customerContact == null) {
    return null;
  }

  return $CustomerContactDtoCopyWith<$Res>(_self.customerContact!, (value) {
    return _then(_self.copyWith(customerContact: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShopQuoteDto].
extension ShopQuoteDtoPatterns on ShopQuoteDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopQuoteDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopQuoteDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopQuoteDto value)  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopQuoteDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'repair_request_id')  String repairRequestId,  ShopQuoteRequestSummaryDto request,  String status, @JsonKey(name: 'revision_no')  int revisionNo, @JsonKey(name: 'supersedes_quote')  QuoteSupersedesDto? supersedesQuote, @JsonKey(name: 'revision_reason')  String? revisionReason, @JsonKey(name: 'labour_cost_npr')  int labourCostNpr, @JsonKey(name: 'parts_cost_npr')  int partsCostNpr, @JsonKey(name: 'total_cost_npr')  int totalCostNpr, @JsonKey(name: 'part_quality')  String partQuality, @JsonKey(name: 'estimated_days_min')  int estimatedDaysMin, @JsonKey(name: 'estimated_days_max')  int estimatedDaysMax, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'warranty_days')  int? warrantyDays, @JsonKey(name: 'warranty_text')  String? warrantyText,  String? notes,  String? conditions, @JsonKey(name: 'viewed_at')  DateTime? viewedAt, @JsonKey(name: 'accepted_at')  DateTime? acceptedAt, @JsonKey(name: 'declined_at')  DateTime? declinedAt, @JsonKey(name: 'withdrawn_at')  DateTime? withdrawnAt, @JsonKey(name: 'share_phone')  bool sharePhone, @JsonKey(name: 'contact_share_consent_at')  DateTime? contactShareConsentAt, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'customer_contact')  CustomerContactDto? customerContact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopQuoteDto() when $default != null:
return $default(_that.id,_that.repairRequestId,_that.request,_that.status,_that.revisionNo,_that.supersedesQuote,_that.revisionReason,_that.labourCostNpr,_that.partsCostNpr,_that.totalCostNpr,_that.partQuality,_that.estimatedDaysMin,_that.estimatedDaysMax,_that.expiresAt,_that.warrantyDays,_that.warrantyText,_that.notes,_that.conditions,_that.viewedAt,_that.acceptedAt,_that.declinedAt,_that.withdrawnAt,_that.sharePhone,_that.contactShareConsentAt,_that.createdAt,_that.updatedAt,_that.customerContact);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'repair_request_id')  String repairRequestId,  ShopQuoteRequestSummaryDto request,  String status, @JsonKey(name: 'revision_no')  int revisionNo, @JsonKey(name: 'supersedes_quote')  QuoteSupersedesDto? supersedesQuote, @JsonKey(name: 'revision_reason')  String? revisionReason, @JsonKey(name: 'labour_cost_npr')  int labourCostNpr, @JsonKey(name: 'parts_cost_npr')  int partsCostNpr, @JsonKey(name: 'total_cost_npr')  int totalCostNpr, @JsonKey(name: 'part_quality')  String partQuality, @JsonKey(name: 'estimated_days_min')  int estimatedDaysMin, @JsonKey(name: 'estimated_days_max')  int estimatedDaysMax, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'warranty_days')  int? warrantyDays, @JsonKey(name: 'warranty_text')  String? warrantyText,  String? notes,  String? conditions, @JsonKey(name: 'viewed_at')  DateTime? viewedAt, @JsonKey(name: 'accepted_at')  DateTime? acceptedAt, @JsonKey(name: 'declined_at')  DateTime? declinedAt, @JsonKey(name: 'withdrawn_at')  DateTime? withdrawnAt, @JsonKey(name: 'share_phone')  bool sharePhone, @JsonKey(name: 'contact_share_consent_at')  DateTime? contactShareConsentAt, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'customer_contact')  CustomerContactDto? customerContact)  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteDto():
return $default(_that.id,_that.repairRequestId,_that.request,_that.status,_that.revisionNo,_that.supersedesQuote,_that.revisionReason,_that.labourCostNpr,_that.partsCostNpr,_that.totalCostNpr,_that.partQuality,_that.estimatedDaysMin,_that.estimatedDaysMax,_that.expiresAt,_that.warrantyDays,_that.warrantyText,_that.notes,_that.conditions,_that.viewedAt,_that.acceptedAt,_that.declinedAt,_that.withdrawnAt,_that.sharePhone,_that.contactShareConsentAt,_that.createdAt,_that.updatedAt,_that.customerContact);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'repair_request_id')  String repairRequestId,  ShopQuoteRequestSummaryDto request,  String status, @JsonKey(name: 'revision_no')  int revisionNo, @JsonKey(name: 'supersedes_quote')  QuoteSupersedesDto? supersedesQuote, @JsonKey(name: 'revision_reason')  String? revisionReason, @JsonKey(name: 'labour_cost_npr')  int labourCostNpr, @JsonKey(name: 'parts_cost_npr')  int partsCostNpr, @JsonKey(name: 'total_cost_npr')  int totalCostNpr, @JsonKey(name: 'part_quality')  String partQuality, @JsonKey(name: 'estimated_days_min')  int estimatedDaysMin, @JsonKey(name: 'estimated_days_max')  int estimatedDaysMax, @JsonKey(name: 'expires_at')  DateTime expiresAt, @JsonKey(name: 'warranty_days')  int? warrantyDays, @JsonKey(name: 'warranty_text')  String? warrantyText,  String? notes,  String? conditions, @JsonKey(name: 'viewed_at')  DateTime? viewedAt, @JsonKey(name: 'accepted_at')  DateTime? acceptedAt, @JsonKey(name: 'declined_at')  DateTime? declinedAt, @JsonKey(name: 'withdrawn_at')  DateTime? withdrawnAt, @JsonKey(name: 'share_phone')  bool sharePhone, @JsonKey(name: 'contact_share_consent_at')  DateTime? contactShareConsentAt, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'customer_contact')  CustomerContactDto? customerContact)?  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteDto() when $default != null:
return $default(_that.id,_that.repairRequestId,_that.request,_that.status,_that.revisionNo,_that.supersedesQuote,_that.revisionReason,_that.labourCostNpr,_that.partsCostNpr,_that.totalCostNpr,_that.partQuality,_that.estimatedDaysMin,_that.estimatedDaysMax,_that.expiresAt,_that.warrantyDays,_that.warrantyText,_that.notes,_that.conditions,_that.viewedAt,_that.acceptedAt,_that.declinedAt,_that.withdrawnAt,_that.sharePhone,_that.contactShareConsentAt,_that.createdAt,_that.updatedAt,_that.customerContact);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopQuoteDto implements ShopQuoteDto {
  const _ShopQuoteDto({required this.id, @JsonKey(name: 'repair_request_id') required this.repairRequestId, required this.request, required this.status, @JsonKey(name: 'revision_no') required this.revisionNo, @JsonKey(name: 'supersedes_quote') this.supersedesQuote, @JsonKey(name: 'revision_reason') this.revisionReason, @JsonKey(name: 'labour_cost_npr') required this.labourCostNpr, @JsonKey(name: 'parts_cost_npr') required this.partsCostNpr, @JsonKey(name: 'total_cost_npr') required this.totalCostNpr, @JsonKey(name: 'part_quality') required this.partQuality, @JsonKey(name: 'estimated_days_min') required this.estimatedDaysMin, @JsonKey(name: 'estimated_days_max') required this.estimatedDaysMax, @JsonKey(name: 'expires_at') required this.expiresAt, @JsonKey(name: 'warranty_days') this.warrantyDays, @JsonKey(name: 'warranty_text') this.warrantyText, this.notes, this.conditions, @JsonKey(name: 'viewed_at') this.viewedAt, @JsonKey(name: 'accepted_at') this.acceptedAt, @JsonKey(name: 'declined_at') this.declinedAt, @JsonKey(name: 'withdrawn_at') this.withdrawnAt, @JsonKey(name: 'share_phone') this.sharePhone = false, @JsonKey(name: 'contact_share_consent_at') this.contactShareConsentAt, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'customer_contact') this.customerContact});
  factory _ShopQuoteDto.fromJson(Map<String, dynamic> json) => _$ShopQuoteDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'repair_request_id') final  String repairRequestId;
@override final  ShopQuoteRequestSummaryDto request;
@override final  String status;
@override@JsonKey(name: 'revision_no') final  int revisionNo;
@override@JsonKey(name: 'supersedes_quote') final  QuoteSupersedesDto? supersedesQuote;
@override@JsonKey(name: 'revision_reason') final  String? revisionReason;
@override@JsonKey(name: 'labour_cost_npr') final  int labourCostNpr;
@override@JsonKey(name: 'parts_cost_npr') final  int partsCostNpr;
@override@JsonKey(name: 'total_cost_npr') final  int totalCostNpr;
@override@JsonKey(name: 'part_quality') final  String partQuality;
@override@JsonKey(name: 'estimated_days_min') final  int estimatedDaysMin;
@override@JsonKey(name: 'estimated_days_max') final  int estimatedDaysMax;
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;
@override@JsonKey(name: 'warranty_days') final  int? warrantyDays;
@override@JsonKey(name: 'warranty_text') final  String? warrantyText;
@override final  String? notes;
@override final  String? conditions;
@override@JsonKey(name: 'viewed_at') final  DateTime? viewedAt;
@override@JsonKey(name: 'accepted_at') final  DateTime? acceptedAt;
@override@JsonKey(name: 'declined_at') final  DateTime? declinedAt;
@override@JsonKey(name: 'withdrawn_at') final  DateTime? withdrawnAt;
@override@JsonKey(name: 'share_phone') final  bool sharePhone;
@override@JsonKey(name: 'contact_share_consent_at') final  DateTime? contactShareConsentAt;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override@JsonKey(name: 'customer_contact') final  CustomerContactDto? customerContact;

/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopQuoteDtoCopyWith<_ShopQuoteDto> get copyWith => __$ShopQuoteDtoCopyWithImpl<_ShopQuoteDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopQuoteDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopQuoteDto&&(identical(other.id, id) || other.id == id)&&(identical(other.repairRequestId, repairRequestId) || other.repairRequestId == repairRequestId)&&(identical(other.request, request) || other.request == request)&&(identical(other.status, status) || other.status == status)&&(identical(other.revisionNo, revisionNo) || other.revisionNo == revisionNo)&&(identical(other.supersedesQuote, supersedesQuote) || other.supersedesQuote == supersedesQuote)&&(identical(other.revisionReason, revisionReason) || other.revisionReason == revisionReason)&&(identical(other.labourCostNpr, labourCostNpr) || other.labourCostNpr == labourCostNpr)&&(identical(other.partsCostNpr, partsCostNpr) || other.partsCostNpr == partsCostNpr)&&(identical(other.totalCostNpr, totalCostNpr) || other.totalCostNpr == totalCostNpr)&&(identical(other.partQuality, partQuality) || other.partQuality == partQuality)&&(identical(other.estimatedDaysMin, estimatedDaysMin) || other.estimatedDaysMin == estimatedDaysMin)&&(identical(other.estimatedDaysMax, estimatedDaysMax) || other.estimatedDaysMax == estimatedDaysMax)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.warrantyDays, warrantyDays) || other.warrantyDays == warrantyDays)&&(identical(other.warrantyText, warrantyText) || other.warrantyText == warrantyText)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.conditions, conditions) || other.conditions == conditions)&&(identical(other.viewedAt, viewedAt) || other.viewedAt == viewedAt)&&(identical(other.acceptedAt, acceptedAt) || other.acceptedAt == acceptedAt)&&(identical(other.declinedAt, declinedAt) || other.declinedAt == declinedAt)&&(identical(other.withdrawnAt, withdrawnAt) || other.withdrawnAt == withdrawnAt)&&(identical(other.sharePhone, sharePhone) || other.sharePhone == sharePhone)&&(identical(other.contactShareConsentAt, contactShareConsentAt) || other.contactShareConsentAt == contactShareConsentAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.customerContact, customerContact) || other.customerContact == customerContact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,repairRequestId,request,status,revisionNo,supersedesQuote,revisionReason,labourCostNpr,partsCostNpr,totalCostNpr,partQuality,estimatedDaysMin,estimatedDaysMax,expiresAt,warrantyDays,warrantyText,notes,conditions,viewedAt,acceptedAt,declinedAt,withdrawnAt,sharePhone,contactShareConsentAt,createdAt,updatedAt,customerContact]);
}

@override
String toString() {
    return 'ShopQuoteDto(id: $id, repairRequestId: $repairRequestId, request: $request, status: $status, revisionNo: $revisionNo, supersedesQuote: $supersedesQuote, revisionReason: $revisionReason, labourCostNpr: $labourCostNpr, partsCostNpr: $partsCostNpr, totalCostNpr: $totalCostNpr, partQuality: $partQuality, estimatedDaysMin: $estimatedDaysMin, estimatedDaysMax: $estimatedDaysMax, expiresAt: $expiresAt, warrantyDays: $warrantyDays, warrantyText: $warrantyText, notes: $notes, conditions: $conditions, viewedAt: $viewedAt, acceptedAt: $acceptedAt, declinedAt: $declinedAt, withdrawnAt: $withdrawnAt, sharePhone: $sharePhone, contactShareConsentAt: $contactShareConsentAt, createdAt: $createdAt, updatedAt: $updatedAt, customerContact: $customerContact)';
}


}

/// @nodoc
abstract mixin class _$ShopQuoteDtoCopyWith<$Res> implements $ShopQuoteDtoCopyWith<$Res> {
  factory _$ShopQuoteDtoCopyWith(_ShopQuoteDto value, $Res Function(_ShopQuoteDto) _then) = __$ShopQuoteDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'repair_request_id') String repairRequestId, ShopQuoteRequestSummaryDto request, String status,@JsonKey(name: 'revision_no') int revisionNo,@JsonKey(name: 'supersedes_quote') QuoteSupersedesDto? supersedesQuote,@JsonKey(name: 'revision_reason') String? revisionReason,@JsonKey(name: 'labour_cost_npr') int labourCostNpr,@JsonKey(name: 'parts_cost_npr') int partsCostNpr,@JsonKey(name: 'total_cost_npr') int totalCostNpr,@JsonKey(name: 'part_quality') String partQuality,@JsonKey(name: 'estimated_days_min') int estimatedDaysMin,@JsonKey(name: 'estimated_days_max') int estimatedDaysMax,@JsonKey(name: 'expires_at') DateTime expiresAt,@JsonKey(name: 'warranty_days') int? warrantyDays,@JsonKey(name: 'warranty_text') String? warrantyText, String? notes, String? conditions,@JsonKey(name: 'viewed_at') DateTime? viewedAt,@JsonKey(name: 'accepted_at') DateTime? acceptedAt,@JsonKey(name: 'declined_at') DateTime? declinedAt,@JsonKey(name: 'withdrawn_at') DateTime? withdrawnAt,@JsonKey(name: 'share_phone') bool sharePhone,@JsonKey(name: 'contact_share_consent_at') DateTime? contactShareConsentAt,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'customer_contact') CustomerContactDto? customerContact
});


@override $ShopQuoteRequestSummaryDtoCopyWith<$Res> get request;@override $QuoteSupersedesDtoCopyWith<$Res>? get supersedesQuote;@override $CustomerContactDtoCopyWith<$Res>? get customerContact;

}
/// @nodoc
class __$ShopQuoteDtoCopyWithImpl<$Res>
    implements _$ShopQuoteDtoCopyWith<$Res> {
  __$ShopQuoteDtoCopyWithImpl(this._self, this._then);

  final _ShopQuoteDto _self;
  final $Res Function(_ShopQuoteDto) _then;

/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? repairRequestId = null,Object? request = null,Object? status = null,Object? revisionNo = null,Object? supersedesQuote = freezed,Object? revisionReason = freezed,Object? labourCostNpr = null,Object? partsCostNpr = null,Object? totalCostNpr = null,Object? partQuality = null,Object? estimatedDaysMin = null,Object? estimatedDaysMax = null,Object? expiresAt = null,Object? warrantyDays = freezed,Object? warrantyText = freezed,Object? notes = freezed,Object? conditions = freezed,Object? viewedAt = freezed,Object? acceptedAt = freezed,Object? declinedAt = freezed,Object? withdrawnAt = freezed,Object? sharePhone = null,Object? contactShareConsentAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? customerContact = freezed,}) {
  return _then(_ShopQuoteDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,repairRequestId: null == repairRequestId ? _self.repairRequestId : repairRequestId // ignore: cast_nullable_to_non_nullable
as String,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as ShopQuoteRequestSummaryDto,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,revisionNo: null == revisionNo ? _self.revisionNo : revisionNo // ignore: cast_nullable_to_non_nullable
as int,supersedesQuote: freezed == supersedesQuote ? _self.supersedesQuote : supersedesQuote // ignore: cast_nullable_to_non_nullable
as QuoteSupersedesDto?,revisionReason: freezed == revisionReason ? _self.revisionReason : revisionReason // ignore: cast_nullable_to_non_nullable
as String?,labourCostNpr: null == labourCostNpr ? _self.labourCostNpr : labourCostNpr // ignore: cast_nullable_to_non_nullable
as int,partsCostNpr: null == partsCostNpr ? _self.partsCostNpr : partsCostNpr // ignore: cast_nullable_to_non_nullable
as int,totalCostNpr: null == totalCostNpr ? _self.totalCostNpr : totalCostNpr // ignore: cast_nullable_to_non_nullable
as int,partQuality: null == partQuality ? _self.partQuality : partQuality // ignore: cast_nullable_to_non_nullable
as String,estimatedDaysMin: null == estimatedDaysMin ? _self.estimatedDaysMin : estimatedDaysMin // ignore: cast_nullable_to_non_nullable
as int,estimatedDaysMax: null == estimatedDaysMax ? _self.estimatedDaysMax : estimatedDaysMax // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,warrantyDays: freezed == warrantyDays ? _self.warrantyDays : warrantyDays // ignore: cast_nullable_to_non_nullable
as int?,warrantyText: freezed == warrantyText ? _self.warrantyText : warrantyText // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,conditions: freezed == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as String?,viewedAt: freezed == viewedAt ? _self.viewedAt : viewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,declinedAt: freezed == declinedAt ? _self.declinedAt : declinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,withdrawnAt: freezed == withdrawnAt ? _self.withdrawnAt : withdrawnAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sharePhone: null == sharePhone ? _self.sharePhone : sharePhone // ignore: cast_nullable_to_non_nullable
as bool,contactShareConsentAt: freezed == contactShareConsentAt ? _self.contactShareConsentAt : contactShareConsentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,customerContact: freezed == customerContact ? _self.customerContact : customerContact // ignore: cast_nullable_to_non_nullable
as CustomerContactDto?,
  ));
}

/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopQuoteRequestSummaryDtoCopyWith<$Res> get request {
  
  return $ShopQuoteRequestSummaryDtoCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteSupersedesDtoCopyWith<$Res>? get supersedesQuote {
    if (_self.supersedesQuote == null) {
    return null;
  }

  return $QuoteSupersedesDtoCopyWith<$Res>(_self.supersedesQuote!, (value) {
    return _then(_self.copyWith(supersedesQuote: value));
  });
}/// Create a copy of ShopQuoteDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerContactDtoCopyWith<$Res>? get customerContact {
    if (_self.customerContact == null) {
    return null;
  }

  return $CustomerContactDtoCopyWith<$Res>(_self.customerContact!, (value) {
    return _then(_self.copyWith(customerContact: value));
  });
}
}


/// @nodoc
mixin _$ShopQuoteListDto {

 List<ShopQuoteDto> get items; int get total; int get limit; int get offset;
/// Create a copy of ShopQuoteListDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopQuoteListDtoCopyWith<ShopQuoteListDto> get copyWith => _$ShopQuoteListDtoCopyWithImpl<ShopQuoteListDto>(this as ShopQuoteListDto, _$identity);

  /// Serializes this ShopQuoteListDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShopQuoteListDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopQuoteListDto&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShopQuoteListDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.total,_this.limit,_this.offset);
}

@override
String toString() {
  final _this = this as ShopQuoteListDto;
  return 'ShopQuoteListDto(items: ${_this.items}, total: ${_this.total}, limit: ${_this.limit}, offset: ${_this.offset})';
}


}

/// @nodoc
abstract mixin class $ShopQuoteListDtoCopyWith<$Res>  {
  factory $ShopQuoteListDtoCopyWith(ShopQuoteListDto value, $Res Function(ShopQuoteListDto) _then) = _$ShopQuoteListDtoCopyWithImpl;
@useResult
$Res call({
 List<ShopQuoteDto> items, int total, int limit, int offset
});




}
/// @nodoc
class _$ShopQuoteListDtoCopyWithImpl<$Res>
    implements $ShopQuoteListDtoCopyWith<$Res> {
  _$ShopQuoteListDtoCopyWithImpl(this._self, this._then);

  final ShopQuoteListDto _self;
  final $Res Function(ShopQuoteListDto) _then;

/// Create a copy of ShopQuoteListDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(ShopQuoteListDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ShopQuoteDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ShopQuoteListDto].
extension ShopQuoteListDtoPatterns on ShopQuoteListDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopQuoteListDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopQuoteListDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopQuoteListDto value)  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteListDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopQuoteListDto value)?  $default,){
final _that = this;
switch (_that) {
case _ShopQuoteListDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ShopQuoteDto> items,  int total,  int limit,  int offset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopQuoteListDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ShopQuoteDto> items,  int total,  int limit,  int offset)  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteListDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ShopQuoteDto> items,  int total,  int limit,  int offset)?  $default,) {final _that = this;
switch (_that) {
case _ShopQuoteListDto() when $default != null:
return $default(_that.items,_that.total,_that.limit,_that.offset);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopQuoteListDto implements ShopQuoteListDto {
  const _ShopQuoteListDto({required  List<ShopQuoteDto> items, required this.total, required this.limit, required this.offset}): _items = items;
  factory _ShopQuoteListDto.fromJson(Map<String, dynamic> json) => _$ShopQuoteListDtoFromJson(json);

 final  List<ShopQuoteDto> _items;
@override List<ShopQuoteDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int total;
@override final  int limit;
@override final  int offset;

/// Create a copy of ShopQuoteListDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopQuoteListDtoCopyWith<_ShopQuoteListDto> get copyWith => __$ShopQuoteListDtoCopyWithImpl<_ShopQuoteListDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopQuoteListDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopQuoteListDto&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),total,limit,offset);
}

@override
String toString() {
    return 'ShopQuoteListDto(items: $items, total: $total, limit: $limit, offset: $offset)';
}


}

/// @nodoc
abstract mixin class _$ShopQuoteListDtoCopyWith<$Res> implements $ShopQuoteListDtoCopyWith<$Res> {
  factory _$ShopQuoteListDtoCopyWith(_ShopQuoteListDto value, $Res Function(_ShopQuoteListDto) _then) = __$ShopQuoteListDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ShopQuoteDto> items, int total, int limit, int offset
});




}
/// @nodoc
class __$ShopQuoteListDtoCopyWithImpl<$Res>
    implements _$ShopQuoteListDtoCopyWith<$Res> {
  __$ShopQuoteListDtoCopyWithImpl(this._self, this._then);

  final _ShopQuoteListDto _self;
  final $Res Function(_ShopQuoteListDto) _then;

/// Create a copy of ShopQuoteListDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(_ShopQuoteListDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ShopQuoteDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$QuoteHistoryEntryDto {

 String get id;@JsonKey(name: 'from_status') String? get fromStatus;@JsonKey(name: 'to_status') String get toStatus; String get actor; String? get reason;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of QuoteHistoryEntryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteHistoryEntryDtoCopyWith<QuoteHistoryEntryDto> get copyWith => _$QuoteHistoryEntryDtoCopyWithImpl<QuoteHistoryEntryDto>(this as QuoteHistoryEntryDto, _$identity);

  /// Serializes this QuoteHistoryEntryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuoteHistoryEntryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteHistoryEntryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fromStatus, _this.fromStatus) || other.fromStatus == _this.fromStatus)&&(identical(other.toStatus, _this.toStatus) || other.toStatus == _this.toStatus)&&(identical(other.actor, _this.actor) || other.actor == _this.actor)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuoteHistoryEntryDto;
  return Object.hash(runtimeType,_this.id,_this.fromStatus,_this.toStatus,_this.actor,_this.reason,_this.createdAt);
}

@override
String toString() {
  final _this = this as QuoteHistoryEntryDto;
  return 'QuoteHistoryEntryDto(id: ${_this.id}, fromStatus: ${_this.fromStatus}, toStatus: ${_this.toStatus}, actor: ${_this.actor}, reason: ${_this.reason}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $QuoteHistoryEntryDtoCopyWith<$Res>  {
  factory $QuoteHistoryEntryDtoCopyWith(QuoteHistoryEntryDto value, $Res Function(QuoteHistoryEntryDto) _then) = _$QuoteHistoryEntryDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'from_status') String? fromStatus,@JsonKey(name: 'to_status') String toStatus, String actor, String? reason,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$QuoteHistoryEntryDtoCopyWithImpl<$Res>
    implements $QuoteHistoryEntryDtoCopyWith<$Res> {
  _$QuoteHistoryEntryDtoCopyWithImpl(this._self, this._then);

  final QuoteHistoryEntryDto _self;
  final $Res Function(QuoteHistoryEntryDto) _then;

/// Create a copy of QuoteHistoryEntryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fromStatus = freezed,Object? toStatus = null,Object? actor = null,Object? reason = freezed,Object? createdAt = null,}) {
  return _then(QuoteHistoryEntryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromStatus: freezed == fromStatus ? _self.fromStatus : fromStatus // ignore: cast_nullable_to_non_nullable
as String?,toStatus: null == toStatus ? _self.toStatus : toStatus // ignore: cast_nullable_to_non_nullable
as String,actor: null == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [QuoteHistoryEntryDto].
extension QuoteHistoryEntryDtoPatterns on QuoteHistoryEntryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuoteHistoryEntryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuoteHistoryEntryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuoteHistoryEntryDto value)  $default,){
final _that = this;
switch (_that) {
case _QuoteHistoryEntryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuoteHistoryEntryDto value)?  $default,){
final _that = this;
switch (_that) {
case _QuoteHistoryEntryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'from_status')  String? fromStatus, @JsonKey(name: 'to_status')  String toStatus,  String actor,  String? reason, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuoteHistoryEntryDto() when $default != null:
return $default(_that.id,_that.fromStatus,_that.toStatus,_that.actor,_that.reason,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'from_status')  String? fromStatus, @JsonKey(name: 'to_status')  String toStatus,  String actor,  String? reason, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _QuoteHistoryEntryDto():
return $default(_that.id,_that.fromStatus,_that.toStatus,_that.actor,_that.reason,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'from_status')  String? fromStatus, @JsonKey(name: 'to_status')  String toStatus,  String actor,  String? reason, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _QuoteHistoryEntryDto() when $default != null:
return $default(_that.id,_that.fromStatus,_that.toStatus,_that.actor,_that.reason,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuoteHistoryEntryDto implements QuoteHistoryEntryDto {
  const _QuoteHistoryEntryDto({required this.id, @JsonKey(name: 'from_status') this.fromStatus, @JsonKey(name: 'to_status') required this.toStatus, required this.actor, this.reason, @JsonKey(name: 'created_at') required this.createdAt});
  factory _QuoteHistoryEntryDto.fromJson(Map<String, dynamic> json) => _$QuoteHistoryEntryDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'from_status') final  String? fromStatus;
@override@JsonKey(name: 'to_status') final  String toStatus;
@override final  String actor;
@override final  String? reason;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of QuoteHistoryEntryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteHistoryEntryDtoCopyWith<_QuoteHistoryEntryDto> get copyWith => __$QuoteHistoryEntryDtoCopyWithImpl<_QuoteHistoryEntryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuoteHistoryEntryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuoteHistoryEntryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.fromStatus, fromStatus) || other.fromStatus == fromStatus)&&(identical(other.toStatus, toStatus) || other.toStatus == toStatus)&&(identical(other.actor, actor) || other.actor == actor)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromStatus,toStatus,actor,reason,createdAt);
}

@override
String toString() {
    return 'QuoteHistoryEntryDto(id: $id, fromStatus: $fromStatus, toStatus: $toStatus, actor: $actor, reason: $reason, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$QuoteHistoryEntryDtoCopyWith<$Res> implements $QuoteHistoryEntryDtoCopyWith<$Res> {
  factory _$QuoteHistoryEntryDtoCopyWith(_QuoteHistoryEntryDto value, $Res Function(_QuoteHistoryEntryDto) _then) = __$QuoteHistoryEntryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'from_status') String? fromStatus,@JsonKey(name: 'to_status') String toStatus, String actor, String? reason,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$QuoteHistoryEntryDtoCopyWithImpl<$Res>
    implements _$QuoteHistoryEntryDtoCopyWith<$Res> {
  __$QuoteHistoryEntryDtoCopyWithImpl(this._self, this._then);

  final _QuoteHistoryEntryDto _self;
  final $Res Function(_QuoteHistoryEntryDto) _then;

/// Create a copy of QuoteHistoryEntryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromStatus = freezed,Object? toStatus = null,Object? actor = null,Object? reason = freezed,Object? createdAt = null,}) {
  return _then(_QuoteHistoryEntryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromStatus: freezed == fromStatus ? _self.fromStatus : fromStatus // ignore: cast_nullable_to_non_nullable
as String?,toStatus: null == toStatus ? _self.toStatus : toStatus // ignore: cast_nullable_to_non_nullable
as String,actor: null == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$QuoteHistoryListDto {

 List<QuoteHistoryEntryDto> get items; int get total; int get limit; int get offset;
/// Create a copy of QuoteHistoryListDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteHistoryListDtoCopyWith<QuoteHistoryListDto> get copyWith => _$QuoteHistoryListDtoCopyWithImpl<QuoteHistoryListDto>(this as QuoteHistoryListDto, _$identity);

  /// Serializes this QuoteHistoryListDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuoteHistoryListDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuoteHistoryListDto&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuoteHistoryListDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.total,_this.limit,_this.offset);
}

@override
String toString() {
  final _this = this as QuoteHistoryListDto;
  return 'QuoteHistoryListDto(items: ${_this.items}, total: ${_this.total}, limit: ${_this.limit}, offset: ${_this.offset})';
}


}

/// @nodoc
abstract mixin class $QuoteHistoryListDtoCopyWith<$Res>  {
  factory $QuoteHistoryListDtoCopyWith(QuoteHistoryListDto value, $Res Function(QuoteHistoryListDto) _then) = _$QuoteHistoryListDtoCopyWithImpl;
@useResult
$Res call({
 List<QuoteHistoryEntryDto> items, int total, int limit, int offset
});




}
/// @nodoc
class _$QuoteHistoryListDtoCopyWithImpl<$Res>
    implements $QuoteHistoryListDtoCopyWith<$Res> {
  _$QuoteHistoryListDtoCopyWithImpl(this._self, this._then);

  final QuoteHistoryListDto _self;
  final $Res Function(QuoteHistoryListDto) _then;

/// Create a copy of QuoteHistoryListDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(QuoteHistoryListDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<QuoteHistoryEntryDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [QuoteHistoryListDto].
extension QuoteHistoryListDtoPatterns on QuoteHistoryListDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuoteHistoryListDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuoteHistoryListDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuoteHistoryListDto value)  $default,){
final _that = this;
switch (_that) {
case _QuoteHistoryListDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuoteHistoryListDto value)?  $default,){
final _that = this;
switch (_that) {
case _QuoteHistoryListDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<QuoteHistoryEntryDto> items,  int total,  int limit,  int offset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuoteHistoryListDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<QuoteHistoryEntryDto> items,  int total,  int limit,  int offset)  $default,) {final _that = this;
switch (_that) {
case _QuoteHistoryListDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<QuoteHistoryEntryDto> items,  int total,  int limit,  int offset)?  $default,) {final _that = this;
switch (_that) {
case _QuoteHistoryListDto() when $default != null:
return $default(_that.items,_that.total,_that.limit,_that.offset);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuoteHistoryListDto implements QuoteHistoryListDto {
  const _QuoteHistoryListDto({required  List<QuoteHistoryEntryDto> items, required this.total, required this.limit, required this.offset}): _items = items;
  factory _QuoteHistoryListDto.fromJson(Map<String, dynamic> json) => _$QuoteHistoryListDtoFromJson(json);

 final  List<QuoteHistoryEntryDto> _items;
@override List<QuoteHistoryEntryDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int total;
@override final  int limit;
@override final  int offset;

/// Create a copy of QuoteHistoryListDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteHistoryListDtoCopyWith<_QuoteHistoryListDto> get copyWith => __$QuoteHistoryListDtoCopyWithImpl<_QuoteHistoryListDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuoteHistoryListDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuoteHistoryListDto&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),total,limit,offset);
}

@override
String toString() {
    return 'QuoteHistoryListDto(items: $items, total: $total, limit: $limit, offset: $offset)';
}


}

/// @nodoc
abstract mixin class _$QuoteHistoryListDtoCopyWith<$Res> implements $QuoteHistoryListDtoCopyWith<$Res> {
  factory _$QuoteHistoryListDtoCopyWith(_QuoteHistoryListDto value, $Res Function(_QuoteHistoryListDto) _then) = __$QuoteHistoryListDtoCopyWithImpl;
@override @useResult
$Res call({
 List<QuoteHistoryEntryDto> items, int total, int limit, int offset
});




}
/// @nodoc
class __$QuoteHistoryListDtoCopyWithImpl<$Res>
    implements _$QuoteHistoryListDtoCopyWith<$Res> {
  __$QuoteHistoryListDtoCopyWithImpl(this._self, this._then);

  final _QuoteHistoryListDto _self;
  final $Res Function(_QuoteHistoryListDto) _then;

/// Create a copy of QuoteHistoryListDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? total = null,Object? limit = null,Object? offset = null,}) {
  return _then(_QuoteHistoryListDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<QuoteHistoryEntryDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PublicBusinessProfileDto {

 String get id; String get name; String? get description; String get phone;@JsonKey(name: 'primary_area') ShopAreaDto? get primaryArea;@JsonKey(name: 'service_areas') List<ShopAreaDto> get serviceAreas;@JsonKey(name: 'repair_categories') List<ShopCategoryDto> get repairCategories;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of PublicBusinessProfileDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicBusinessProfileDtoCopyWith<PublicBusinessProfileDto> get copyWith => _$PublicBusinessProfileDtoCopyWithImpl<PublicBusinessProfileDto>(this as PublicBusinessProfileDto, _$identity);

  /// Serializes this PublicBusinessProfileDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicBusinessProfileDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicBusinessProfileDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.primaryArea, _this.primaryArea) || other.primaryArea == _this.primaryArea)&&const DeepCollectionEquality().equals(other.serviceAreas, _this.serviceAreas)&&const DeepCollectionEquality().equals(other.repairCategories, _this.repairCategories)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicBusinessProfileDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.phone,_this.primaryArea,const DeepCollectionEquality().hash(_this.serviceAreas),const DeepCollectionEquality().hash(_this.repairCategories),_this.createdAt);
}

@override
String toString() {
  final _this = this as PublicBusinessProfileDto;
  return 'PublicBusinessProfileDto(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, phone: ${_this.phone}, primaryArea: ${_this.primaryArea}, serviceAreas: ${_this.serviceAreas}, repairCategories: ${_this.repairCategories}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PublicBusinessProfileDtoCopyWith<$Res>  {
  factory $PublicBusinessProfileDtoCopyWith(PublicBusinessProfileDto value, $Res Function(PublicBusinessProfileDto) _then) = _$PublicBusinessProfileDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String phone,@JsonKey(name: 'primary_area') ShopAreaDto? primaryArea,@JsonKey(name: 'service_areas') List<ShopAreaDto> serviceAreas,@JsonKey(name: 'repair_categories') List<ShopCategoryDto> repairCategories,@JsonKey(name: 'created_at') DateTime createdAt
});


$ShopAreaDtoCopyWith<$Res>? get primaryArea;

}
/// @nodoc
class _$PublicBusinessProfileDtoCopyWithImpl<$Res>
    implements $PublicBusinessProfileDtoCopyWith<$Res> {
  _$PublicBusinessProfileDtoCopyWithImpl(this._self, this._then);

  final PublicBusinessProfileDto _self;
  final $Res Function(PublicBusinessProfileDto) _then;

/// Create a copy of PublicBusinessProfileDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? phone = null,Object? primaryArea = freezed,Object? serviceAreas = null,Object? repairCategories = null,Object? createdAt = null,}) {
  return _then(PublicBusinessProfileDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,primaryArea: freezed == primaryArea ? _self.primaryArea : primaryArea // ignore: cast_nullable_to_non_nullable
as ShopAreaDto?,serviceAreas: null == serviceAreas ? _self.serviceAreas : serviceAreas // ignore: cast_nullable_to_non_nullable
as List<ShopAreaDto>,repairCategories: null == repairCategories ? _self.repairCategories : repairCategories // ignore: cast_nullable_to_non_nullable
as List<ShopCategoryDto>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of PublicBusinessProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopAreaDtoCopyWith<$Res>? get primaryArea {
    if (_self.primaryArea == null) {
    return null;
  }

  return $ShopAreaDtoCopyWith<$Res>(_self.primaryArea!, (value) {
    return _then(_self.copyWith(primaryArea: value));
  });
}
}


/// Adds pattern-matching-related methods to [PublicBusinessProfileDto].
extension PublicBusinessProfileDtoPatterns on PublicBusinessProfileDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicBusinessProfileDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicBusinessProfileDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicBusinessProfileDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicBusinessProfileDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicBusinessProfileDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicBusinessProfileDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String phone, @JsonKey(name: 'primary_area')  ShopAreaDto? primaryArea, @JsonKey(name: 'service_areas')  List<ShopAreaDto> serviceAreas, @JsonKey(name: 'repair_categories')  List<ShopCategoryDto> repairCategories, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicBusinessProfileDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.phone,_that.primaryArea,_that.serviceAreas,_that.repairCategories,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String phone, @JsonKey(name: 'primary_area')  ShopAreaDto? primaryArea, @JsonKey(name: 'service_areas')  List<ShopAreaDto> serviceAreas, @JsonKey(name: 'repair_categories')  List<ShopCategoryDto> repairCategories, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PublicBusinessProfileDto():
return $default(_that.id,_that.name,_that.description,_that.phone,_that.primaryArea,_that.serviceAreas,_that.repairCategories,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String phone, @JsonKey(name: 'primary_area')  ShopAreaDto? primaryArea, @JsonKey(name: 'service_areas')  List<ShopAreaDto> serviceAreas, @JsonKey(name: 'repair_categories')  List<ShopCategoryDto> repairCategories, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PublicBusinessProfileDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.phone,_that.primaryArea,_that.serviceAreas,_that.repairCategories,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicBusinessProfileDto implements PublicBusinessProfileDto {
  const _PublicBusinessProfileDto({required this.id, required this.name, this.description, required this.phone, @JsonKey(name: 'primary_area') this.primaryArea, @JsonKey(name: 'service_areas')  List<ShopAreaDto> serviceAreas = const <ShopAreaDto>[], @JsonKey(name: 'repair_categories')  List<ShopCategoryDto> repairCategories = const <ShopCategoryDto>[], @JsonKey(name: 'created_at') required this.createdAt}): _serviceAreas = serviceAreas,_repairCategories = repairCategories;
  factory _PublicBusinessProfileDto.fromJson(Map<String, dynamic> json) => _$PublicBusinessProfileDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String phone;
@override@JsonKey(name: 'primary_area') final  ShopAreaDto? primaryArea;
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

/// Create a copy of PublicBusinessProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicBusinessProfileDtoCopyWith<_PublicBusinessProfileDto> get copyWith => __$PublicBusinessProfileDtoCopyWithImpl<_PublicBusinessProfileDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicBusinessProfileDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicBusinessProfileDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.primaryArea, primaryArea) || other.primaryArea == primaryArea)&&const DeepCollectionEquality().equals(other.serviceAreas, _serviceAreas)&&const DeepCollectionEquality().equals(other.repairCategories, _repairCategories)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,phone,primaryArea,const DeepCollectionEquality().hash(_serviceAreas),const DeepCollectionEquality().hash(_repairCategories),createdAt);
}

@override
String toString() {
    return 'PublicBusinessProfileDto(id: $id, name: $name, description: $description, phone: $phone, primaryArea: $primaryArea, serviceAreas: $serviceAreas, repairCategories: $repairCategories, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PublicBusinessProfileDtoCopyWith<$Res> implements $PublicBusinessProfileDtoCopyWith<$Res> {
  factory _$PublicBusinessProfileDtoCopyWith(_PublicBusinessProfileDto value, $Res Function(_PublicBusinessProfileDto) _then) = __$PublicBusinessProfileDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String phone,@JsonKey(name: 'primary_area') ShopAreaDto? primaryArea,@JsonKey(name: 'service_areas') List<ShopAreaDto> serviceAreas,@JsonKey(name: 'repair_categories') List<ShopCategoryDto> repairCategories,@JsonKey(name: 'created_at') DateTime createdAt
});


@override $ShopAreaDtoCopyWith<$Res>? get primaryArea;

}
/// @nodoc
class __$PublicBusinessProfileDtoCopyWithImpl<$Res>
    implements _$PublicBusinessProfileDtoCopyWith<$Res> {
  __$PublicBusinessProfileDtoCopyWithImpl(this._self, this._then);

  final _PublicBusinessProfileDto _self;
  final $Res Function(_PublicBusinessProfileDto) _then;

/// Create a copy of PublicBusinessProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? phone = null,Object? primaryArea = freezed,Object? serviceAreas = null,Object? repairCategories = null,Object? createdAt = null,}) {
  return _then(_PublicBusinessProfileDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,primaryArea: freezed == primaryArea ? _self.primaryArea : primaryArea // ignore: cast_nullable_to_non_nullable
as ShopAreaDto?,serviceAreas: null == serviceAreas ? _self._serviceAreas : serviceAreas // ignore: cast_nullable_to_non_nullable
as List<ShopAreaDto>,repairCategories: null == repairCategories ? _self._repairCategories : repairCategories // ignore: cast_nullable_to_non_nullable
as List<ShopCategoryDto>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of PublicBusinessProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopAreaDtoCopyWith<$Res>? get primaryArea {
    if (_self.primaryArea == null) {
    return null;
  }

  return $ShopAreaDtoCopyWith<$Res>(_self.primaryArea!, (value) {
    return _then(_self.copyWith(primaryArea: value));
  });
}
}

// dart format on
