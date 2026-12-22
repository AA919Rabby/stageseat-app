# StageSeat - Technical Notes

### 1. Rendering Architecture
- Uses a unified `CustomPainter` inside Flutter's native `InteractiveViewer`.
- Avoids creating ~2,900 `Widget` objects in the element tree, maintaining steady 60 fps during zoom and pan operations.
- Alternative rejected: Individual `Positioned` widgets per seat; profiling showed high frame drop (< 30 fps) and excessive garbage collection pauses.

### 2. Concurrency & Conflict Strategy
- Real-time demand is modeled with a broadcast Stream in `VenueRepository` emitting randomized purchase events every 2–4 seconds.
- When an active selection collides with an external purchase, `BookingBloc` instantly removes the seat, triggers haptic feedback, and proposes the nearest adjacent seat in the same price tier.

### 3. Signature Feature
- Smart contiguous seat grouping ("Find 2 Together"): scans row arrays for adjacent available pairs closest to center stage and automatically glides the camera directly to them.