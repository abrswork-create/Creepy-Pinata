import 'package:flame_audio/flame_audio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AudioService {
  bool _initialized = false;
  bool enabled = true;

  static const String tapHit = 'tap_hit.wav';
  static const String critHit = 'crit_hit.wav';
  static const String targetBreak = 'target_break.wav';
  static const String machineZap = 'machine_zap.wav';
  static const String upgradeBuy = 'upgrade_buy.wav';

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await FlameAudio.audioCache.loadAll([
        tapHit,
        critHit,
        targetBreak,
        machineZap,
        upgradeBuy,
      ]);
    } catch (_) {
      // Ignore audio preload failures in test/headless environments.
    }
  }

  void playSfx(String fileName, {double volume = 0.65}) {
    if (!enabled) return;
    try {
      FlameAudio.play(fileName, volume: volume);
    } catch (_) {
      // Ignore playback errors in headless test environments.
    }
  }

  void dispose() {
    try {
      FlameAudio.bgm.dispose();
    } catch (_) {}
  }
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(service.dispose);
  return service;
});
