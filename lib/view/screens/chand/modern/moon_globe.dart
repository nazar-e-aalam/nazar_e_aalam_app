// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// A turning 3D moon lit for the given Hijri day, with a small star in orbit.
/// Drag sideways to spin it.
class MoonGlobe extends StatefulWidget {
  final int hijriDay;
  final double size;
  const MoonGlobe({super.key, required this.hijriDay, this.size = 230});

  @override
  State<MoonGlobe> createState() => _MoonGlobeState();
}

class _MoonGlobeState extends State<MoonGlobe> with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );
  late final AnimationController _drag = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _enter.value = 1;
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _drag.dispose();
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (d) =>
          _drag.value += d.delta.dx / (widget.size * 0.35),
      onHorizontalDragEnd: (d) {
        final velocity =
            d.velocity.pixelsPerSecond.dx / (widget.size * 0.35);
        _drag.animateWith(
          FrictionSimulation(0.2, _drag.value, velocity),
        );
      },
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _MoonPainter(
            day: widget.hijriDay,
            spin: _spin,
            drag: _drag,
            enter: _enter,
          ),
        ),
      ),
    );
  }
}

class _MoonPainter extends CustomPainter {
  final int day;
  final Animation<double> spin;
  final Animation<double> drag;
  final Animation<double> enter;

  _MoonPainter({
    required this.day,
    required this.spin,
    required this.drag,
    required this.enter,
  }) : super(repaint: Listenable.merge([spin, drag, enter]));

  // Longitude, latitude (radians) and radius (fraction of the moon).
  static const _craters = [
    (0.0, 0.25, 0.22),
    (0.7, -0.35, 0.15),
    (1.3, 0.55, 0.11),
    (1.9, -0.05, 0.19),
    (2.5, -0.6, 0.12),
    (3.0, 0.35, 0.17),
    (3.6, -0.2, 0.09),
    (4.1, 0.7, 0.10),
    (4.6, -0.45, 0.20),
    (5.2, 0.1, 0.13),
    (5.8, -0.7, 0.08),
    (0.4, 0.8, 0.07),
    (0.9, 0.15, 0.06),
    (5.5, 0.45, 0.09),
  ];

  void _craterLayer(Canvas canvas, double r, double turn, Color color) {
    final paint = Paint()..color = color;
    for (final (lon, lat, size) in _craters) {
      final a = lon + turn;
      final depth = math.cos(a);
      if (depth <= 0.05) continue;
      final centre = Offset(
        r * math.cos(lat) * math.sin(a),
        -r * math.sin(lat),
      );
      // Narrower towards the rim, which is what makes it look round.
      canvas.drawOval(
        Rect.fromCenter(
          center: centre,
          width: 2 * size * r * depth,
          height: 2 * size * r,
        ),
        paint,
      );
    }
  }

  /// The sunlit part for a phase from 0 (new) to 1 (the next new moon).
  Path _lit(double r, double phase) {
    final waxing = phase <= 0.5;
    final k = math.cos(2 * math.pi * phase);
    final side = waxing ? 1.0 : -1.0;
    const steps = 36;
    final path = Path()..moveTo(0, -r);
    for (var i = 1; i <= steps; i++) {
      final a = -math.pi / 2 + math.pi * i / steps;
      path.lineTo(side * r * math.cos(a), r * math.sin(a));
    }
    for (var i = steps - 1; i >= 0; i--) {
      final a = -math.pi / 2 + math.pi * i / steps;
      path.lineTo(side * k * r * math.cos(a), r * math.sin(a));
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOutCubic.transform(enter.value);
    final r = size.width * 0.34 * (0.6 + 0.4 * t);
    final turn = spin.value * 2 * math.pi + drag.value + (1 - t) * 5;
    final orbit = spin.value * 2 * math.pi * 3 + drag.value;
    final ring = Rect.fromCenter(
      center: Offset.zero,
      width: size.width * 0.96,
      height: size.width * 0.28,
    );

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);

    void star() {
      final at = Offset(
        ring.width / 2 * math.cos(orbit),
        ring.height / 2 * math.sin(orbit),
      );
      final turned = Offset(
        at.dx * math.cos(-0.3) - at.dy * math.sin(-0.3),
        at.dx * math.sin(-0.3) + at.dy * math.cos(-0.3),
      );
      final s = 4.5 + 2 * math.sin(orbit);
      canvas.drawCircle(
        turned,
        s * 2.2,
        Paint()..color = const Color(0x33FFE7A8),
      );
      canvas.drawCircle(turned, s, Paint()..color = const Color(0xFFFFE7A8));
    }

    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.35 * t);
    void arc(double from) {
      canvas.save();
      canvas.rotate(-0.3);
      canvas.drawArc(ring, from, math.pi, false, orbitPaint);
      canvas.restore();
    }

    // Back half of the orbit, then the moon, then the front half.
    arc(math.pi);
    if (math.sin(orbit) < 0) star();

    final disc = Rect.fromCircle(center: Offset.zero, radius: r);
    canvas.drawCircle(
      Offset.zero,
      r * 1.45,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE7A8).withValues(alpha: 0.35 * t),
            const Color(0x00FFE7A8),
          ],
          stops: const [0.6, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 1.45)),
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(disc));
    canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFF3B3350));
    _craterLayer(canvas, r, turn, const Color(0x22FFFFFF));
    // Day 1 is a thin crescent, the middle of the month is full.
    final phase = (day.clamp(1, 30) / 29.53).clamp(0.0, 1.0);
    canvas.clipPath(_lit(r, phase));
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.35),
          colors: [Color(0xFFFFFBE8), Color(0xFFF2D58F), Color(0xFFC99A55)],
          stops: [0, 0.65, 1],
        ).createShader(disc),
    );
    _craterLayer(canvas, r, turn, const Color(0x40885A2B));
    canvas.restore();

    arc(0);
    if (math.sin(orbit) >= 0) star();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoonPainter old) => old.day != day;
}
