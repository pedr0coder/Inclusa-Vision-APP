import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

/// Singleton global — todas as telas compartilham a mesma instância de TTS/STT.
/// Isso garante que stopSpeaking() de qualquer tela pare o áudio de outra.
class VoiceService {
  // ── Singleton ────────────────────────────────────────────────────────────
  static final VoiceService _instance = VoiceService._internal();
  factory VoiceService() => _instance;
  VoiceService._internal();

  // ── Dependências ─────────────────────────────────────────────────────────
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  /// Espelha o toggle de Feedback de áudio do AccessibilityProvider.
  /// Atualizado automaticamente pelo provider a cada mudança.
  bool audioFeedbackEnabled = false;

  // ── Inicialização (idempotente) ───────────────────────────────────────────
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _speech.initialize();
    await _tts.setLanguage('pt-BR');
    await _tts.setSpeechRate(0.85);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
  }

  // ── STT ──────────────────────────────────────────────────────────────────
  bool get isListening => _speech.isListening;

  Future<void> listen({required Function(String) onResult}) async {
    await init();
    if (!_speech.isListening) {
      await _speech.listen(
        onResult: (r) { if (r.finalResult) onResult(r.recognizedWords); },
        localeId: 'pt_BR',
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 3),
      );
    }
  }

  Future<void> stop() async => await _speech.stop();

  // ── TTS ──────────────────────────────────────────────────────────────────
  /// Para qualquer fala em andamento e inicia a nova.
  Future<void> speak(String text) async {
    await _tts.stop();
    await init();
    await _tts.speak(text);
  }

  /// Para a fala imediatamente (chamado no dispose() de cada tela).
  Future<void> stopSpeaking() async => await _tts.stop();

  void dispose() {
    _speech.cancel();
    _tts.stop();
  }
}
