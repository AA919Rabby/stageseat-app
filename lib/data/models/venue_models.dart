enum SeatTier { platinum, gold, silver, bronze }
enum SeatStatus { available, sold, blocked }

class Seat {
  final String id;
  final String section;
  final int row;
  final int number;
  final double x;
  final double y;
  final SeatTier tier;
  final SeatStatus status;
  final bool isAccessible;

  const Seat({
    required this.id,
    required this.section,
    required this.row,
    required this.number,
    required this.x,
    required this.y,
    required this.tier,
    required this.status,
    this.isAccessible = false,
  });

  Seat copyWith({SeatStatus? status}) {
    return Seat(
      id: id,
      section: section,
      row: row,
      number: number,
      x: x,
      y: y,
      tier: tier,
      status: status ?? this.status,
      isAccessible: isAccessible,
    );
  }

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      id: json['id'],
      section: json['section'],
      row: json['row'],
      number: json['number'],
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      tier: SeatTier.values.byName((json['tier'] as String).toLowerCase()),
      status: SeatStatus.values.byName((json['status'] as String).toLowerCase()),
      isAccessible: json['accessible'] ?? false,
    );
  }
}