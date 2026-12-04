import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/bus_line.dart';
import '../../core/providers/favorites_provider.dart';
import '../../core/services/voice_service.dart';
import '../../core/widgets/voice_fab.dart';
import '../../core/widgets/accessible_card.dart';
import '../../core/theme/app_colors.dart';
import 'map_view_widget.dart';

class BusSearchScreen extends StatefulWidget {
  const BusSearchScreen({super.key});
  @override
  State<BusSearchScreen> createState() => _BusSearchScreenState();
}

class _BusSearchScreenState extends State<BusSearchScreen>
    with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  final VoiceService _voice = VoiceService();
  late TabController _tabCtrl;
  List<BusLine> _results = mockBusLines;
  String _query = '';
  String? _destination;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _searchCtrl.addListener(() {
      setState(() {
        _query = _searchCtrl.text.toLowerCase();
        _results = mockBusLines.where((l) =>
            l.lineNumber.toLowerCase().contains(_query) ||
            l.origin.toLowerCase().contains(_query) ||
            l.destination.toLowerCase().contains(_query)).toList();
      });
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? kBackgroundDark : kBackground;
    final textColor = isDark ? kTextPrimaryDark : kTextPrimary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text('Buscar Ônibus',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: textColor)),
        leading: Semantics(
          label: 'Voltar ao início', button: true,
          child: const BackButton(),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: kPrimary,
          unselectedLabelColor: isDark ? kTextSecondaryDark : kTextSecondary,
          indicatorColor: kPrimary,
          indicatorWeight: 3,
          tabs: [
            Tab(
              child: Semantics(
                label: 'Ver lista de linhas de ônibus', button: true,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.list_rounded, size: 18),
                  const SizedBox(width: 6),
                  Text('Lista', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
            Tab(
              child: Semantics(
                label: 'Ver mapa das rotas', button: true,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.map_outlined, size: 18),
                  const SizedBox(width: 6),
                  Text('Mapa', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // ── Barra de busca ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Semantics(
                  label: 'Campo de busca de ônibus. Digite linha, origem ou destino.',
                  textField: true,
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Buscar linha, origem ou destino...',
                      prefixIcon: const Icon(Icons.search_rounded, color: kPrimary),
                      suffixIcon: _query.isNotEmpty
                          ? Semantics(
                              label: 'Limpar busca', button: true,
                              child: IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () { _searchCtrl.clear(); setState(() => _query = ''); },
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),

              // ── TabBarView ────────────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    // ── Aba Lista ────────────────────────────────────────
                    _results.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.search_off_rounded, size: 64, color: kPrimary),
                                const SizedBox(height: 16),
                                Text('Nenhum resultado encontrado.',
                                    style: GoogleFonts.inter(fontSize: 16, color: isDark ? kTextSecondaryDark : kTextSecondary)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                            itemCount: _results.length,
                            itemBuilder: (ctx, i) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _BusLineCard(line: _results[i]),
                            ),
                          ),

                    // ── Aba Mapa ─────────────────────────────────────────
                    MapViewWidget(lines: _results, destinationQuery: _destination),
                  ],
                ),
              ),
            ],
          ),

          // ── FAB Voz ────────────────────────────────────────────────────
          Positioned(
            bottom: 24, left: 0, right: 0,
            child: Center(
              child: VoiceFAB(
                voiceService: _voice,
                onDestination: (d) {
                  setState(() => _destination = d);
                  _tabCtrl.animateTo(1); // abre a aba do mapa
                },
                onResult: (cmd) {
                  _searchCtrl.text = cmd;
                  setState(() {
                    _query = cmd.toLowerCase();
                    _results = mockBusLines.where((l) =>
                        l.lineNumber.toLowerCase().contains(_query) ||
                        l.origin.toLowerCase().contains(_query) ||
                        l.destination.toLowerCase().contains(_query)).toList();
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Card de linha de ônibus ──────────────────────────────────────────────────
class _BusLineCard extends StatelessWidget {
  final BusLine line;
  const _BusLineCard({required this.line});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final isFav = fav.isFavorite(line.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? kCardDark : kSurface;
    final border = isDark ? kBorderDark : kBorderLight;
    final textColor = isDark ? kTextPrimaryDark : kTextPrimary;
    final subColor = isDark ? kTextSecondaryDark : kTextSecondary;

    return Semantics(
      label: line.accessibilityLabel,
      child: Container(
        decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
          boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Linha + Acessível + Favoritar
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(8)),
                  child: Text('Linha ${line.lineNumber}',
                      style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                ),
                const SizedBox(width: 8),
                if (line.hasWheelchairAccess)
                  Tooltip(
                    message: 'Acessível para cadeirantes',
                    child: Icon(Icons.accessible_rounded, color: kAccessibilityBlue, size: 22,
                        semanticLabel: 'Acessível para cadeirantes'),
                  ),
                const Spacer(),
                Semantics(
                  label: isFav ? 'Remover ${line.lineNumber} dos favoritos' : 'Adicionar ${line.lineNumber} aos favoritos',
                  button: true,
                  child: SizedBox(
                    width: 44, height: 44,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(isFav ? Icons.star_rounded : Icons.star_border_rounded,
                          color: isFav ? kWarning : subColor),
                      onPressed: () => fav.toggleFavorite(line),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 14),

              // Origem → Destino
              Row(children: [
                Column(children: [
                  Container(width: 12, height: 12,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: kBusDot)),
                  Container(width: 2, height: 28, color: isDark ? kBorderDark : kBorderLight),
                  Container(width: 12, height: 12,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: kDestinationDot)),
                ]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(line.origin,
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
                    const SizedBox(height: 14),
                    Text(line.destination,
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Icon(Icons.schedule_rounded, size: 16, color: kPrimary),
                  const SizedBox(height: 2),
                  Text(line.estimatedTime,
                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: kPrimary)),
                ]),
              ]),

              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 10),

              // Horários
              Semantics(
                label: 'Próximos horários para a linha ${line.lineNumber}',
                child: Row(children: [
                  Text('Próximos: ',
                      style: GoogleFonts.inter(fontSize: 12, color: subColor)),
                  const SizedBox(width: 6),
                  ...line.nextSchedules.take(3).map((s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: BusTimeButton(
                      time: s.time, lineNumber: line.lineNumber,
                      onTap: () => _showTimeDialog(context, s.time, line.lineNumber),
                    ),
                  )),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTimeDialog(BuildContext context, String time, String line) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Semantics(
          label: 'Horário selecionado: $time para a linha $line',
          child: Text('Horário $time', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        ),
        content: Text('Linha $line selecionada para o horário das $time.',
            style: GoogleFonts.inter(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
