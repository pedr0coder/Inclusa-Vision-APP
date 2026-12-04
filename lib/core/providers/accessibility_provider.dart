import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/voice_service.dart';

class AccessibilityProvider extends ChangeNotifier {
  bool _audioFeedback = true;
  bool _voiceAssistant = false;
  bool _largeFonts = false;
  bool _darkMode = false;

  bool get audioFeedback => _audioFeedback;
  bool get voiceAssistant => _voiceAssistant;
  bool get largeFonts => _largeFonts;
  bool get darkMode => _darkMode;
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  AccessibilityProvider() {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _audioFeedback = p.getBool('audioFeedback') ?? true;
    _voiceAssistant = p.getBool('voiceAssistant') ?? false;
    _largeFonts = p.getBool('largeFonts') ?? false;
    _darkMode = p.getBool('darkMode') ?? false;
    VoiceService().audioFeedbackEnabled = _audioFeedback;
    notifyListeners();
  }

  Future<void> setAudioFeedback(bool v) async {
    _audioFeedback = v;
    VoiceService().audioFeedbackEnabled = v;
    (await SharedPreferences.getInstance()).setBool('audioFeedback', v);
    notifyListeners();
  }

  Future<void> setVoiceAssistant(bool v) async {
    _voiceAssistant = v;
    (await SharedPreferences.getInstance()).setBool('voiceAssistant', v);
    notifyListeners();
  }

  Future<void> setLargeFonts(bool v) async {
    _largeFonts = v;
    (await SharedPreferences.getInstance()).setBool('largeFonts', v);
    notifyListeners();
  }

  Future<void> setDarkMode(bool v) async {
    _darkMode = v;
    (await SharedPreferences.getInstance()).setBool('darkMode', v);
    notifyListeners();
  }
}
