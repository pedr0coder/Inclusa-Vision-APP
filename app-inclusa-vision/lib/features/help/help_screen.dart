import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/providers/accessibility_provider.dart';
import '../../core/services/voice_service.dart';
import '../../core/widgets/voice_fab.dart';
import '../../core/theme/app_colors.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});
  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final VoiceService _voice = VoiceService();
  final _chatCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [
    const _ChatMessage(text: 'Olá! Me informe qual é a sua dúvida.', isBot: true),
  ];
  int? _expandedFaq;

  static const _faqs = [
    _FAQ(
      q: 'Como buscar uma linha de ônibus?',
      a: 'Na tela inicial, toque em "Buscar Ônibus". Digite o número da linha, '
          'origem ou destino no campo de busca. Você também pode usar o comando de voz.',
    ),
    _FAQ(
      q: 'Como salvar uma rota nos favoritos?',
      a: 'Na lista de ônibus, toque no ícone de estrela ⭐ ao lado da linha desejada. '
          'Ela aparecerá na tela de Favoritos.',
    ),
    _FAQ(
      q: 'Como ativar o comando de voz?',
      a: 'Toque no botão roxo de microfone que aparece na parte inferior de todas as telas. '
          'Diga comandos como: "buscar ônibus", "favoritos", "perfil" ou "ajuda".',
    ),
    _FAQ(
      q: 'Como mudar para o modo escuro?',
      a: 'Vá em "Acessibilidade" na tela inicial e ative o interruptor "Modo escuro". '
          'A mudança é aplicada imediatamente.',
    ),
    _FAQ(
      q: 'O app funciona sem internet?',
      a: 'As configurações e favoritos ficam salvos no dispositivo. '
          'Para buscar linhas atualizadas, é necessária conexão com a internet.',
    ),
    _FAQ(
      q: 'Como entrar em contato com o suporte?',
      a: 'Use o chat abaixo nesta tela para enviar sua dúvida, '
          'ou envie um e-mail para suporte@inclusavision.com.br.',
    ),
  ];

  void _sendMessage() {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage(text: text, isBot: false));
      _chatCtrl.clear();
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _messages.add(_ChatMessage(
            text: _autoReply(text), isBot: true,
          ));
        });
        Future.delayed(const Duration(milliseconds: 100), () {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        });
      }
    });
  }

  String _autoReply(String msg) {
    final l = msg.toLowerCase();
    if (l.contains('ônibus') || l.contains('linha') || l.contains('buscar')) {
      return 'Para buscar linhas, vá até "Buscar Ônibus" na tela inicial e digite a linha ou destino desejado.';
    } else if (l.contains('favor')) {
      return 'Para favoritar uma linha, toque na estrela ⭐ ao lado da linha na lista de ônibus.';
    } else if (l.contains('voz') || l.contains('microfone')) {
      return 'Ative o comando de voz tocando no botão roxo de microfone na parte inferior da tela.';
    } else if (l.contains('escuro') || l.contains('tema') || l.contains('fonte')) {
      return 'Acesse "Acessibilidade" na tela inicial para configurar modo escuro e tamanho de fonte.';
    } else if (l.contains('contato') || l.contains('suporte')) {
      return 'Entre em contato pelo e-mail: suporte@inclusavision.com.br. Respondemos em até 24 horas!';
    } else {
      return 'Obrigado pela sua mensagem! Nossa equipe analisará sua dúvida em breve. '
          'Você também pode verificar as perguntas frequentes acima.';
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _chatCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? kBackgroundDark : kBackground;
    final cardBg = isDark ? kCardDark : kSurface;
    final border = isDark ? kBorderDark : kBorderLight;
    final textColor = isDark ? kTextPrimaryDark : kTextPrimary;
    final subColor = isDark ? kTextSecondaryDark : kTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text('Ajuda', style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: textColor)),
        leading: Semantics(label: 'Voltar ao início', button: true, child: const BackButton()),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [

                    // ── FAQ ─────────────────────────────────────────────
                    Semantics(
                      header: true,
                      label: 'Seção de Perguntas Frequentes',
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(children: [
                          const Icon(Icons.quiz_outlined, color: kPrimary, size: 20),
                          const SizedBox(width: 8),
                          Text('Perguntas Frequentes',
                              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                        ]),
                      ),
                    ),

                    ..._faqs.asMap().entries.map((e) {
                      final i = e.key;
                      final faq = e.value;
                      final expanded = _expandedFaq == i;
                      return Semantics(
                        label: expanded
                            ? 'Pergunta expandida: ${faq.q}. Resposta: ${faq.a}. Toque para fechar.'
                            : '${faq.q}. Toque para ver a resposta.',
                        button: true,
                        child: GestureDetector(
                          onTap: () => setState(() => _expandedFaq = expanded ? null : i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: expanded ? kPrimary.withOpacity(0.5) : border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(children: [
                                    Expanded(child: Text(faq.q,
                                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor))),
                                    Icon(expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                                        color: kPrimary),
                                  ]),
                                ),
                                if (expanded)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                                    child: Text(faq.a,
                                        style: GoogleFonts.inter(fontSize: 13, color: subColor, height: 1.5)),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 20),

                    // ── Chat ─────────────────────────────────────────────
                    Semantics(
                      header: true,
                      label: 'Seção de Chat com o Suporte',
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(children: [
                          const Icon(Icons.chat_bubble_outline_rounded, color: kPrimary, size: 20),
                          const SizedBox(width: 8),
                          Text('Chat com Suporte',
                              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                        ]),
                      ),
                    ),

                    // Mensagens
                    Container(
                      constraints: const BoxConstraints(maxHeight: 280),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: border),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(12),
                          itemCount: _messages.length,
                          itemBuilder: (_, i) => _ChatBubble(msg: _messages[i], isDark: isDark),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // ── Input de Chat ───────────────────────────────────────
              Container(
                padding: EdgeInsets.only(
                  left: 16, right: 16, top: 10,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 12,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  border: Border(top: BorderSide(color: border)),
                ),
                child: Row(children: [
                  Expanded(
                    child: Semantics(
                      label: 'Campo de mensagem para o suporte', textField: true,
                      child: TextField(
                        controller: _chatCtrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: 'Digite sua dúvida...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(color: border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(color: border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(color: kPrimary, width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Botão de voz (reduzido de 64 para 48)
                  SizedBox(
                    width: 48, height: 48,
                    child: FittedBox(
                      child: VoiceFAB(voiceService: _voice),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    label: 'Enviar mensagem', button: true,
                    child: SizedBox(
                      width: 48, height: 48,
                      child: ElevatedButton(
                        onPressed: _sendMessage,
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(), padding: EdgeInsets.zero,
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Icon(Icons.send_rounded, size: 20),
                      ),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final _ChatMessage msg;
  final bool isDark;
  const _ChatBubble({required this.msg, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${msg.isBot ? "Suporte" : "Você"}: ${msg.text}',
      child: Align(
        alignment: msg.isBot ? Alignment.centerLeft : Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: const BoxConstraints(maxWidth: 260),
          decoration: BoxDecoration(
            color: msg.isBot
                ? (isDark ? kSurfaceDark : Colors.white)
                : kPrimary,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(msg.isBot ? 4 : 16),
              bottomRight: Radius.circular(msg.isBot ? 16 : 4),
            ),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Text(msg.text,
              style: GoogleFonts.inter(
                fontSize: 13, height: 1.4,
                color: msg.isBot ? (isDark ? kTextPrimaryDark : kTextPrimary) : Colors.white,
              )),
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isBot;
  const _ChatMessage({required this.text, required this.isBot});
}

class _FAQ {
  final String q, a;
  const _FAQ({required this.q, required this.a});
}
