import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_tts/flutter_tts.dart';

/// Reads English words aloud using the device's built-in voice.
/// Works offline and needs no API key or extra permission.
class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45); // a bit slower than normal, clearer for learners
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _ready = true;
  }

  /// Returns true if speech started, false if the device could not speak.
  Future<bool> speak(String text) async {
    try {
      await _init();
      await _tts.stop();
      final result = await _tts.speak(text);
      return result == 1;
    } catch (e) {
      debugPrint('TTS failed: $e');
      return false;
    }
  }

  Future<void> dispose() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('TTS stop failed: $e');
    }
  }
}
