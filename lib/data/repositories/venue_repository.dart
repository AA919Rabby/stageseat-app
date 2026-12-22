import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../models/venue_models.dart';

class VenueRepository {
  List<Seat> _seats = [];
  Map<SeatTier, int> _prices = {};
  final StreamController<Seat> _soldEventController = StreamController.broadcast();
  Timer? _timer;

  Stream<Seat> get livePurchases => _soldEventController.stream;
  Map<SeatTier, int> get prices => _prices;

  Future<List<Seat>> loadVenueData() async {
    final rawString = await rootBundle.loadString('assets/data/stageseat-venue.json');
    final data = json.decode(rawString);

    final rawPrices = data['price_by_tier_bdt'] as Map<String, dynamic>;
    _prices = {
      SeatTier.platinum: rawPrices['platinum'] ?? 8000,
      SeatTier.gold: rawPrices['gold'] ?? 5000,
      SeatTier.silver: rawPrices['silver'] ?? 3000,
      SeatTier.bronze: rawPrices['bronze'] ?? 1500,
    };

    final rawSeats = data['seats'] as List;
    _seats = rawSeats.map((s) => Seat.fromJson(s)).toList();

    _startLiveDemandSimulation();
    return _seats;
  }

  void _startLiveDemandSimulation() {
    _scheduleNextPurchase();
  }

  void _scheduleNextPurchase() {
    final random = Random();
    final delay = 2000 + random.nextInt(2000); // 2 to 4 seconds
    _timer = Timer(Duration(milliseconds: delay), () {
      final availableIndices = <int>[];
      for (int i = 0; i < _seats.length; i++) {
        if (_seats[i].status == SeatStatus.available) {
          availableIndices.add(i);
        }
      }

      if (availableIndices.isNotEmpty) {
        final chosenIdx = availableIndices[random.nextInt(availableIndices.length)];
        final updatedSeat = _seats[chosenIdx].copyWith(status: SeatStatus.sold);
        _seats[chosenIdx] = updatedSeat;
        _soldEventController.add(updatedSeat);
      }
      _scheduleNextPurchase();
    });
  }

  void dispose() {
    _timer?.cancel();
    _soldEventController.close();
  }
}