import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/models/bus_line.dart';
import '../../core/theme/app_colors.dart';

class MapViewWidget extends StatefulWidget {
  final List<BusLine> lines;

  /// Nome do local a mostrar no mapa (ex.: vindo do Gemini/VoiceFAB).
  /// Sempre que mudar para um novo valor, o mapa pesquisa e move a câmara.
  final String? destinationQuery;
  const MapViewWidget({super.key, required this.lines, this.destinationQuery});
  @override
  State<MapViewWidget> createState() => _MapViewWidgetState();
}

class _MapViewWidgetState extends State<MapViewWidget> {
  static const LatLng _sorocaba = LatLng(-23.5015, -47.4581);
  static const LatLng _busPosition = LatLng(-23.5050, -47.4600);

  BusLine? _selected;
  final MapController _mapController = MapController();
  LatLng? _userPosition;
  LatLng? _destination;
  String? _destinationName;

  @override
  void didUpdateWidget(covariant MapViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final q = widget.destinationQuery;
    if (q != null && q.trim().isNotEmpty && q != oldWidget.destinationQuery) {
      showDestination(q);
    }
  }

  /// 1) Nominatim (OpenStreetMap): nome do local -> coordenadas. Devolve null se não achar.
  Future<LatLng?> searchPlace(String place) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': place,
      'format': 'jsonv2',
      'limit': '1',
      'countrycodes': 'br',
      // Prioriza resultados perto de Sorocaba (sem restringir).
      'viewbox': '-47.60,-23.38,-47.30,-23.60',
    });
    final res = await http.get(uri, headers: {
      // A política do Nominatim exige um User-Agent identificando o app.
      'User-Agent': 'AccessiBus/1.0 (com.example.acessibus)',
      'Accept-Language': 'pt-BR',
    }).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Nominatim respondeu ${res.statusCode}');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    if (list.isEmpty) return null;
    final first = list.first as Map<String, dynamic>;
    return LatLng(
      double.parse(first['lat'] as String),
      double.parse(first['lon'] as String),
    );
  }

  /// 2) Move a câmara do MapController para as coordenadas.
  void moveCamera(LatLng target, {double zoom = 15.0}) {
    _mapController.move(target, zoom);
  }

  /// Junta tudo: pesquisa, coloca o pino e move a câmara.
  Future<void> showDestination(String place) async {
    try {
      final point = await searchPlace(place);
      if (!mounted) return;
      if (point == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Local não encontrado: $place'),
          behavior: SnackBarBehavior.floating,
        ));
        return;
      }
      setState(() {
        _destination = point;
        _destinationName = place;
      });
      moveCamera(point);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Erro ao buscar o local: $e'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.lines.isNotEmpty) _selected = widget.lines.first;
    // Pede o GPS somente aqui, ao abrir o mapa (nunca no login).
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestLocation());
    final q = widget.destinationQuery;
    if (q != null && q.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => showDestination(q));
    }
  }

  Future<void> _requestLocation({bool recenter = false}) async {
    try {
      var status = await Permission.locationWhenInUse.status;
      if (!status.isGranted) {
        status = await Permission.locationWhenInUse.request();
      }
      if (!mounted) return;

      if (status.isGranted) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          ),
        );
        if (!mounted) return;
        final me = LatLng(pos.latitude, pos.longitude);
        setState(() => _userPosition = me);
        if (_destination == null || recenter) _mapController.move(me, 15);
      } else {
        // Negada ou negada permanentemente: orienta o usuário até as configurações.
        _showPermissionDialog(permanent: status.isPermanentlyDenied);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Não foi possível obter a localização: $e'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  void _showPermissionDialog({required bool permanent}) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Permissão de localização'),
        content: Text(permanent
            ? 'A permissão de localização está bloqueada. Abra as configurações do app e permita o acesso à localização para ver sua posição no mapa.'
            : 'Precisamos da sua localização para mostrar onde você está no mapa. Você pode permitir nas configurações do app.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Agora não'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: const Text('Abrir configurações'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? kCardDark : kSurface;
    final border = isDark ? kBorderDark : kBorderLight;
    final textColor = isDark ? kTextPrimaryDark : kTextPrimary;
    final subColor = isDark ? kTextSecondaryDark : kTextSecondary;

    return Column(
      children: [
        // Seletor de linha
        SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: widget.lines.length,
            itemBuilder: (ctx, i) {
              final l = widget.lines[i];
              final sel = _selected?.id == l.id;
              return Semantics(
                label: 'Ver rota da linha ${l.lineNumber} no mapa',
                button: true,
                selected: sel,
                child: GestureDetector(
                  onTap: () => setState(() => _selected = l),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? kPrimary : cardBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: sel ? kPrimary : border),
                    ),
                    child: Text('Linha ${l.lineNumber}',
                        style: GoogleFonts.inter(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: sel ? Colors.white : subColor,
                        )),
                  ),
                ),
              );
            },
          ),
        ),

        // Mapa
        Expanded(
          child: _selected == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        FlutterMap(
                          mapController: _mapController,
                          options: const MapOptions(
                            initialCenter: _sorocaba,
                            initialZoom: 14,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.example.acessibus',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: _busPosition,
                                  width: 48,
                                  height: 48,
                                  child: Semantics(
                                    button: true,
                                    label: 'Ônibus Linha 65. Aproximadamente 5 minutos de distância.',
                                    child: const Icon(
                                      Icons.directions_bus,
                                      color: Color(0xFF1A6AD2),
                                      size: 40,
                                    ),
                                  ),
                                ),
                                // 3) Pino do destino
                                if (_destination != null)
                                  Marker(
                                    point: _destination!,
                                    width: 48,
                                    height: 48,
                                    alignment: Alignment.topCenter,
                                    child: Semantics(
                                      label: 'Destino: ${_destinationName ?? ''}',
                                      child: const Icon(
                                        Icons.location_on,
                                        color: kError,
                                        size: 44,
                                      ),
                                    ),
                                  ),
                                if (_userPosition != null)
                                  Marker(
                                    point: _userPosition!,
                                    width: 28,
                                    height: 28,
                                    child: Semantics(
                                      label: 'Sua localização atual',
                                      child: Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: kPrimary,
                                          border: Border.all(color: Colors.white, width: 3),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),

                        // Botão Minha Localização
                        Positioned(
                          bottom: 16, left: 16,
                          child: Semantics(
                            button: true,
                            label: 'Minha localização',
                            child: FloatingActionButton.small(
                              heroTag: 'my_location_fab',
                              backgroundColor: kPrimary,
                              onPressed: () => _requestLocation(recenter: true),
                              child: const Icon(Icons.my_location, color: Colors.white),
                            ),
                          ),
                        ),

                        // Info da linha
                        Positioned(
                          top: 12, left: 12, right: 12,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: border),
                            ),
                            child: Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(8)),
                                child: Text('Linha ${_selected!.lineNumber}',
                                    style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${_selected!.origin} → ${_selected!.destination}',
                                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: textColor),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ]),
                          ),
                        ),

                        // Tempo
                        Positioned(
                          bottom: 16, right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: kPrimaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.schedule_rounded, size: 16, color: kPrimary),
                              const SizedBox(width: 4),
                              Text(_selected!.estimatedTime,
                                  style: GoogleFonts.inter(color: kPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
