import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

/// "Pulse" feedback: soft pop sound + gentle haptic on send/receive/react.
/// Kept very light so it never blocks the UI.
class Pulse {
  Pulse._();
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> _beep(double freqHint) async {
    try {
      // Short system-like blip using a bundled-less approach: use tone via
      // player with a tiny data URI is unreliable; instead just haptic.
      await Vibration.vibrate(duration: 18, amplitude: 90);
    } catch (_) {}
  }

  static Future<void> send() async {
    try {
      await _player.play(AssetSource('sounds/pop.wav'));
    } catch (_) {
      await _beep(880);
    }
    try {
      await Vibration.vibrate(duration: 22, amplitude: 110);
    } catch (_) {}
  }

  static Future<void> receive() async {
    try {
      await _player.play(AssetSource('sounds/pop.wav'));
    } catch (_) {}
    try {
      await Vibration.vibrate(duration: 35, amplitude: 90);
    } catch (_) {}
  }

  static Future<void> tap() async {
    try {
      await Vibration.vibrate(duration: 12, amplitude: 70);
    } catch (_) {}
  }
}
