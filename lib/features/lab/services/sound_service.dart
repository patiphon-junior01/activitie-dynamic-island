import 'package:audioplayers/audioplayers.dart';

class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  static final AssetSource _completeSource = AssetSource(
    'audio/delivery_complete.mp3',
  );

  AudioPlayer? _player;
  bool _isLooping = false;

  Future<void> playLoop() async {
    if (_isLooping) {
      return;
    }

    final player = _ensurePlayer();
    if (player == null) {
      return;
    }

    try {
      _isLooping = true;
      await player.setReleaseMode(ReleaseMode.loop);
      await player.play(_completeSource, volume: 1.0);
    } catch (_) {
      _isLooping = false;
    }
  }

  Future<void> stop() async {
    final player = _player;
    if (player == null) {
      _isLooping = false;
      return;
    }

    try {
      _isLooping = false;
      await player.stop();
    } catch (_) {
      _isLooping = false;
    }
  }

  AudioPlayer? _ensurePlayer() {
    if (_player != null) {
      return _player;
    }
    try {
      _player = AudioPlayer(playerId: 'delivery_complete_alarm');
      return _player;
    } catch (_) {
      return null;
    }
  }
}
