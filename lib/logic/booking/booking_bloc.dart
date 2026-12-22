import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/venue_models.dart';
import '../../data/repositories/venue_repository.dart';

abstract class BookingEvent {}

class LoadVenueEvent extends BookingEvent {}

class ToggleSeatEvent extends BookingEvent {
  final Seat seat;
  ToggleSeatEvent(this.seat);
}

class RemoteSeatSoldEvent extends BookingEvent {
  final Seat soldSeat;
  RemoteSeatSoldEvent(this.soldSeat);
}

class BookingState {
  final List<Seat> allSeats;
  final Map<String, Seat> selectedSeats;
  final String? conflictMessage;
  final Seat? suggestedSeat;

  BookingState({
    required this.allSeats,
    required this.selectedSeats,
    this.conflictMessage,
    this.suggestedSeat,
  });

  int get totalAmount {
    const prices = {
      SeatTier.platinum: 8000,
      SeatTier.gold: 5000,
      SeatTier.silver: 3000,
      SeatTier.bronze: 1500,
    };
    return selectedSeats.values.fold(0, (sum, seat) => sum + (prices[seat.tier] ?? 0));
  }
}

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final VenueRepository repository;
  StreamSubscription? _liveSub;

  BookingBloc(this.repository) : super(BookingState(allSeats: [], selectedSeats: {})) {
    on<LoadVenueEvent>((event, emit) async {
      final seats = await repository.loadVenueData();
      emit(BookingState(allSeats: seats, selectedSeats: {}));

      _liveSub = repository.livePurchases.listen((soldSeat) {
        add(RemoteSeatSoldEvent(soldSeat));
      });
    });

    on<ToggleSeatEvent>((event, emit) {
      final updated = Map<String, Seat>.from(state.selectedSeats);
      if (updated.containsKey(event.seat.id)) {
        updated.remove(event.seat.id);
      } else {
        if (updated.length >= 6) return; // Strict max 6 rule
        if (event.seat.status == SeatStatus.available) {
          updated[event.seat.id] = event.seat;
        }
      }
      emit(BookingState(allSeats: state.allSeats, selectedSeats: updated));
    });

    on<RemoteSeatSoldEvent>((event, emit) {
      final updatedSeats = state.allSeats.map((s) => s.id == event.soldSeat.id ? event.soldSeat : s).toList();
      final updatedSelection = Map<String, Seat>.from(state.selectedSeats);

      String? conflictMsg;
      Seat? alternative;

      if (updatedSelection.containsKey(event.soldSeat.id)) {
        updatedSelection.remove(event.soldSeat.id);
        conflictMsg = "Seat ${event.soldSeat.id} was just purchased by another buyer!";

        try {
          alternative = updatedSeats.firstWhere(
            (s) => s.tier == event.soldSeat.tier && s.status == SeatStatus.available && !updatedSelection.containsKey(s.id),
          );
        } catch (_) {}
      }

      emit(BookingState(
        allSeats: updatedSeats,
        selectedSeats: updatedSelection,
        conflictMessage: conflictMsg,
        suggestedSeat: alternative,
      ));
    });
  }

  @override
  Future<void> close() {
    _liveSub?.cancel();
    return super.close();
  }
}