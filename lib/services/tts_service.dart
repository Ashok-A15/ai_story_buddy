import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;
    
    try {
      // Set language to English (US)
      await _flutterTts.setLanguage("en-US");
      
      // Kid-friendly speech settings: 
      // - Lower speed (0.4 - 0.45) so children aged 6-12 can follow along easily
      // - Slightly higher pitch (1.1 - 1.2) for a cute robot persona (Pip)
      await _flutterTts.setSpeechRate(0.42);
      await _flutterTts.setPitch(1.15);
      await _flutterTts.setVolume(1.0);
      
      _isInitialized = true;
    } catch (e) {
      debugPrint("TTS initialization error: $e");
      rethrow;
    }
  }

  /// Start speaking the provided text.
  Future<void> speak(
    String text, {
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required Function(dynamic error) onError,
  }) async {
    await _ensureInitialized();
    
    _flutterTts.setStartHandler(() {
      debugPrint("TTS Started speaking");
      onStart();
    });

    _flutterTts.setCompletionHandler(() {
      debugPrint("TTS Completed speaking");
      onComplete();
    });

    _flutterTts.setErrorHandler((message) {
      debugPrint("TTS Error occurred: $message");
      onError(message);
    });

    try {
      final result = await _flutterTts.speak(text);
      if (result == 0) {
        // Speech failed or was cancelled
        onError("TTS speak result was 0");
      }
    } catch (e) {
      onError(e);
    }
  }

  /// Stop speaking immediately.
  Future<void> stop() async {
    if (!_isInitialized) return;
    await _flutterTts.stop();
  }

  /// Release resources.
  void dispose() {
    stop();
  }
}
