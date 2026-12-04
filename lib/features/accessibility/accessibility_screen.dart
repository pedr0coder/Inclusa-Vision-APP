import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/providers/accessibility_provider.dart';
import '../../core/theme/app_colors.dart';

class AccessibilityScreen extends StatefulWidget {
  const AccessibilityScreen({super.key});
  @override
  State<AccessibilityScreen> createState() => _AccessibilityScreenState();
}

class _AccessibilityScreenState extends State<AccessibilityScreen> {

  @override
  Widget build(BuildContext context) {
    final acc = context.watch<AccessibilityProvider>();
    final isDark = acc.darkMode;
    final bg = isDark ? kBackgroundDark : kBackground;
    final cardBg = isDark ? kCardDark : kSurface;
    final border = isDark ? kBorderDark : kBorderLight;
    final textColor = isDark ? kTextPrimaryDark : kTextPrimary;
    final subColor = isDark ? kTextSecondaryDark : kTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text('Acessibilidade',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: textColor)),
        leading: Semantics(label: 'Voltar ao início', button: true, child: const BackButton()),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              // Descrição
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  'Personalize sua experiência no Inclusa Vision. As alterações são aplicadas imediatamente.',
                  style: GoogleFonts.inter(fontSize: 14, color: subColor, height: 1.5),
                ),
              ),

              const SizedBox(height: 24),

              // ── Bloco Visual ─────────────────────────────────────────
              _SectionHeader(title: 'Visual', icon: Icons.visibility_rounded, isDark: isDark),
              const SizedBox(height: 10),
              _ToggleCard(
                cardBg: cardBg, border: border, textColor: textColor, subColor: subColor,
                icon: Icons.format_size_rounded,
                title: 'Fonte grande',
                subtitle: 'Aumenta o tamanho do texto em todo o aplicativo',
                value: acc.largeFonts,
                semanticsLabel: 'Fonte grande. '
                    '${acc.largeFonts ? "Ativado" : "Desativado"}. '
                    'Toque para ${acc.largeFonts ? "desativar" : "ativar"}.',
                onChanged: (v) => context.read<AccessibilityProvider>().setLargeFonts(v),
              ),
              const SizedBox(height: 10),
              _ToggleCard(
                cardBg: cardBg, border: border, textColor: textColor, subColor: subColor,
                icon: Icons.dark_mode_rounded,
                title: 'Modo escuro',
                subtitle: 'Reduz o brilho da tela e melhora o conforto visual',
                value: acc.darkMode,
                semanticsLabel: 'Modo escuro. '
                    '${acc.darkMode ? "Ativado" : "Desativado"}. '
                    'Toque para ${acc.darkMode ? "desativar" : "ativar"}.',
                onChanged: (v) => context.read<AccessibilityProvider>().setDarkMode(v),
              ),

              const SizedBox(height: 24),

              // Status atual
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kPrimaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Semantics(
                  label: 'Resumo das configurações ativas',
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Icon(Icons.info_outline_rounded, color: kPrimary, size: 18),
                      const SizedBox(width: 8),
                      Text('Configurações ativas',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: kPrimaryDark, fontSize: 14)),
                    ]),
                    const SizedBox(height: 8),
                    Text(
                      'Fonte grande: ${acc.largeFonts ? "✓" : "✗"}  '
                      'Modo escuro: ${acc.darkMode ? "✓" : "✗"}',
                      style: GoogleFonts.inter(fontSize: 13, color: kPrimaryDark, height: 1.4),
                    ),
                  ]),
                ),
              ),
            ],
          ),

        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isDark;
  const _SectionHeader({required this.title, required this.icon, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: 'Seção $title',
      child: Row(children: [
        Icon(icon, color: kPrimary, size: 20),
        const SizedBox(width: 8),
        Text(title,
            style: GoogleFonts.inter(
              fontSize: 16, fontWeight: FontWeight.w700,
              color: isDark ? kTextPrimaryDark : kTextPrimary,
            )),
      ]),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  final Color cardBg, border, textColor, subColor;
  final IconData icon;
  final String title, subtitle, semanticsLabel;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleCard({
    required this.cardBg, required this.border,
    required this.textColor, required this.subColor,
    required this.icon, required this.title,
    required this.subtitle, required this.semanticsLabel,
    required this.value, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      toggled: value,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: value ? kPrimary.withOpacity(0.4) : border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: value ? kPrimaryContainer : border.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: value ? kPrimary : subColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: textColor)),
                const SizedBox(height: 2),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: subColor)),
              ]),
            ),
            Switch(value: value, onChanged: onChanged),
          ]),
        ),
      ),
    );
  }
}
