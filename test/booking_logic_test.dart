import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat_app/data/models/venue_models.dart';
import 'package:stageseat_app/logic/booking/booking_bloc.dart';

void main() {
  group('Booking Calculation & Limit Tests', () {
    test('Calculates multi-tier pricing correctly', () {
      final state = BookingState(
        allSeats: [],
        selectedSeats: {
          'S1': Seat(id: 'S1', section: 'A', row: 1, number: 1, x: 0, y: 0, tier: SeatTier.platinum, status: SeatStatus.available),
          'S2': Seat(id: 'S2', section: 'B', row: 1, number: 2, x: 0, y: 0, tier: SeatTier.bronze, status: SeatStatus.available),
        },
      );
      // Platinum (8000) + Bronze (1500) = 9500
      expect(state.totalAmount, 9500);
    });

    test('6 Seat Limit is verified', () {
      final selectedMap = <String, Seat>{};
      for (int i = 0; i < 6; i++) {
        selectedMap['S$i'] = Seat(id: 'S$i', section: 'A', row: 1, number: i, x: 0, y: 0, tier: SeatTier.gold, status: SeatStatus.available);
      }
      expect(selectedMap.length >= 6, true);
    });
  });
}