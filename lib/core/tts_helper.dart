import 'package:flutter_tts/flutter_tts.dart';
import 'dart:io' show Platform;

class TtsHelper {
  static final TtsHelper instance = TtsHelper._init();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  double _speechRate = 0.45;
  bool _isSlowMode = false;

  TtsHelper._init();

  Future<void> init() async {
    if (_isInitialized) return;
    
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setSpeechRate(_isSlowMode ? 0.3 : 0.45);
    await _flutterTts.setPitch(1.0);
    
    _isInitialized = true;
  }

  /// Toggle Slow Mode to help learners grasp difficult phonetic nuances
  Future<void> setSlowMode(bool enabled) async {
    _isSlowMode = enabled;
    _speechRate = enabled ? 0.3 : 0.45;
    if (_isInitialized) {
      await _flutterTts.setSpeechRate(_speechRate);
    }
  }

  /// Get current Slow Mode status
  bool get isSlowMode => _isSlowMode;

  /// Speaks text in English (en-US)
  Future<void> speakEnglish(String text) async {
    await init();
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(_speechRate);
    await _flutterTts.speak(text);
  }

  /// Speaks text in Amharic (am-ET)
  /// Returns false if the Amharic language pack is not available on the device.
  Future<bool> speakAmharic(String text) async {
    await init();
    
    try {
      // Check if Amharic is available on the local device TTS engine
      bool isAvailable = false;
      
      if (Platform.isAndroid || Platform.isIOS) {
        dynamic available = await _flutterTts.isLanguageAvailable("am-ET");
        isAvailable = available == true;
      } else {
        // Fallback for other platforms
        isAvailable = true;
      }

      if (isAvailable) {
        await _flutterTts.setLanguage("am-ET");
        await _flutterTts.setSpeechRate(_speechRate);
        await _flutterTts.speak(text);
        return true;
      }
    } catch (e) {
      // Log or suppress TTS error
    }
    
    return false;
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }
}
