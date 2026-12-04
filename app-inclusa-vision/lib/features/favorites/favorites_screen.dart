import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/providers/favorites_provider.dart';
import '../../core/services/voice_service.dart';
import '../../core/widgets/voice_fab.dart';
import '../../core/theme/app_colors.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? kBackgroundDark : kBackground;
    final textColor = isDark ? kTextPrimaryDark : kTextPrimary;
    final subColor = isDark ? kTextSecondaryDark : kTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text('Favoritos',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: textColor)),
        leading: Semantics(
          label: 'Voltar ao início', button: true,
          child: const BackButton(),
        ),
      ),
      body: Stack(
        children: [
          fav.favorites.isEmpty
              ? Center(
                  child: Semantics(
                    label: 'Nenhuma rota favorita ainda. Vá até buscar ônibus e favorite uma linha.',
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.star_border_rounded, size: 80, color: kPrimary.withOpacity(0.3)),
                      const SizedBox(height: 16),
                      Text('Nenhum favorito ainda.',
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: textColor)),
                      const SizedBox(height: 8),
                      Text('Busque uma linha e toque na ⭐ para salvar.',
                          style: GoogleFonts.inter(fontSize: 14, color: subColor), textAlign: TextAlign.center),
                    ]),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: fav.favorites.length,
                  itemBuilder: (ctx, i) {
                    final route = fav.favorites[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Semantics(
                        label: route.accessibilityLabel,
                        child: Dismissible(
                          key: Key(route.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: kError.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(Icons.delete_outline_rounded, color: kError, size: 28,
                                semanticLabel: 'Remover dos favoritos'),
                          ),
                          confirmDismiss: (_) async {
                            return await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                title: Text('Remover favorito?',
                                    style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                                content: Text('Deseja remover a Linha ${route.lineNumber} dos favoritos?',
                                    style: GoogleFonts.inter(fontSize: 14)),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancelar'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    style: TextButton.styleFrom(foregroundColor: kError),
                                    child: const Text('Remover'),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (_) => fav.removeFavorite(route.id),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDark ? kCardDark : kSurface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: isDark ? kBorderDark : kBorderLight),
                              boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(children: [
                                // Ícone de linha
                                Container(
                                  width: 48, height: 48,
                                  decoration: BoxDecoration(color: kPrimaryContainer, borderRadius: BorderRadius.circular(14)),
                                  child: Center(
                                    child: Text(route.lineNumber,
                                        style: GoogleFonts.inter(color: kPrimary, fontWeight: FontWeight.w800, fontSize: 13)),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Rota
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Row(children: [
                                      Container(width: 8, height: 8,
                                          decoration: const BoxDecoration(shape: BoxShape.circle, color: kBusDot)),
                                      const SizedBox(width: 6),
                                      Expanded(child: Text(route.origin,
                                          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor),
                                          overflow: TextOverflow.ellipsis)),
                                    ]),
                                    const SizedBox(height: 2),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 3),
                                      child: Container(width: 2, height: 12, color: isDark ? kBorderDark : kBorderLight),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(children: [
                                      Container(width: 8, height: 8,
                                          decoration: const BoxDecoration(shape: BoxShape.circle, color: kDestinationDot)),
                                      const SizedBox(width: 6),
                                      Expanded(child: Text(route.destination,
                                          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor),
                                          overflow: TextOverflow.ellipsis)),
                                    ]),
                                    const SizedBox(height: 8),
                                    Row(children: [
                                      const Icon(Icons.schedule_rounded, size: 14, color: kPrimary),
                                      const SizedBox(width: 4),
                                      Text(route.estimatedTime,
                                          style: GoogleFonts.inter(fontSize: 12, color: kPrimary, fontWeight: FontWeight.w600)),
                                      if (route.hasWheelchairAccess) ...[
                                        const SizedBox(width: 10),
                                        const Icon(Icons.accessible_rounded, size: 14, color: kAccessibilityBlue,
                                            semanticLabel: 'Acessível'),
                                      ],
                                    ]),
                                  ]),
                                ),

                                // Lixeira
                                Semantics(
                                  label: 'Remover linha ${route.lineNumber} dos favoritos', button: true,
                                  child: SizedBox(
                                    width: 44, height: 44,
                                    child: IconButton(
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.delete_outline_rounded, color: kError, size: 22),
                                      onPressed: () => fav.removeFavorite(route.id),
                                    ),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

          // FAB Voz
          Positioned(
            bottom: 24, left: 0, right: 0,
            child: Center(child: VoiceFAB(voiceService: VoiceService())),
          ),
        ],
      ),
    );
  }
}
