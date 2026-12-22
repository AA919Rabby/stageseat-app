import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/models/venue_models.dart';

class InteractiveSeatMap extends StatefulWidget {
  final List<Seat> seats;
  final Set<String> selectedSeatIds;
  final Function(Seat) onSeatTapped;
  final TransformationController transformController;

  const InteractiveSeatMap({
    super.key,
    required this.seats,
    required this.selectedSeatIds,
    required this.onSeatTapped,
    required this.transformController,
  });

  @override
  State<InteractiveSeatMap> createState() => _InteractiveSeatMapState();
}

class _InteractiveSeatMapState extends State<InteractiveSeatMap> {
  void _handleTapUp(TapUpDetails details) {
    // Convert touch to scene coordinates
    final Offset localTouch = widget.transformController.toScene(details.localPosition);

    for (final seat in widget.seats) {
      final dx = seat.x - localTouch.dx;
      final dy = seat.y - localTouch.dy;
      // Hit detection radius (8px)
      if (sqrt(dx * dx + dy * dy) <= 8.0) {
        widget.onSeatTapped(seat);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapUp: _handleTapUp,
      child: InteractiveViewer(
        transformationController: widget.transformController,
        boundaryMargin: const EdgeInsets.all(50),
        minScale: 0.20, // Allows full zoom out to see all sections
        maxScale: 4.5,
        child: SizedBox(
          width: 1200,
          height: 760,
          child: CustomPaint(
            painter: _SeatMapPainter(
              seats: widget.seats,
              selectedIds: widget.selectedSeatIds,
            ),
          ),
        ),
      ),
    );
  }
}

class _SeatMapPainter extends CustomPainter {
  final List<Seat> seats;
  final Set<String> selectedIds;

  _SeatMapPainter({required this.seats, required this.selectedIds});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Centered Stage (x: 400 to 800, y: 20 to 90)
    final stageRect = const Rect.fromLTWH(400, 20, 400, 70);
    final stagePaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.fill;

    final stageBorder = Paint()
      ..color = const Color(0xFF64748B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final rrect = RRect.fromRectAndRadius(stageRect, const Radius.circular(10));
    canvas.drawRRect(rrect, stagePaint);
    canvas.drawRRect(rrect, stageBorder);

    // Text: STAGE
    final tp = TextPainter(
      text: const TextSpan(
        text: 'STAGE / PERFORMANCE AREA',
        style: TextStyle(
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(stageRect.center.dx - tp.width / 2, stageRect.center.dy - tp.height / 2));

    // 2. Tier Color Map
    const tierColors = {
      SeatTier.platinum: Color(0xFF818CF8), // Purple
      SeatTier.gold: Color(0xFFFBBF24),     // Amber
      SeatTier.silver: Color(0xFF94A3B8),   // Silver / Slate
      SeatTier.bronze: Color(0xFFF87171),   // Coral Red
    };

    final soldPaint = Paint()..color = const Color(0xFF334155);
    final blockedPaint = Paint()..color = const Color(0xFF0F172A);
    final selectedPaint = Paint()..color = const Color(0xFF10B981); // Emerald Green

    // 3. Draw All ~2,900 Seats in a single GPU pass
    for (final seat in seats) {
      final center = Offset(seat.x, seat.y);

      if (selectedIds.contains(seat.id)) {
        // Selection highlight ring
        canvas.drawCircle(
          center,
          6.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        canvas.drawCircle(center, 4.2, selectedPaint);
      } else {
        switch (seat.status) {
          case SeatStatus.sold:
            canvas.drawCircle(center, 4.0, soldPaint);
            break;
          case SeatStatus.blocked:
            canvas.drawCircle(center, 4.0, blockedPaint);
            break;
          case SeatStatus.available:
            final color = tierColors[seat.tier] ?? Colors.grey;
            canvas.drawCircle(center, 4.0, Paint()..color = color);
            break;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SeatMapPainter oldDelegate) {
    return oldDelegate.seats != seats || oldDelegate.selectedIds != selectedIds;
  }
}