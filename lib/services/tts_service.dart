import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _isSpeaking = false;
  double _speechRate = 0.42;

  bool get isSpeaking => _isSpeaking;
  double get speechRate => _speechRate;

  Future<void> init({
    void Function()? onStart,
    void Function()? onComplete,
    void Function()? onError,
  }) async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('ar-SA');
      await _tts.setSpeechRate(_speechRate);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);

      _tts.setStartHandler(() {
        _isSpeaking = true;
        onStart?.call();
      });

      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        onComplete?.call();
      });

      _tts.setCancelHandler(() {
        _isSpeaking = false;
        onComplete?.call();
      });

      _tts.setErrorHandler((_) {
        _isSpeaking = false;
        onError?.call();
      });

      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  Future<void> setRate(double rate) async {
    _speechRate = rate.clamp(0.25, 0.75);
    try {
      await _tts.setSpeechRate(_speechRate);
    } catch (_) {}
  }

  Future<bool> speak(String text) async {
    try {
      await _tts.stop();
      await _tts.setLanguage('ar-SA');
      await _tts.setSpeechRate(_speechRate);
      final result = await _tts.speak(text);
      return result == 1;
    } catch (_) {
      _isSpeaking = false;
      return false;
    }
  }

  Future<void> stop() async {
    try {
      _isSpeaking = false;
      await _tts.stop();
    } catch (_) {}
  }
}
