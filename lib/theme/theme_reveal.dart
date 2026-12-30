// ignore_for_file: deprecated_member_use
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Animated light/dark switch: a picture of the old theme stays on top while a
/// circle grows from the button and uncovers the new theme, rimmed with a soft
/// glow and a turning sun or moon.
class ThemeReveal extends StatefulWidget {
  final Widget child;
  const ThemeReveal({super.key, required this.child});

  static _ThemeRevealState? _current;

  /// Runs [toggle] with the reveal starting at [origin] (global position).
  /// Falls back to a plain switch when a picture cannot be taken.
  static void run({
    required Offset origin,
    required bool toDark,
    required VoidCallback toggle,
  }) {
    final state = _current;
    if (state == null) {
      toggle();
    } else {
      state._run(origin, toDark, toggle);
    }
  }

  @override
  State<ThemeReveal> createState() => _ThemeRevealState();
}

class _ThemeRevealState extends State<ThemeReveal>
    with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Curves.easeInOutCubic,
  );

  ui.Image? _old;
  Offset _origin = Offset.zero;
  bool _toDark = false;

  @override
  void initState() {
    super.initState();
    ThemeReveal._current = this;
  }

  @override
  void dispose() {
    if (ThemeReveal._current == this) ThemeReveal._current = null;
    _c.dispose();
    _old?.dispose();
    super.dispose();
  }

  void _run(Offset origin, bool toDark, VoidCallback toggle) {
    if (_old != null) return;
    ui.Image? picture;
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final object = _boundary.currentContext?.findRenderObject();
    if (!reduced && object is RenderRepaintBoundary) {
      try {
        // Capped resolution keeps this instant on slow phones.
        picture = object.toImageSync(
          pixelRatio: math.min(View.of(context).devicePixelRatio, 2),
        );
      } catch (e) {
        debugPrint('Theme reveal skipped: $e');
      }
    }
    if (picture == null) {
      toggle();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _old = picture;
      _origin = (object as RenderBox).globalToLocal(origin);
      _toDark = toDark;
    });
    toggle();
    _c.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      final done = _old;
      setState(() => _old = null);
      WidgetsBinding.instance.addPostFrameCallback((_) => done?.dispose());
    });
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    return Directionality(
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(key: _boundary, child: widget.child),
          if (old != null)
            // Swallows touches until the switch has finished.
            AbsorbPointer(
              child: CustomPaint(
                painter: _RevealPainter(
                  image: old,
                  animation: _a,
                  origin: _origin,
                  toDark: _toDark,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RevealPainter extends CustomPainter {
  final ui.Image image;
  final Animation<double> animation;
  final Offset origin;
  final bool toDark;

  _RevealPainter({
    required this.image,
    required this.animation,
    required this.origin,
    required this.toDark,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final far = Offset(
      math.max(origin.dx, size.width - origin.dx),
      math.max(origin.dy, size.height - origin.dy),
    ).distance;
    final radius = far * t;

    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addOval(Rect.fromCircle(center: origin, radius: radius)),
    );
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
    canvas.restore();

    final glow = toDark ? const Color(0xFF9DB4FF) : const Color(0xFFFFB347);
    final fade = 1 - t;
    // Three soft rings are far cheaper than a blur.
    for (final ring in const [(26.0, 0.12), (12.0, 0.25), (3.0, 0.8)]) {
      canvas.drawCircle(
        origin,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring.$1
          ..color = glow.withValues(alpha: ring.$2 * fade),
      );
    }

    // The new sky's sun or moon pops up at the button and turns away.
    final pop = math.sin(math.pi * t);
    if (pop <= 0) return;
    final icon = toDark ? Icons.nightlight_round : Icons.wb_sunny_rounded;
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          fontSize: 30 + 34 * pop,
          color: glow.withValues(alpha: pop.clamp(0.0, 1.0)),
        ),
      ),
    )..layout();
    final centre = Offset(
      origin.dx.clamp(40.0, math.max(40.0, size.width - 40)),
      origin.dy + 56 * t,
    );
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate((toDark ? -1 : 1) * math.pi * (1 - t));
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
    painter.dispose();
  }

  @override
  bool shouldRepaint(_RevealPainter old) =>
      old.image != image || old.origin != origin;
}
