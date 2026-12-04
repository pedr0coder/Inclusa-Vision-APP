import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/accessibility_provider.dart';
import '../services/voice_service.dart';
import '../../services/gemini_service.dart'; // NOVO: Import do Gemini
import '../theme/app_colors.dart';

class VoiceFAB extends StatefulWidget {
  final VoiceService voiceService;
  final Function(String)? onResult;
  /// Chamado com o destino extraído pelo Gemini (ex.: para mostrar no mapa).
  final void Function(String destination)? onDestination;
  const VoiceFAB({super.key, required this.voiceService, this.onResult, this.onDestination});

  @override
  State<VoiceFAB> createState() => _VoiceFABState();
}

class _VoiceFABState extends State<VoiceFAB> with SingleTickerProviderStateMixin {
  bool _isListening = false;
  late AnimationController _pulse;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
    _scale = Tween<double>(begin: 1.0, end: 1.18)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final acc = context.read<AccessibilityProvider>();
    if (_isListening) {
      await widget.voiceService.stop();
      setState(() => _isListening = false);
      if (acc.audioFeedback) widget.voiceService.speak('Comando de voz desativado.');
    } else {
      if (acc.audioFeedback) await widget.voiceService.speak('Ouvindo. Diga seu comando ou destino.');
      await widget.voiceService.listen(onResult: (text) {
        setState(() => _isListening = false);
        if (text.isNotEmpty) _handleCommand(text);
      });
      setState(() => _isListening = true);
    }
  }

  // ATUALIZADO: Agora conecta com o Gemini
  void _handleCommand(String cmd) async {
    if (widget.onResult != null) {
      widget.onResult!(cmd);
      if (widget.onDestination == null) return;
    }
    
    // Com onResult definido, a navegação por menu é ignorada (l vazio).
    final l = widget.onResult != null ? '' : cmd.toLowerCase();
    
    // 1. Navegação básica que já existia
    if (l.contains('buscar') && !l.contains('ônibus')) { // Alteração leve para evitar conflito com destino
      Navigator.pushNamed(context, '/bus-search');
      return;
    } else if (l.contains('favorit')) {
      Navigator.pushNamed(context, '/favorites');
      return;
    } else if (l.contains('acessibilidade')) {
      Navigator.pushNamed(context, '/accessibility');
      return;
    } else if (l.contains('ajuda')) {
      Navigator.pushNamed(context, '/help');
      return;
    } else if (l.contains('perfil')) {
      Navigator.pushNamed(context, '/profile');
      return;
    } else if (l.contains('início') || l.contains('home')) {
      Navigator.popUntil(context, ModalRoute.withName('/'));
      return;
    }

    // 2. NOVO: Se não for navegação de menu, assumimos que é um destino e usamos o Gemini!
    widget.voiceService.speak('Processando destino...');
    
    // Envia a frase para o Gemini extrair o local
    String destination = await GeminiService.extractDestination(cmd);
    
    if (destination.isNotEmpty && !destination.contains('Erro')) {
        // Fala o destino e depois deveremos conectar ao mapa
        widget.voiceService.speak('Destino entendido: $destination. Buscando rota no mapa.');
        widget.onDestination?.call(destination);
        
        // AQUI: O ideal é passar esse `destination` para a tela do mapa atualizar as coordenadas.
        // Vamos precisar ajustar o widget do mapa no próximo passo.
    } else {
        widget.voiceService.speak('Não consegui entender o local de destino. Tente novamente.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _isListening
          ? 'Desativar comando de voz. Ouvindo agora.'
          : 'Ativar comando de voz. Toque para falar.',
      button: true,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) => Transform.scale(
          scale: _isListening ? _scale.value : 1.0,
          child: child,
        ),
        child: GestureDetector(
          onTap: _toggle,
          child: Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isListening ? kError : kPrimary,
              boxShadow: [
                BoxShadow(
                  color: (_isListening ? kError : kPrimary).withOpacity(0.45),
                  blurRadius: _isListening ? 24 : 14,
                  spreadRadius: _isListening ? 4 : 0,
                ),
              ],
            ),
            child: Icon(
              _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
              color: Colors.white, size: 28,
            ),
          ),
        ),
      ),
    );
  }
}