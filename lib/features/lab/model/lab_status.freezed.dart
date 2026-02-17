// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lab_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LabStatus {

 int get step; String get title; String get description; int get floorFrom; int get floorTo; int get etaSeconds; double get batteryLevel; double get progress;
/// Create a copy of LabStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LabStatusCopyWith<LabStatus> get copyWith => _$LabStatusCopyWithImpl<LabStatus>(this as LabStatus, _$identity);

  /// Serializes this LabStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabStatus&&(identical(other.step, step) || other.step == step)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.floorFrom, floorFrom) || other.floorFrom == floorFrom)&&(identical(other.floorTo, floorTo) || other.floorTo == floorTo)&&(identical(other.etaSeconds, etaSeconds) || other.etaSeconds == etaSeconds)&&(identical(other.batteryLevel, batteryLevel) || other.batteryLevel == batteryLevel)&&(identical(other.progress, progress) || other.progress == progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,step,title,description,floorFrom,floorTo,etaSeconds,batteryLevel,progress);

@override
String toString() {
  return 'LabStatus(step: $step, title: $title, description: $description, floorFrom: $floorFrom, floorTo: $floorTo, etaSeconds: $etaSeconds, batteryLevel: $batteryLevel, progress: $progress)';
}


}

/// @nodoc
abstract mixin class $LabStatusCopyWith<$Res>  {
  factory $LabStatusCopyWith(LabStatus value, $Res Function(LabStatus) _then) = _$LabStatusCopyWithImpl;
@useResult
$Res call({
 int step, String title, String description, int floorFrom, int floorTo, int etaSeconds, double batteryLevel, double progress
});




}
/// @nodoc
class _$LabStatusCopyWithImpl<$Res>
    implements $LabStatusCopyWith<$Res> {
  _$LabStatusCopyWithImpl(this._self, this._then);

  final LabStatus _self;
  final $Res Function(LabStatus) _then;

/// Create a copy of LabStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? title = null,Object? description = null,Object? floorFrom = null,Object? floorTo = null,Object? etaSeconds = null,Object? batteryLevel = null,Object? progress = null,}) {
  return _then(_self.copyWith(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,floorFrom: null == floorFrom ? _self.floorFrom : floorFrom // ignore: cast_nullable_to_non_nullable
as int,floorTo: null == floorTo ? _self.floorTo : floorTo // ignore: cast_nullable_to_non_nullable
as int,etaSeconds: null == etaSeconds ? _self.etaSeconds : etaSeconds // ignore: cast_nullable_to_non_nullable
as int,batteryLevel: null == batteryLevel ? _self.batteryLevel : batteryLevel // ignore: cast_nullable_to_non_nullable
as double,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [LabStatus].
extension LabStatusPatterns on LabStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LabStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LabStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LabStatus value)  $default,){
final _that = this;
switch (_that) {
case _LabStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LabStatus value)?  $default,){
final _that = this;
switch (_that) {
case _LabStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int step,  String title,  String description,  int floorFrom,  int floorTo,  int etaSeconds,  double batteryLevel,  double progress)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LabStatus() when $default != null:
return $default(_that.step,_that.title,_that.description,_that.floorFrom,_that.floorTo,_that.etaSeconds,_that.batteryLevel,_that.progress);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int step,  String title,  String description,  int floorFrom,  int floorTo,  int etaSeconds,  double batteryLevel,  double progress)  $default,) {final _that = this;
switch (_that) {
case _LabStatus():
return $default(_that.step,_that.title,_that.description,_that.floorFrom,_that.floorTo,_that.etaSeconds,_that.batteryLevel,_that.progress);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int step,  String title,  String description,  int floorFrom,  int floorTo,  int etaSeconds,  double batteryLevel,  double progress)?  $default,) {final _that = this;
switch (_that) {
case _LabStatus() when $default != null:
return $default(_that.step,_that.title,_that.description,_that.floorFrom,_that.floorTo,_that.etaSeconds,_that.batteryLevel,_that.progress);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LabStatus extends LabStatus {
  const _LabStatus({required this.step, required this.title, required this.description, required this.floorFrom, required this.floorTo, required this.etaSeconds, required this.batteryLevel, required this.progress}): super._();
  factory _LabStatus.fromJson(Map<String, dynamic> json) => _$LabStatusFromJson(json);

@override final  int step;
@override final  String title;
@override final  String description;
@override final  int floorFrom;
@override final  int floorTo;
@override final  int etaSeconds;
@override final  double batteryLevel;
@override final  double progress;

/// Create a copy of LabStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LabStatusCopyWith<_LabStatus> get copyWith => __$LabStatusCopyWithImpl<_LabStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LabStatusToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LabStatus&&(identical(other.step, step) || other.step == step)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.floorFrom, floorFrom) || other.floorFrom == floorFrom)&&(identical(other.floorTo, floorTo) || other.floorTo == floorTo)&&(identical(other.etaSeconds, etaSeconds) || other.etaSeconds == etaSeconds)&&(identical(other.batteryLevel, batteryLevel) || other.batteryLevel == batteryLevel)&&(identical(other.progress, progress) || other.progress == progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,step,title,description,floorFrom,floorTo,etaSeconds,batteryLevel,progress);

@override
String toString() {
  return 'LabStatus(step: $step, title: $title, description: $description, floorFrom: $floorFrom, floorTo: $floorTo, etaSeconds: $etaSeconds, batteryLevel: $batteryLevel, progress: $progress)';
}


}

/// @nodoc
abstract mixin class _$LabStatusCopyWith<$Res> implements $LabStatusCopyWith<$Res> {
  factory _$LabStatusCopyWith(_LabStatus value, $Res Function(_LabStatus) _then) = __$LabStatusCopyWithImpl;
@override @useResult
$Res call({
 int step, String title, String description, int floorFrom, int floorTo, int etaSeconds, double batteryLevel, double progress
});




}
/// @nodoc
class __$LabStatusCopyWithImpl<$Res>
    implements _$LabStatusCopyWith<$Res> {
  __$LabStatusCopyWithImpl(this._self, this._then);

  final _LabStatus _self;
  final $Res Function(_LabStatus) _then;

/// Create a copy of LabStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? title = null,Object? description = null,Object? floorFrom = null,Object? floorTo = null,Object? etaSeconds = null,Object? batteryLevel = null,Object? progress = null,}) {
  return _then(_LabStatus(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,floorFrom: null == floorFrom ? _self.floorFrom : floorFrom // ignore: cast_nullable_to_non_nullable
as int,floorTo: null == floorTo ? _self.floorTo : floorTo // ignore: cast_nullable_to_non_nullable
as int,etaSeconds: null == etaSeconds ? _self.etaSeconds : etaSeconds // ignore: cast_nullable_to_non_nullable
as int,batteryLevel: null == batteryLevel ? _self.batteryLevel : batteryLevel // ignore: cast_nullable_to_non_nullable
as double,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
