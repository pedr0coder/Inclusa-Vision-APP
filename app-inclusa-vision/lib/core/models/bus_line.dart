class BusSchedule {
  final String time;
  final bool isAccessible;
  const BusSchedule({required this.time, this.isAccessible = true});
}

class BusLine {
  final String id;
  final String lineNumber;
  final String origin;
  final String destination;
  final String estimatedTime;
  final bool hasWheelchairAccess;
  final List<BusSchedule> nextSchedules;
  final String? routeDescription;

  const BusLine({
    required this.id,
    required this.lineNumber,
    required this.origin,
    required this.destination,
    required this.estimatedTime,
    this.hasWheelchairAccess = true,
    required this.nextSchedules,
    this.routeDescription,
  });

  String get accessibilityLabel =>
      'Linha $lineNumber, de $origin até $destination. '
      'Tempo estimado: $estimatedTime. '
      '${hasWheelchairAccess ? 'Acessível para cadeirantes.' : 'Sem acessibilidade para cadeirantes.'} '
      'Próximos horários: ${nextSchedules.take(3).map((s) => s.time).join(", ")}.';
}

final List<BusLine> mockBusLines = [
  BusLine(
    id: '1', lineNumber: '088',
    origin: 'Terminal Central', destination: 'Shopping Norte',
    estimatedTime: '12 min', hasWheelchairAccess: true,
    nextSchedules: [BusSchedule(time: '14:30'), BusSchedule(time: '14:45'), BusSchedule(time: '15:00')],
    routeDescription: 'Terminal Central → Av. Brasil → Shopping Norte',
  ),
  BusLine(
    id: '2', lineNumber: '142',
    origin: 'Rodoviária', destination: 'Parque Municipal',
    estimatedTime: '18 min', hasWheelchairAccess: true,
    nextSchedules: [BusSchedule(time: '14:35'), BusSchedule(time: '14:52'), BusSchedule(time: '15:10')],
    routeDescription: 'Rodoviária → Centro → Parque Municipal',
  ),
  BusLine(
    id: '3', lineNumber: '215',
    origin: 'Hospital Geral', destination: 'Universidade Federal',
    estimatedTime: '25 min', hasWheelchairAccess: false,
    nextSchedules: [
      BusSchedule(time: '14:40', isAccessible: false),
      BusSchedule(time: '15:00', isAccessible: false),
      BusSchedule(time: '15:20', isAccessible: false),
    ],
    routeDescription: 'Hospital Geral → Av. Universitária → Campus',
  ),
  BusLine(
    id: '4', lineNumber: '310',
    origin: 'Estação Metrô Sul', destination: 'Centro Histórico',
    estimatedTime: '8 min', hasWheelchairAccess: true,
    nextSchedules: [BusSchedule(time: '14:32'), BusSchedule(time: '14:42'), BusSchedule(time: '14:52')],
    routeDescription: 'Metrô Sul → Praça da República → Centro Histórico',
  ),
  BusLine(
    id: '5', lineNumber: '502',
    origin: 'Bairro Novo', destination: 'Aeroporto',
    estimatedTime: '40 min', hasWheelchairAccess: true,
    nextSchedules: [BusSchedule(time: '14:50'), BusSchedule(time: '15:20'), BusSchedule(time: '15:50')],
    routeDescription: 'Bairro Novo → Anel Viário → Aeroporto Internacional',
  ),
];
