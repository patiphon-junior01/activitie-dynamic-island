import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lab/features/lab/controller/lab_controller.dart';
import 'package:lab/features/lab/model/lab_status.dart';
import 'package:lab/features/lab/services/live_activity_service.dart';

class _FakeLiveActivityService extends LiveActivityService {
  final List<String> calls = <String>[];

  @override
  Future<void> start(LabStatus status) async {
    calls.add('start:${status.step}');
  }

  @override
  Future<void> update(LabStatus status) async {
    calls.add('update:${status.step}');
  }

  @override
  Future<void> end(LabStatus status) async {
    calls.add('end:${status.step}');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('controller runs full 4-step mission and ends activity', () async {
    final service = _FakeLiveActivityService();
    final controller = LabController(
      service,
      tickDuration: const Duration(milliseconds: 20),
      random: math.Random(1),
    );
    addTearDown(controller.dispose);

    await controller.deployNewMission();
    expect(controller.state?.step, 1);
    expect(service.calls, <String>['start:1']);

    await _waitFor(() => service.calls.length >= 5);

    expect(controller.state?.step, 4);
    expect(service.calls, <String>[
      'start:1',
      'update:2',
      'update:3',
      'update:4',
      'end:4',
    ]);
  });

  test('resetMission ends activity and clears active state', () async {
    final service = _FakeLiveActivityService();
    final controller = LabController(
      service,
      tickDuration: const Duration(milliseconds: 120),
      random: math.Random(7),
    );
    addTearDown(controller.dispose);

    await controller.deployNewMission();
    await controller.resetMission();

    expect(controller.state, isNull);
    expect(controller.lastMission, isNotNull);
    expect(service.calls.last, 'end:1');
  });
}

Future<void> _waitFor(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 3));
  while (DateTime.now().isBefore(deadline)) {
    if (condition()) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('Timed out waiting for expected controller state.');
}
