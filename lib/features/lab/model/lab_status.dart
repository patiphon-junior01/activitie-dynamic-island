import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'lab_status.freezed.dart';
part 'lab_status.g.dart';

const int kMissionStepCount = 4;
const int kMissionTickSeconds = 15;

@freezed
abstract class LabStatus with _$LabStatus {
  const LabStatus._();

  const factory LabStatus({
    required int step,
    required String title,
    required String description,
    required int floorFrom,
    required int floorTo,
    required int etaSeconds,
    required double batteryLevel,
    required double progress,
  }) = _LabStatus;

  factory LabStatus.fromJson(Map<String, dynamic> json) =>
      _$LabStatusFromJson(json);

  bool get isCompleted => step >= kMissionStepCount;
  bool get isNavigating => step == 2;

  int get batteryPercent => (batteryLevel * 100).round().clamp(0, 100);

  int get progressPercent => (progress * 100).round().clamp(0, 100);

  int get currentFloor {
    final interpolated =
        floorFrom + ((floorTo - floorFrom) * progress.clamp(0.0, 1.0));
    return interpolated.round();
  }

  String get etaLabel {
    if (etaSeconds <= 0) {
      return 'Arrived';
    }
    return '${etaSeconds}s';
  }
}

int clampMissionStep(int step) => step.clamp(1, kMissionStepCount);

double clampUnit(double value) => value.clamp(0.0, 1.0);

double progressForStep(int step) {
  switch (clampMissionStep(step)) {
    case 1:
      return 0.2;
    case 2:
      return 0.55;
    case 3:
      return 0.82;
    case 4:
      return 1.0;
    default:
      return 0.0;
  }
}

double batteryDropForStep(int step) {
  switch (clampMissionStep(step)) {
    case 1:
      return 0.05;
    case 2:
      return 0.10;
    case 3:
      return 0.05;
    default:
      return 0.0;
  }
}

double batteryLevelForStep(int step, {required double initialBattery}) {
  final normalizedStep = clampMissionStep(step);
  var value = initialBattery;
  for (var currentStep = 1; currentStep < normalizedStep; currentStep++) {
    value -= batteryDropForStep(currentStep);
  }
  return clampUnit(value);
}

int etaForStep(int step) {
  final remainingTicks = math.max(
    0,
    kMissionStepCount - clampMissionStep(step),
  );
  return remainingTicks * kMissionTickSeconds;
}

String titleForStep(int step) {
  switch (clampMissionStep(step)) {
    case 1:
      return 'Preparing Package';
    case 2:
      return 'Navigating to Floor';
    case 3:
      return 'Arrived at Destination';
    case 4:
      return 'Delivery Completed';
    default:
      return 'Preparing Package';
  }
}

bool isAscendingRoute(int floorFrom, int floorTo) => floorTo >= floorFrom;

String routeLabel(int floorFrom, int floorTo) =>
    'Floor $floorFrom -> Floor $floorTo';

String descriptionForStep({
  required int step,
  required int floorFrom,
  required int floorTo,
}) {
  switch (clampMissionStep(step)) {
    case 1:
      return 'Robot is calibrating systems';
    case 2:
      return 'Moving from Floor $floorFrom -> Floor $floorTo';
    case 3:
      return 'Robot reached Floor $floorTo and is preparing handoff.';
    case 4:
      return 'Package delivered successfully on Floor $floorTo.';
    default:
      return 'Robot is calibrating systems ';
  }
}

LabStatus buildMissionStatus({
  required int step,
  required int floorFrom,
  required int floorTo,
  required int etaSeconds,
  required double batteryLevel,
  required double progress,
}) {
  final normalizedStep = clampMissionStep(step);
  return LabStatus(
    step: normalizedStep,
    title: titleForStep(normalizedStep),
    description: descriptionForStep(
      step: normalizedStep,
      floorFrom: floorFrom,
      floorTo: floorTo,
    ),
    floorFrom: floorFrom,
    floorTo: floorTo,
    etaSeconds: math.max(0, etaSeconds),
    batteryLevel: clampUnit(batteryLevel),
    progress: clampUnit(progress),
  );
}

LabStatus fallbackMissionStatus(int step) {
  const fallbackFrom = 1;
  const fallbackTo = 8;
  return buildMissionStatus(
    step: step,
    floorFrom: fallbackFrom,
    floorTo: fallbackTo,
    etaSeconds: etaForStep(step),
    batteryLevel: batteryLevelForStep(step, initialBattery: 0.9),
    progress: progressForStep(step),
  );
}
