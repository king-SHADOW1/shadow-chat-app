import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

/// Pulse feedback: tiny pop sound + gentle haptic on every interaction.
/// Flags are synced from store settings in main.dart.
class Pulse {
  Pulse._();
  static bool soundOn = true;
  static bool hapticsOn = true;
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> send() async {
    if (soundOn) {
      try {
        await _player.play(AssetSource('sounds/pop.wav'));
      } catch (_) {}
    }
    if (hapticsOn) {
      try {
        await Vibration.vibrate(duration: 20, amplitude: 100);
      } catch (_) {}
    }
  }

  static Future<void> tap() async {
    if (hapticsOn) {
      try {
        await Vibration.vibrate(duration: 10, amplitude: 60);
      } catch (_) {}
    }
  }

  static Future<void> celebrate() async {
    if (soundOn) {
      try {
        await _player.play(AssetSource('sounds/pop.wav'));
      } catch (_) {}
    }
    if (hapticsOn) {
      try {
        await Vibration.vibrate(pattern: [0, 40, 60, 40, 60, 80]);
      } catch (_) {}
    }
  }
}
