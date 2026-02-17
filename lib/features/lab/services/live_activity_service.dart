import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/lab_status.dart';

final liveActivityServiceProvider = Provider<LiveActivityService>((ref) {
  return const LiveActivityService();
});

class LiveActivityService {
  const LiveActivityService();

  static const MethodChannel _channel = MethodChannel('live_activity');

  Future<void> start(LabStatus status) => _invoke('start', status.toJson());

  Future<void> update(LabStatus status) => _invoke('update', status.toJson());

  Future<void> end(LabStatus status) => _invoke('end', status.toJson());

  Future<void> _invoke(String method, Map<String, dynamic> payload) async {
    try {
      await _channel.invokeMethod<void>(method, payload);
    } on MissingPluginException {
      debugPrint(
        'Live Activity method "$method" is not available on this platform.',
      );
    } on PlatformException catch (error) {
      debugPrint('Live Activity "$method" failed: ${error.message}');
    }
  }
}
