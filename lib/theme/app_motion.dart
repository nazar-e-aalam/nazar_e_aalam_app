// ignore_for_file: deprecated_member_use
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Single source of truth for motion across the app.
///
/// Rules the whole UI follows:
///  * Things that respond to a finger are fast (≤ 160 ms).
///  * Things that enter the screen decelerate (emphasized curve), 260–420 ms.
///  * Lists reveal with a short, capped stagger – never a long cascade.
///  * Everything collapses to "instant" when the OS asks for reduced motion.
class AppMotion {
  AppMotion._();

  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration page = Duration(milliseconds: 280);
  static const Duration stagger = Duration(milliseconds: 34);

  /// Default ease for most UI state changes.
  static const Curve standard = Curves.easeOutCubic;

  /// Strong deceleration – used for entrances and page transitions.
  static const Curve emphasized = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Gentle overshoot – only for small, playful things (selection pops).
  static const Curve spring = Curves.easeOutBack;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  /// Page transitions used by plain `Navigator.push(MaterialPageRoute…)`.
  ///
  /// Only Android (and the desktop platforms that default to the same
  /// material transition) are replaced. iOS/macOS keep whatever the framework
  /// ships so the native swipe-back gesture still works – inheriting them from
  /// the default theme also keeps this file independent of where Flutter
  /// currently exports the Cupertino builder from.
  static final PageTransitionsTheme pageTransitions = PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      ...const PageTransitionsTheme().builders,
      TargetPlatform.android: const AppPageTransitionsBuilder(),
      TargetPlatform.windows: const AppPageTransitionsBuilder(),
      TargetPlatform.linux: const AppPageTransitionsBuilder(),
    },
  );
}

Widget _appTransition(
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final enter = CurvedAnimation(
    parent: animation,
    curve: AppMotion.emphasized,
    reverseCurve: Curves.easeInCubic,
  );
  final exit = CurvedAnimation(
    parent: secondaryAnimation,
    curve: AppMotion.emphasized,
    reverseCurve: Curves.easeInCubic,
  );

  // Incoming page: fades up while sliding in a few percent from the right.
  // Outgoing page (when something is pushed on top): drifts left a touch.
  return SlideTransition(
    position: Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.04, 0),
    ).animate(exit),
    child: FadeTransition(
      // Solid within the first third, so the new page never looks washed out.
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.35),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.07, 0),
          end: Offset.zero,
        ).animate(enter),
        child: RepaintBoundary(child: child),
      ),
    ),
  );
}

class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _appTransition(animation, secondaryAnimation, child);
}

/// Same transition for GetX named routes (`GetPage.customTransition`).
class AppRouteTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _appTransition(animation, secondaryAnimation, child);
}

/// Wraps any tappable surface with a tactile press: it settles to
/// [pressedScale] on touch-down and springs back on release.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final bool haptic;
  final HitTestBehavior behavior;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.97,
    this.haptic = false,
    this.behavior = HitTestBehavior.opaque,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    final reduced = AppMotion.reduced(context);
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTapCancel: enabled ? () => _set(false) : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _down && !reduced ? widget.pressedScale : 1,
        duration: _down ? AppMotion.instant : AppMotion.base,
        curve: _down ? Curves.easeOut : AppMotion.spring,
        child: widget.child,
      ),
    );
  }
}

/// Bouncy, glow-free scrolling on every platform.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: RangeMaintainingScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Content that has not fully reached the screen yet is blurred, dimmed and a
/// little smaller, and sharpens as it scrolls in (and softens again as it
/// leaves). Paint-only: nothing rebuilds, and only the cards sitting on an edge
/// cost anything.
class ScrollReveal extends StatelessWidget {
  final Widget child;
  const ScrollReveal({super.key, required this.child});

  /// The nearest vertical scrollable that really scrolls.
  static ScrollableState? _scroller(BuildContext context) {
    var state = Scrollable.maybeOf(context);
    while (state != null &&
        (state.widget.physics is NeverScrollableScrollPhysics ||
            axisDirectionToAxis(state.axisDirection) != Axis.vertical)) {
      state = Scrollable.maybeOf(state.context);
    }
    return state;
  }

  @override
  Widget build(BuildContext context) {
    final scroller = _scroller(context);
    final off =
        scroller == null ||
        AppMotion.reduced(context) ||
        // No effect while typing, so a focused field is never blurred.
        (MediaQuery.maybeViewInsetsOf(context)?.bottom ?? 0) > 0;
    return _EdgeFocus(
      scroller: off ? null : scroller,
      child: RepaintBoundary(child: child),
    );
  }
}

class _EdgeFocus extends SingleChildRenderObjectWidget {
  final ScrollableState? scroller;
  const _EdgeFocus({required this.scroller, required super.child});

  @override
  _RenderEdgeFocus createRenderObject(BuildContext context) =>
      _RenderEdgeFocus(scroller);

  @override
  void updateRenderObject(BuildContext context, _RenderEdgeFocus renderObject) {
    renderObject.scroller = scroller;
  }
}

class _RenderEdgeFocus extends RenderProxyBox {
  _RenderEdgeFocus(this._scroller);

  ScrollableState? _scroller;
  ScrollPosition? _position;

  final _transform = LayerHandle<TransformLayer>();
  final _opacity = LayerHandle<OpacityLayer>();
  final _blur = LayerHandle<ImageFilterLayer>();

  set scroller(ScrollableState? value) {
    _scroller = value;
    if (attached) _listen();
    markNeedsPaint();
  }

  void _listen() {
    final next = _scroller?.position;
    if (identical(next, _position)) return;
    _position?.removeListener(markNeedsPaint);
    _position = next;
    _position?.addListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen();
  }

  @override
  void detach() {
    _position?.removeListener(markNeedsPaint);
    _position = null;
    super.detach();
  }

  @override
  void dispose() {
    _transform.layer = null;
    _opacity.layer = null;
    _blur.layer = null;
    super.dispose();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  /// 0 is fully in view, 1 is not reached yet.
  double _amount() {
    final scroller = _scroller;
    final position = _position;
    if (scroller == null || position == null || !scroller.mounted) return 0;
    if (!position.hasPixels || !position.hasContentDimensions) return 0;
    final viewport = scroller.context.findRenderObject();
    if (viewport is! RenderBox || !viewport.hasSize) return 0;

    final top = localToGlobal(Offset.zero, ancestor: viewport).dy;
    final height = viewport.size.height;
    final band = math.min(150.0, height * 0.22);
    if (band <= 0 || size.height <= 0) return 0;
    final needed = math.min(band, size.height);

    // Each edge only counts while there is still something to scroll to, so
    // the first and last cards of a page are always sharp.
    double edge(double visible, double remaining) =>
        (1 - visible / needed).clamp(0.0, 1.0) *
        (remaining / band).clamp(0.0, 1.0);

    return math.max(
      edge(height - top, position.extentAfter),
      edge(top + size.height, position.extentBefore),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    final amount = _amount();
    if (amount < 0.03) {
      _transform.layer = null;
      _opacity.layer = null;
      _blur.layer = null;
      super.paint(context, offset);
      return;
    }

    final scale = 1 - 0.07 * amount;
    final center = size.center(Offset.zero);
    final matrix = Matrix4.identity()
      ..translate(center.dx, center.dy)
      ..scale(scale, scale, 1)
      ..translate(-center.dx, -center.dy);
    // Stepped, so the filter is not rebuilt for every pixel. Very tall
    // blocks are only dimmed: blurring them is too heavy for slow phones.
    final sigma = size.height > 420 ? 0.0 : (amount * 4).ceil() * 1.6;

    void content(PaintingContext context, Offset offset) {
      if (sigma <= 0) {
        _blur.layer = null;
        super.paint(context, offset);
        return;
      }
      final layer = _blur.layer ??= ImageFilterLayer();
      layer.imageFilter = ui.ImageFilter.blur(
        sigmaX: sigma,
        sigmaY: sigma,
        tileMode: TileMode.decal,
      );
      context.pushLayer(layer, super.paint, offset);
    }

    void faded(PaintingContext context, Offset offset) {
      _opacity.layer = context.pushOpacity(
        offset,
        (255 * (1 - 0.6 * amount)).round(),
        content,
        oldLayer: _opacity.layer,
      );
    }

    _transform.layer = context.pushTransform(
      needsCompositing,
      offset,
      matrix,
      faded,
      oldLayer: _transform.layer,
    );
  }
}

/// Marks when a screen or list first appeared. Rows built after the entrance
/// window (for example while scrolling back) show instantly, so scrolling
/// stays smooth on slow phones.
class RevealScope extends StatefulWidget {
  final Widget child;
  const RevealScope({super.key, required this.child});

  @override
  State<RevealScope> createState() => _RevealScopeState();
}

class _RevealScopeState extends State<RevealScope> {
  final Stopwatch _clock = Stopwatch()..start();

  @override
  Widget build(BuildContext context) =>
      _RevealClock(clock: _clock, child: widget.child);
}

class _RevealClock extends InheritedWidget {
  final Stopwatch clock;
  const _RevealClock({required this.clock, required super.child});

  @override
  bool updateShouldNotify(_RevealClock oldWidget) => false;
}

/// Rise entrance. Give list rows their [index] and they cascade with a
/// short, capped delay. Runs on a single controller (no timers) and only moves
/// opacity and position, which is cheap to draw.
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration? delay;
  final double dy;
  final bool enabled;

  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.delay,
    this.dy = 14,
    this.enabled = true,
  });

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  static const Duration _enter = Duration(milliseconds: 300);
  late final AnimationController _c;
  late final Animation<double> _a;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final delay =
        widget.delay ?? AppMotion.stagger * math.min(widget.index, 8);
    final total = delay + _enter;
    _c = AnimationController(vsync: this, duration: total);
    _a = CurvedAnimation(
      parent: _c,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: AppMotion.emphasized,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final scope = context.getInheritedWidgetOfExactType<_RevealClock>();
    final late = scope != null && scope.clock.elapsedMilliseconds > 500;
    if (!widget.enabled || late || AppMotion.reduced(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // Position only: a card is never faded in, so no empty or washed-out
  // boxes show while a screen opens.
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      child: RepaintBoundary(child: widget.child),
      builder: (context, child) => Transform.translate(
        offset: Offset(0, widget.dy * (1 - _a.value)),
        child: child,
      ),
    );
  }
}

/// Soft breathing placeholder used for skeletons.
class Pulse extends StatefulWidget {
  final Widget child;
  const Pulse({super.key, required this.child});

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(
        begin: 0.45,
        end: 1,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}
