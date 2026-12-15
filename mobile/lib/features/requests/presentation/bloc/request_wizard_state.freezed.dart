// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_wizard_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestWizardState {

 String get clientRequestId; RequestWizardStep get step; RepairRequest? get draft; RepairRequest? get hydratedDraft; bool get isLoadingDraft; RequestFailure? get loadFailure; bool get isSaving; bool get isSubmitting; bool get isCancelling; bool get isPickingPhoto; RequestFailure? get failure; List<PendingPhoto> get pendingPhotos; Set<String> get deletingImageIds; bool get submitted; bool get cancelled;
/// Create a copy of RequestWizardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestWizardStateCopyWith<RequestWizardState> get copyWith => _$RequestWizardStateCopyWithImpl<RequestWizardState>(this as RequestWizardState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestWizardState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestWizardState&&(identical(other.clientRequestId, _this.clientRequestId) || other.clientRequestId == _this.clientRequestId)&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.hydratedDraft, _this.hydratedDraft) || other.hydratedDraft == _this.hydratedDraft)&&(identical(other.isLoadingDraft, _this.isLoadingDraft) || other.isLoadingDraft == _this.isLoadingDraft)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.isSaving, _this.isSaving) || other.isSaving == _this.isSaving)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting)&&(identical(other.isCancelling, _this.isCancelling) || other.isCancelling == _this.isCancelling)&&(identical(other.isPickingPhoto, _this.isPickingPhoto) || other.isPickingPhoto == _this.isPickingPhoto)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&const DeepCollectionEquality().equals(other.pendingPhotos, _this.pendingPhotos)&&const DeepCollectionEquality().equals(other.deletingImageIds, _this.deletingImageIds)&&(identical(other.submitted, _this.submitted) || other.submitted == _this.submitted)&&(identical(other.cancelled, _this.cancelled) || other.cancelled == _this.cancelled));
}


@override
int get hashCode {
  final _this = this as RequestWizardState;
  return Object.hash(runtimeType,_this.clientRequestId,_this.step,_this.draft,_this.hydratedDraft,_this.isLoadingDraft,_this.loadFailure,_this.isSaving,_this.isSubmitting,_this.isCancelling,_this.isPickingPhoto,_this.failure,const DeepCollectionEquality().hash(_this.pendingPhotos),const DeepCollectionEquality().hash(_this.deletingImageIds),_this.submitted,_this.cancelled);
}

@override
String toString() {
  final _this = this as RequestWizardState;
  return 'RequestWizardState(clientRequestId: ${_this.clientRequestId}, step: ${_this.step}, draft: ${_this.draft}, hydratedDraft: ${_this.hydratedDraft}, isLoadingDraft: ${_this.isLoadingDraft}, loadFailure: ${_this.loadFailure}, isSaving: ${_this.isSaving}, isSubmitting: ${_this.isSubmitting}, isCancelling: ${_this.isCancelling}, isPickingPhoto: ${_this.isPickingPhoto}, failure: ${_this.failure}, pendingPhotos: ${_this.pendingPhotos}, deletingImageIds: ${_this.deletingImageIds}, submitted: ${_this.submitted}, cancelled: ${_this.cancelled})';
}


}

/// @nodoc
abstract mixin class $RequestWizardStateCopyWith<$Res>  {
  factory $RequestWizardStateCopyWith(RequestWizardState value, $Res Function(RequestWizardState) _then) = _$RequestWizardStateCopyWithImpl;
@useResult
$Res call({
 String clientRequestId, RequestWizardStep step, RepairRequest? draft, RepairRequest? hydratedDraft, bool isLoadingDraft, RequestFailure? loadFailure, bool isSaving, bool isSubmitting, bool isCancelling, bool isPickingPhoto, RequestFailure? failure, List<PendingPhoto> pendingPhotos, Set<String> deletingImageIds, bool submitted, bool cancelled
});


$RequestFailureCopyWith<$Res>? get loadFailure;$RequestFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$RequestWizardStateCopyWithImpl<$Res>
    implements $RequestWizardStateCopyWith<$Res> {
  _$RequestWizardStateCopyWithImpl(this._self, this._then);

  final RequestWizardState _self;
  final $Res Function(RequestWizardState) _then;

/// Create a copy of RequestWizardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientRequestId = null,Object? step = null,Object? draft = freezed,Object? hydratedDraft = freezed,Object? isLoadingDraft = null,Object? loadFailure = freezed,Object? isSaving = null,Object? isSubmitting = null,Object? isCancelling = null,Object? isPickingPhoto = null,Object? failure = freezed,Object? pendingPhotos = null,Object? deletingImageIds = null,Object? submitted = null,Object? cancelled = null,}) {
  return _then(RequestWizardState(
clientRequestId: null == clientRequestId ? _self.clientRequestId : clientRequestId // ignore: cast_nullable_to_non_nullable
as String,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as RequestWizardStep,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as RepairRequest?,hydratedDraft: freezed == hydratedDraft ? _self.hydratedDraft : hydratedDraft // ignore: cast_nullable_to_non_nullable
as RepairRequest?,isLoadingDraft: null == isLoadingDraft ? _self.isLoadingDraft : isLoadingDraft // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as RequestFailure?,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,isCancelling: null == isCancelling ? _self.isCancelling : isCancelling // ignore: cast_nullable_to_non_nullable
as bool,isPickingPhoto: null == isPickingPhoto ? _self.isPickingPhoto : isPickingPhoto // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as RequestFailure?,pendingPhotos: null == pendingPhotos ? _self.pendingPhotos : pendingPhotos // ignore: cast_nullable_to_non_nullable
as List<PendingPhoto>,deletingImageIds: null == deletingImageIds ? _self.deletingImageIds : deletingImageIds // ignore: cast_nullable_to_non_nullable
as Set<String>,submitted: null == submitted ? _self.submitted : submitted // ignore: cast_nullable_to_non_nullable
as bool,cancelled: null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of RequestWizardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestFailureCopyWith<$Res>? get loadFailure {
    if (_self.loadFailure == null) {
    return null;
  }

  return $RequestFailureCopyWith<$Res>(_self.loadFailure!, (value) {
    return _then(_self.copyWith(loadFailure: value));
  });
}/// Create a copy of RequestWizardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $RequestFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [RequestWizardState].
extension RequestWizardStatePatterns on RequestWizardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestWizardState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestWizardState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestWizardState value)  $default,){
final _that = this;
switch (_that) {
case _RequestWizardState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestWizardState value)?  $default,){
final _that = this;
switch (_that) {
case _RequestWizardState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientRequestId,  RequestWizardStep step,  RepairRequest? draft,  RepairRequest? hydratedDraft,  bool isLoadingDraft,  RequestFailure? loadFailure,  bool isSaving,  bool isSubmitting,  bool isCancelling,  bool isPickingPhoto,  RequestFailure? failure,  List<PendingPhoto> pendingPhotos,  Set<String> deletingImageIds,  bool submitted,  bool cancelled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestWizardState() when $default != null:
return $default(_that.clientRequestId,_that.step,_that.draft,_that.hydratedDraft,_that.isLoadingDraft,_that.loadFailure,_that.isSaving,_that.isSubmitting,_that.isCancelling,_that.isPickingPhoto,_that.failure,_that.pendingPhotos,_that.deletingImageIds,_that.submitted,_that.cancelled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientRequestId,  RequestWizardStep step,  RepairRequest? draft,  RepairRequest? hydratedDraft,  bool isLoadingDraft,  RequestFailure? loadFailure,  bool isSaving,  bool isSubmitting,  bool isCancelling,  bool isPickingPhoto,  RequestFailure? failure,  List<PendingPhoto> pendingPhotos,  Set<String> deletingImageIds,  bool submitted,  bool cancelled)  $default,) {final _that = this;
switch (_that) {
case _RequestWizardState():
return $default(_that.clientRequestId,_that.step,_that.draft,_that.hydratedDraft,_that.isLoadingDraft,_that.loadFailure,_that.isSaving,_that.isSubmitting,_that.isCancelling,_that.isPickingPhoto,_that.failure,_that.pendingPhotos,_that.deletingImageIds,_that.submitted,_that.cancelled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientRequestId,  RequestWizardStep step,  RepairRequest? draft,  RepairRequest? hydratedDraft,  bool isLoadingDraft,  RequestFailure? loadFailure,  bool isSaving,  bool isSubmitting,  bool isCancelling,  bool isPickingPhoto,  RequestFailure? failure,  List<PendingPhoto> pendingPhotos,  Set<String> deletingImageIds,  bool submitted,  bool cancelled)?  $default,) {final _that = this;
switch (_that) {
case _RequestWizardState() when $default != null:
return $default(_that.clientRequestId,_that.step,_that.draft,_that.hydratedDraft,_that.isLoadingDraft,_that.loadFailure,_that.isSaving,_that.isSubmitting,_that.isCancelling,_that.isPickingPhoto,_that.failure,_that.pendingPhotos,_that.deletingImageIds,_that.submitted,_that.cancelled);case _:
  return null;

}
}

}

/// @nodoc


class _RequestWizardState extends RequestWizardState {
  const _RequestWizardState({required this.clientRequestId, this.step = RequestWizardStep.device, this.draft, this.hydratedDraft, this.isLoadingDraft = false, this.loadFailure, this.isSaving = false, this.isSubmitting = false, this.isCancelling = false, this.isPickingPhoto = false, this.failure,  List<PendingPhoto> pendingPhotos = const <PendingPhoto>[],  Set<String> deletingImageIds = const <String>{}, this.submitted = false, this.cancelled = false}): _pendingPhotos = pendingPhotos,_deletingImageIds = deletingImageIds,super._();
  

@override final  String clientRequestId;
@override@JsonKey() final  RequestWizardStep step;
@override final  RepairRequest? draft;
@override final  RepairRequest? hydratedDraft;
@override@JsonKey() final  bool isLoadingDraft;
@override final  RequestFailure? loadFailure;
@override@JsonKey() final  bool isSaving;
@override@JsonKey() final  bool isSubmitting;
@override@JsonKey() final  bool isCancelling;
@override@JsonKey() final  bool isPickingPhoto;
@override final  RequestFailure? failure;
 final  List<PendingPhoto> _pendingPhotos;
@override@JsonKey() List<PendingPhoto> get pendingPhotos {
  if (_pendingPhotos is EqualUnmodifiableListView) return _pendingPhotos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingPhotos);
}

 final  Set<String> _deletingImageIds;
@override@JsonKey() Set<String> get deletingImageIds {
  if (_deletingImageIds is EqualUnmodifiableSetView) return _deletingImageIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_deletingImageIds);
}

@override@JsonKey() final  bool submitted;
@override@JsonKey() final  bool cancelled;

/// Create a copy of RequestWizardState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestWizardStateCopyWith<_RequestWizardState> get copyWith => __$RequestWizardStateCopyWithImpl<_RequestWizardState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestWizardState&&(identical(other.clientRequestId, clientRequestId) || other.clientRequestId == clientRequestId)&&(identical(other.step, step) || other.step == step)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.hydratedDraft, hydratedDraft) || other.hydratedDraft == hydratedDraft)&&(identical(other.isLoadingDraft, isLoadingDraft) || other.isLoadingDraft == isLoadingDraft)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.isCancelling, isCancelling) || other.isCancelling == isCancelling)&&(identical(other.isPickingPhoto, isPickingPhoto) || other.isPickingPhoto == isPickingPhoto)&&(identical(other.failure, failure) || other.failure == failure)&&const DeepCollectionEquality().equals(other.pendingPhotos, _pendingPhotos)&&const DeepCollectionEquality().equals(other.deletingImageIds, _deletingImageIds)&&(identical(other.submitted, submitted) || other.submitted == submitted)&&(identical(other.cancelled, cancelled) || other.cancelled == cancelled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,clientRequestId,step,draft,hydratedDraft,isLoadingDraft,loadFailure,isSaving,isSubmitting,isCancelling,isPickingPhoto,failure,const DeepCollectionEquality().hash(_pendingPhotos),const DeepCollectionEquality().hash(_deletingImageIds),submitted,cancelled);
}

@override
String toString() {
    return 'RequestWizardState(clientRequestId: $clientRequestId, step: $step, draft: $draft, hydratedDraft: $hydratedDraft, isLoadingDraft: $isLoadingDraft, loadFailure: $loadFailure, isSaving: $isSaving, isSubmitting: $isSubmitting, isCancelling: $isCancelling, isPickingPhoto: $isPickingPhoto, failure: $failure, pendingPhotos: $pendingPhotos, deletingImageIds: $deletingImageIds, submitted: $submitted, cancelled: $cancelled)';
}


}

/// @nodoc
abstract mixin class _$RequestWizardStateCopyWith<$Res> implements $RequestWizardStateCopyWith<$Res> {
  factory _$RequestWizardStateCopyWith(_RequestWizardState value, $Res Function(_RequestWizardState) _then) = __$RequestWizardStateCopyWithImpl;
@override @useResult
$Res call({
 String clientRequestId, RequestWizardStep step, RepairRequest? draft, RepairRequest? hydratedDraft, bool isLoadingDraft, RequestFailure? loadFailure, bool isSaving, bool isSubmitting, bool isCancelling, bool isPickingPhoto, RequestFailure? failure, List<PendingPhoto> pendingPhotos, Set<String> deletingImageIds, bool submitted, bool cancelled
});


@override $RequestFailureCopyWith<$Res>? get loadFailure;@override $RequestFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$RequestWizardStateCopyWithImpl<$Res>
    implements _$RequestWizardStateCopyWith<$Res> {
  __$RequestWizardStateCopyWithImpl(this._self, this._then);

  final _RequestWizardState _self;
  final $Res Function(_RequestWizardState) _then;

/// Create a copy of RequestWizardState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientRequestId = null,Object? step = null,Object? draft = freezed,Object? hydratedDraft = freezed,Object? isLoadingDraft = null,Object? loadFailure = freezed,Object? isSaving = null,Object? isSubmitting = null,Object? isCancelling = null,Object? isPickingPhoto = null,Object? failure = freezed,Object? pendingPhotos = null,Object? deletingImageIds = null,Object? submitted = null,Object? cancelled = null,}) {
  return _then(_RequestWizardState(
clientRequestId: null == clientRequestId ? _self.clientRequestId : clientRequestId // ignore: cast_nullable_to_non_nullable
as String,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as RequestWizardStep,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as RepairRequest?,hydratedDraft: freezed == hydratedDraft ? _self.hydratedDraft : hydratedDraft // ignore: cast_nullable_to_non_nullable
as RepairRequest?,isLoadingDraft: null == isLoadingDraft ? _self.isLoadingDraft : isLoadingDraft // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as RequestFailure?,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,isCancelling: null == isCancelling ? _self.isCancelling : isCancelling // ignore: cast_nullable_to_non_nullable
as bool,isPickingPhoto: null == isPickingPhoto ? _self.isPickingPhoto : isPickingPhoto // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as RequestFailure?,pendingPhotos: null == pendingPhotos ? _self._pendingPhotos : pendingPhotos // ignore: cast_nullable_to_non_nullable
as List<PendingPhoto>,deletingImageIds: null == deletingImageIds ? _self._deletingImageIds : deletingImageIds // ignore: cast_nullable_to_non_nullable
as Set<String>,submitted: null == submitted ? _self.submitted : submitted // ignore: cast_nullable_to_non_nullable
as bool,cancelled: null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RequestWizardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestFailureCopyWith<$Res>? get loadFailure {
    if (_self.loadFailure == null) {
    return null;
  }

  return $RequestFailureCopyWith<$Res>(_self.loadFailure!, (value) {
    return _then(_self.copyWith(loadFailure: value));
  });
}/// Create a copy of RequestWizardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $RequestFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
