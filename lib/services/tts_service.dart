import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;
  TTSService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  bool _isSpeaking = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(0.8);
      await _flutterTts.setPitch(1.0);

      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
      });

      _flutterTts.setErrorHandler((msg) {
        _isSpeaking = false;
        print('TTS Error: $msg');
      });

      _isInitialized = true;
    } catch (e) {
      print('TTS Initialization Error: $e');
    }
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      if (_isSpeaking) {
        await stop();
      }
      await _flutterTts.speak(text);
    } catch (e) {
      print('TTS Speak Error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
    } catch (e) {
      print('TTS Stop Error: $e');
    }
  }

  Future<void> pause() async {
    try {
      await _flutterTts.pause();
    } catch (e) {
      print('TTS Pause Error: $e');
    }
  }

  bool get isSpeaking => _isSpeaking;

  Future<void> speakInstruction(String instruction, int stepNumber) async {
    final text = 'Step $stepNumber: $instruction';
    await speak(text);
  }

  Future<void> speakRecipeTitle(String title) async {
    final text = 'Now cooking: $title';
    await speak(text);
  }

  Future<void> speakCompletion(String recipeName) async {
    final text = 'Congratulations! Your $recipeName is ready to serve. Enjoy your meal!';
    await speak(text);
  }

  void dispose() {
    _flutterTts.stop();
  }
}
