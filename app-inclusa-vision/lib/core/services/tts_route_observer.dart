import 'package:flutter/material.dart';
import 'voice_service.dart';

/// Para o TTS imediatamente em qualquer navegação.
/// Anuncia "Página inicial." ao fechar qualquer tela filha do dashboard.
class TtsRouteObserver extends NavigatorObserver {
  final VoiceService _voice = VoiceService();

  // Todas as rotas que levam de volta ao dashboard ao fazer pop
  static const _subRoutes = {
    '/bus-search',
    '/favorites',
    '/accessibility',
    '/help',
    '/profile',
  };

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    _voice.stopSpeaking();
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    _voice.stopSpeaking();
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _voice.stopSpeaking();
  }
}
