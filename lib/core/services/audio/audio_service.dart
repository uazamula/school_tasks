import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  final _ServiceSound _success = _ServiceSound('audio/ding.mp3');
  final _ServiceSound _failure = _ServiceSound('audio/failure.mp3');
  final _ServiceSound _tada = _ServiceSound('audio/tada.mp3');

  bool _enabled = true;

  bool get enabled => _enabled;

  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  Future<void> playSuccess() => _play(_success);

  Future<void> playFailure() => _play(_failure);

  Future<void> playTada() => _play(_tada);

  Future<void> _play(_ServiceSound sound) async {
    if (_enabled) await sound.play();
  }

  Future<void> dispose() async {
    await Future.wait([
      _success.dispose(),
      _failure.dispose(),
      _tada.dispose(),
    ]);
  }
}

/// Один службовий звук з власним плеєром: джерело не змінюється.
class _ServiceSound {
  _ServiceSound(this.path) {
    _ready = _player.setReleaseMode(ReleaseMode.stop);
  }

  final String path;
  final AudioPlayer _player = AudioPlayer();
  late final Future<void> _ready;

  Future<void> play() async {
    try {
      await _ready;
      await _player.stop();
      await _player.play(AssetSource(path));
    } catch (error) {
      // Службовий звук не повинен ламати застосунок.
      if (kDebugMode) debugPrint('Sound $path: $error');
    }
  }

  Future<void> dispose() => _player.dispose();
}
