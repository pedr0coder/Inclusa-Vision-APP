import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/voice_service.dart';
import '../../core/widgets/voice_fab.dart';
import '../../core/theme/app_colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  final VoiceService _voiceService = VoiceService();
  late List<AnimationController> _cardAnims;
  late List<Animation<double>> _cardFades;
  late List<Animation<Offset>> _cardSlides;

  final _cards = const [
    _DashCard(route: '/bus-search', icon: Icons.directions_bus_rounded,
        label: 'Buscar Ônibus', subtitle: 'Encontre sua linha',
        semanticsLabel: 'Buscar Ônibus. Encontre linhas de ônibus próximas.'),
    _DashCard(route: '/favorites', icon: Icons.star_border_rounded,
        label: 'Favoritos', subtitle: 'Suas rotas salvas',
        semanticsLabel: 'Favoritos. Acesse suas rotas salvas.'),
    _DashCard(route: '/accessibility', icon: Icons.accessibility_new_rounded,
        label: 'Acessibilidade', subtitle: 'Personalize o app',
        semanticsLabel: 'Acessibilidade. Personalize as configurações do aplicativo.'),
    _DashCard(route: '/help', icon: Icons.help_outline_rounded,
        label: 'Ajuda', subtitle: 'Dúvidas frequentes',
        semanticsLabel: 'Ajuda. Perguntas frequentes e suporte.'),
  ];

  @override
  void initState() {
    super.initState();
    _cardAnims = List.generate(4, (i) => AnimationController(
      vsync: this, duration: Duration(milliseconds: 400 + i * 80),
    ));
    _cardFades = _cardAnims.map((c) =>
        CurvedAnimation(parent: c, curve: Curves.easeIn)).toList();
    _cardSlides = _cardAnims.map((c) =>
        Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
            .animate(CurvedAnimation(parent: c, curve: Curves.easeOut))).toList();

    // Anima os cards ao entrar
    Future.delayed(const Duration(milliseconds: 100), () {
      for (var i = 0; i < _cardAnims.length; i++) {
        Future.delayed(Duration(milliseconds: i * 80), () {
          if (mounted) _cardAnims[i].forward();
        });
      }
    });
  }

  @override
  void dispose() {
    for (final c in _cardAnims) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? kBackgroundDark : kBackground;
    final textColor = isDark ? kTextPrimaryDark : kTextPrimary;
    final subColor = isDark ? kTextSecondaryDark : kTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            // Background watermark
            Positioned(
              bottom: -40, right: -40,
              child: Opacity(
                opacity: 0.04,
                child: Icon(Icons.directions_bus_rounded,
                    size: 280, color: kPrimary),
              ),
            ),

            Column(
              children: [
                // ── Header ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      // Logo
                      Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [kPrimary, kPrimaryLight],
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 10),
                      Text('Inclusa Vision',
                          style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: kPrimary)),
                      const Spacer(),
                      // Perfil
                      Semantics(
                        label: 'Acessar perfil do usuário ${user?.name ?? ""}', button: true,
                        child: InkWell(
                          onTap: () => Navigator.pushNamed(context, '/profile'),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: 48, height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: kPrimaryContainer,
                              border: Border.all(color: kPrimary.withOpacity(0.3), width: 2),
                            ),
                            child: const Icon(Icons.person_rounded, color: kPrimary, size: 26),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Saudação ─────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Olá, ${user?.isAnonymous == true ? "Visitante" : (user?.name.split(" ").first ?? "Usuário")}! 👋',
                            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700, color: textColor)),
                        const SizedBox(height: 4),
                        Text('Para onde vamos hoje?',
                            style: GoogleFonts.inter(fontSize: 15, color: subColor)),
                      ],
                    ),
                  ),
                ),

                // ── Grid 2x2 ─────────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      children: List.generate(4, (i) {
                        final card = _cards[i];
                        return FadeTransition(
                          opacity: _cardFades[i],
                          child: SlideTransition(
                            position: _cardSlides[i],
                            child: _DashboardCardWidget(card: card),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),

            // ── FAB Voz ──────────────────────────────────────────────────
            Positioned(
              bottom: 24, left: 0, right: 0,
              child: Center(
                child: VoiceFAB(voiceService: _voiceService),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashCard {
  final String route;
  final IconData icon;
  final String label;
  final String subtitle;
  final String semanticsLabel;
  const _DashCard({
    required this.route, required this.icon,
    required this.label, required this.subtitle,
    required this.semanticsLabel,
  });
}

class _DashboardCardWidget extends StatefulWidget {
  final _DashCard card;
  const _DashboardCardWidget({required this.card});
  @override
  State<_DashboardCardWidget> createState() => _DashboardCardWidgetState();
}

class _DashboardCardWidgetState extends State<_DashboardCardWidget> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? kCardDark : kSurface;
    final border = isDark ? kBorderDark : kBorderLight;
    final textColor = isDark ? kTextPrimaryDark : kTextPrimary;
    final subColor = isDark ? kTextSecondaryDark : kTextSecondary;

    return Semantics(
      label: widget.card.semanticsLabel,
      button: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) { setState(() => _pressed = false); Navigator.pushNamed(context, widget.card.route); },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: kPrimary.withOpacity(isDark ? 0.08 : 0.06),
                  blurRadius: 16, offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.card.icon, size: 38, color: kPrimary),
                  const SizedBox(height: 14),
                  Text(widget.card.label,
                      style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
                  const SizedBox(height: 4),
                  Text(widget.card.subtitle,
                      style: GoogleFonts.inter(fontSize: 12, color: subColor)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
