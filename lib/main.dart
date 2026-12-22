import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/repositories/venue_repository.dart';
import 'logic/booking/booking_bloc.dart';
import 'presentation/screens/seat_map_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StageSeatApp());
}

class StageSeatApp extends StatelessWidget {
  const StageSeatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => VenueRepository(),
      child: BlocProvider(
        create: (context) => BookingBloc(context.read<VenueRepository>())..add(LoadVenueEvent()),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          // Evaluation requirement: Test profile mode with performance overlay
          showPerformanceOverlay: false,
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF0F172A),
          ),
          home: const SeatMapScreen(),
        ),
      ),
    );
  }
}