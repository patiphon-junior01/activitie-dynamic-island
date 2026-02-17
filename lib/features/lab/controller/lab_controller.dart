import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/lab_status.dart';
import '../services/live_activity_service.dart';
import '../services/sound_service.dart';

final labControllerProvider = StateNotifierProvider<LabController, LabStatus?>((
  ref,
) {
  final service = ref.watch(liveActivityServiceProvider);
  return LabController(service);
});

class LabController extends StateNotifier<LabStatus?> {
  LabController(
    this._service, {
    Duration tickDuration = const Duration(seconds: kMissionTickSeconds),
    math.Random? random,
  }) : _tickDuration = tickDuration,
       _random = random ?? math.Random(),
       super(null);

  final LiveActivityService _service;
  final Duration _tickDuration;
  final math.Random _random;
  Timer? _timer;
  bool _isTicking = false;
  bool _completionNotified = false;
  LabStatus? _lastMission;

  LabStatus? get lastMission => _lastMission;

  bool get hasActiveMission => state != null && !(state?.isCompleted ?? true);

  Future<void> deployNewMission() async {
    await _stopTimer();
    await SoundService.instance.stop();
    _completionNotified = false;

    final floorFrom = _nextFloor();
    var floorTo = _nextFloor();
    while (floorFrom == floorTo) {
      floorTo = _nextFloor();
    }

    final initialBattery = 0.7 + (_random.nextDouble() * 0.3);
    final initialStatus = buildMissionStatus(
      step: 1,
      floorFrom: floorFrom,
      floorTo: floorTo,
      etaSeconds: etaForStep(1),
      batteryLevel: initialBattery,
      progress: progressForStep(1),
    );

    state = initialStatus;
    _lastMission = initialStatus;
    await _service.start(initialStatus);
    _timer = Timer.periodic(_tickDuration, (_) {
      unawaited(_onTick());
    });
  }

  Future<void> resetMission() async {
    final snapshot = state ?? _lastMission;
    await _stopTimer();
    await SoundService.instance.stop();
    _completionNotified = false;
    if (snapshot != null) {
      await _service.end(snapshot);
      _lastMission = snapshot;
    }
    state = null;
  }

  LabStatus detailStatusForStep(int step) {
    final normalizedStep = clampMissionStep(step);
    final source = state ?? _lastMission;
    if (source == null) {
      return fallbackMissionStatus(normalizedStep);
    }
    if (source.step == normalizedStep) {
      return source;
    }

    final initialBattery = _estimateInitialBattery(source);
    return buildMissionStatus(
      step: normalizedStep,
      floorFrom: source.floorFrom,
      floorTo: source.floorTo,
      etaSeconds: etaForStep(normalizedStep),
      batteryLevel: batteryLevelForStep(
        normalizedStep,
        initialBattery: initialBattery,
      ),
      progress: progressForStep(normalizedStep),
    );
  }

  Future<void> _onTick() async {
    final currentStatus = state;
    if (currentStatus == null || currentStatus.isCompleted) {
      await _stopTimer();
      return;
    }
    if (_isTicking) {
      return;
    }
    _isTicking = true;

    try {
      final nextStep = clampMissionStep(currentStatus.step + 1);
      final nextStatus = buildMissionStatus(
        step: nextStep,
        floorFrom: currentStatus.floorFrom,
        floorTo: currentStatus.floorTo,
        etaSeconds: etaForStep(nextStep),
        batteryLevel:
            currentStatus.batteryLevel - batteryDropForStep(currentStatus.step),
        progress: progressForStep(nextStep),
      );
      state = nextStatus;
      _lastMission = nextStatus;
      await _service.update(nextStatus);

      if (nextStatus.isCompleted) {
        await _finish(nextStatus);
      }
    } finally {
      _isTicking = false;
    }
  }

  Future<void> _finish(LabStatus finalStatus) async {
    _lastMission = finalStatus;
    await _service.end(finalStatus);
    await _notifyCompletionIfNeeded(finalStatus);
    await _stopTimer();
  }

  Future<void> _stopTimer() async {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _notifyCompletionIfNeeded(LabStatus status) async {
    if (_completionNotified || status.progress < 1.0 || !status.isCompleted) {
      return;
    }

    _completionNotified = true;

    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final isForeground =
        lifecycle == null ||
        lifecycle == AppLifecycleState.resumed ||
        lifecycle == AppLifecycleState.inactive;

    if (!isForeground) {
      return;
    }

    await SoundService.instance.playLoop();
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  int _nextFloor() => _random.nextInt(20) + 1;

  double _estimateInitialBattery(LabStatus status) {
    var value = status.batteryLevel;
    for (var current = status.step - 1; current >= 1; current--) {
      value += batteryDropForStep(current);
    }
    return clampUnit(value);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
