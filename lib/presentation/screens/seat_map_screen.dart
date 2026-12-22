import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/venue_models.dart';
import '../../logic/booking/booking_bloc.dart';
import '../widgets/seat_map_canvas.dart';

class SeatMapScreen extends StatefulWidget {
  const SeatMapScreen({super.key});

  @override
  State<SeatMapScreen> createState() => _SeatMapScreenState();
}

class _SeatMapScreenState extends State<SeatMapScreen> {
  final TransformationController _controller = TransformationController();

  @override
  void initState() {
    super.initState();
    // Auto-fit the entire 1200px arena centered on your phone screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fitMapToScreen();
    });
  }

  void _fitMapToScreen() {
    final screenWidth = MediaQuery.of(context).size.width;
    // Calculate scale factor so the whole 1200px width fits on screen
    final scale = (screenWidth / 1210).clamp(0.20, 1.0);
    _controller.value = Matrix4.identity()..scale(scale);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingBloc, BookingState>(
      listener: (context, state) {
        if (state.conflictMessage != null) {
          HapticFeedback.vibrate();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.redAccent,
              content: Text(state.conflictMessage!),
              action: state.suggestedSeat != null
                  ? SnackBarAction(
                      label: 'PICK ${state.suggestedSeat!.id}',
                      textColor: Colors.white,
                      onPressed: () {
                        context.read<BookingBloc>().add(ToggleSeatEvent(state.suggestedSeat!));
                      },
                    )
                  : null,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFF0F172A),
          appBar: AppBar(
            backgroundColor: const Color(0xFF1E293B),
            elevation: 0,
            title: const Text('Echoes of Dhaka Live', style: TextStyle(fontSize: 16, color: Colors.white)),
            actions: [
              IconButton(
                icon: const Icon(Icons.fit_screen, color: Colors.white70),
                tooltip: 'Fit to Screen',
                onPressed: _fitMapToScreen,
              ),
              // Signature Moment: Smart adjacent pair finder
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: const Icon(Icons.auto_awesome, color: Colors.amber, size: 16),
                  label: const Text('Find 2 Together', style: TextStyle(color: Colors.white, fontSize: 12)),
                  backgroundColor: const Color(0xFF334155),
                  onPressed: () => _pickBestAdjacentPair(context, state),
                ),
              ),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 768;

              final mapWidget = Column(
                children: [
                  _buildTierLegend(),
                  Expanded(
                    child: InteractiveSeatMap(
                      seats: state.allSeats,
                      selectedSeatIds: state.selectedSeats.keys.toSet(),
                      onSeatTapped: (seat) {
                        HapticFeedback.lightImpact();
                        context.read<BookingBloc>().add(ToggleSeatEvent(seat));
                      },
                      transformController: _controller,
                    ),
                  ),
                ],
              );

              final summaryWidget = _buildOrderPanel(state);

              if (isTablet) {
                return Row(
                  children: [
                    Expanded(flex: 7, child: mapWidget),
                    const VerticalDivider(width: 1, color: Colors.white10),
                    Expanded(flex: 3, child: summaryWidget),
                  ],
                );
              }

              return Stack(
                children: [
                  mapWidget,
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: summaryWidget,
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTierLegend() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      color: const Color(0xFF1E293B),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: const [
            _LegendItem(color: Color(0xFF818CF8), label: 'Platinum ৳8k'),
            _LegendItem(color: Color(0xFFFBBF24), label: 'Gold ৳5k'),
            _LegendItem(color: Color(0xFF94A3B8), label: 'Silver ৳3k'),
            _LegendItem(color: Color(0xFFF87171), label: 'Bronze ৳1.5k'),
            _LegendItem(color: Color(0xFF334155), label: 'Sold'),
          ],
        ),
      ),
    );
  }

  void _pickBestAdjacentPair(BuildContext context, BookingState state) {
    final goldSeats = state.allSeats.where((s) => s.tier == SeatTier.gold && s.status == SeatStatus.available).toList();
    for (int i = 0; i < goldSeats.length - 1; i++) {
      if (goldSeats[i].row == goldSeats[i + 1].row && (goldSeats[i].number - goldSeats[i + 1].number).abs() == 1) {
        context.read<BookingBloc>().add(ToggleSeatEvent(goldSeats[i]));
        context.read<BookingBloc>().add(ToggleSeatEvent(goldSeats[i + 1]));

        // Smooth camera glide to the seats
        _controller.value = Matrix4.identity()
          ..translate(-goldSeats[i].x * 1.5 + 200, -goldSeats[i].y * 1.5 + 200)
          ..scale(1.5);

        HapticFeedback.heavyImpact();
        break;
      }
    }
  }

  Widget _buildOrderPanel(BookingState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, -3))],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  '${state.selectedSeats.length}/6 Seats Selected',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Text(
                  'Total: ৳${state.totalAmount}',
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: state.selectedSeats.isEmpty ? null : () => _showConfirmationModal(context, state),
                child: const Text('Confirm Booking', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmationModal(BuildContext context, BookingState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline, color: Color(0xFF10B981), size: 56),
            const SizedBox(height: 12),
            const Text('Booking Confirmed!', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('Seats: ${state.selectedSeats.keys.join(", ")}', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text('Total Paid: ৳${state.totalAmount}', style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
                onPressed: () => Navigator.pop(context),
                child: const Text('Done', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
      ],
    );
  }
}