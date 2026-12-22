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
    final Offset localTouch = widget.transformController.toScene(details.localPosition);

    for (final seat in widget.seats) {
      final dx = seat.x - localTouch.dx;
      final dy = seat.y - localTouch.dy;
      if (sqrt(dx * dx + dy * dy) <= 7.0) {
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
        boundaryMargin: const EdgeInsets.all(300),
        minScale: 0.5,
        maxScale: 5.0,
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
    final stageRect = const Rect.fromLTWH(400, 20, 400, 70);
    final stagePaint = Paint()..color = const Color(0xFF1E293B);
    final stageBorder = Paint()
      ..color = const Color(0xFF475569)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final rrect = RRect.fromRectAndRadius(stageRect, const Radius.circular(8));
    canvas.drawRRect(rrect, stagePaint);
    canvas.drawRRect(rrect, stageBorder);

    final tp = TextPainter(
      text: const TextSpan(
        text: 'STAGE',
        style: TextStyle(color: Colors.white60, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 3),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(stageRect.center.dx - tp.width / 2, stageRect.center.dy - tp.height / 2));

    const tierColors = {
      SeatTier.platinum: Color(0xFF818CF8),
      SeatTier.gold: Color(0xFFFBBF24),
      SeatTier.silver: Color(0xFF94A3B8),
      SeatTier.bronze: Color(0xFFF87171),
    };

    final soldPaint = Paint()..color = const Color(0xFF334155);
    final blockedPaint = Paint()..color = const Color(0xFF0F172A);
    final selectedPaint = Paint()..color = const Color(0xFF10B981);

    for (final seat in seats) {
      final center = Offset(seat.x, seat.y);
      if (selectedIds.contains(seat.id)) {
        canvas.drawCircle(center, 6.5, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.5);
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
            canvas.drawCircle(center, 4.0, Paint()..color = tierColors[seat.tier] ?? Colors.grey);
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