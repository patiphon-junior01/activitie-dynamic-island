// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lab_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LabStatus _$LabStatusFromJson(Map<String, dynamic> json) => _LabStatus(
  step: (json['step'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String,
  floorFrom: (json['floorFrom'] as num).toInt(),
  floorTo: (json['floorTo'] as num).toInt(),
  etaSeconds: (json['etaSeconds'] as num).toInt(),
  batteryLevel: (json['batteryLevel'] as num).toDouble(),
  progress: (json['progress'] as num).toDouble(),
);

Map<String, dynamic> _$LabStatusToJson(_LabStatus instance) =>
    <String, dynamic>{
      'step': instance.step,
      'title': instance.title,
      'description': instance.description,
      'floorFrom': instance.floorFrom,
      'floorTo': instance.floorTo,
      'etaSeconds': instance.etaSeconds,
      'batteryLevel': instance.batteryLevel,
      'progress': instance.progress,
    };
