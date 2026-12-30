// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/home_layout_controller.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/theme/app_motion.dart';
import 'package:nazar_e_alam/theme/modern_light_theme.dart';
import 'package:nazar_e_alam/util/dimensions.dart';
import 'package:nazar_e_alam/util/styles.dart';
import 'package:nazar_e_alam/view/base/custom_app_bar.dart';

export 'package:nazar_e_alam/theme/app_motion.dart'
    show AppMotion, Pressable, Reveal, RevealScope, ScrollReveal;

/// Shared UI kit used by every screen in both layouts. Classic and modern share
/// the structure and motion; they differ only in corner radius and depth.

class ModernStyle {
  ModernStyle._();

  static bool get classic =>
      Get.isRegistered<HomeLayoutController>() &&
      Get.find<HomeLayoutController>().currentLayout.value ==
          HomeLayoutController.classic;

  static double get radius => classic ? 14 : 20;

  static BorderRadius get borderRadius => BorderRadius.circular(radius);

  static List<BoxShadow> shadow(bool dark) => [
    BoxShadow(
      color: Colors.black.withValues(
        alpha: dark ? 0.24 : (classic ? 0.04 : 0.06),
      ),
      blurRadius: classic ? 6 : 12,
      offset: Offset(0, classic ? 2 : 5),
    ),
  ];

  /// Padding for a scrolling screen. Includes the floating navigation bar
  /// when the screen sits behind it.
  static EdgeInsets page(BuildContext context, {double top = 16}) =>
      EdgeInsets.fromLTRB(
        16,
        top,
        16,
        24 + MediaQuery.paddingOf(context).bottom,
      );
}

/// Picks a string for the current app language: en, hi, gu, ur, ar, sw.
String modernText(List<String> values) {
  final index = switch (Get.locale?.languageCode) {
    'hi' || 'hin' => 1,
    'gu' || 'guj' => 2,
    'ur' => 3,
    'ar' || 'ara' => 4,
    'sw' => 5,
    _ => 0,
  };
  return values[index < values.length ? index : 0];
}

/// Standard screen: shared app bar plus a body that animates in once.
class ModernScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final bool back;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final Widget? bottomBar;

  const ModernScaffold({
    super.key,
    required this.title,
    required this.body,
    this.back = true,
    this.onBack,
    this.actions,
    this.bottomBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: title,
        isBackButtonExist: back,
        onBackPressed: onBack,
        actions: actions,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: RevealScope(child: body),
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}

/// The golden page frame. Tall cards get the double line with corner
/// flowers; short rows get a single fine line so nothing is crowded.
class OrnateFrame extends CustomPainter {
  final Color color;
  final double radius;
  const OrnateFrame(this.color, this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    void ring(double inset) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(inset),
        Radius.circular((radius - inset).clamp(4, radius)),
      ),
      line,
    );
    ring(4);
    if (size.height < 150 || size.width < 220) return;
    ring(7.5);
    const at = 13.0;
    for (final centre in [
      const Offset(at, at),
      Offset(size.width - at, at),
      Offset(at, size.height - at),
      Offset(size.width - at, size.height - at),
    ]) {
      canvas.save();
      canvas.translate(centre.dx, centre.dy);
      for (var i = 0; i < 4; i++) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 3.6, height: 12),
          line,
        );
        canvas.rotate(0.7853981633974483);
      }
      canvas.drawCircle(Offset.zero, 2, line);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(OrnateFrame old) =>
      old.color != color || old.radius != radius;
}

/// The one card surface of the app.
class ModernCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final bool highlighted;

  /// Whether the card softens at the scroll edges.
  final bool focus;

  /// The golden frame, for reading and name pages only.
  final bool framed;

  const ModernCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.highlighted = false,
    this.focus = true,
    this.framed = false,
  });

  @override
  Widget build(BuildContext context) =>
      focus ? ScrollReveal(child: _surface(context)) : _surface(context);

  Widget _surface(BuildContext context) {
    final p = AppPalette.of(context);
    final surface = Container(
      decoration: BoxDecoration(
        color: highlighted
            ? Color.alphaBlend(p.accentSoft, p.surface)
            : p.surface,
        borderRadius: ModernStyle.borderRadius,
        border: Border.all(
          color: highlighted ? p.accent.withValues(alpha: 0.35) : p.line,
        ),
        boxShadow: ModernStyle.shadow(p.dark),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(padding: padding, child: child),
      ),
    );
    final card = framed
        ? CustomPaint(
            foregroundPainter: OrnateFrame(
              p.accent.withValues(alpha: .35),
              ModernStyle.radius,
            ),
            child: surface,
          )
        : surface;
    return Padding(
      padding: margin,
      child: onTap == null
          ? card
          : Pressable(onTap: onTap, pressedScale: 0.975, child: card),
    );
  }
}

/// Soft tinted square holding an icon, svg or short label.
class ModernIconBadge extends StatelessWidget {
  final IconData? icon;
  final String? svg;
  final String? label;
  final double size;
  final bool filled;
  final Color? color;

  const ModernIconBadge({
    super.key,
    this.icon,
    this.svg,
    this.label,
    this.size = 44,
    this.filled = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final tint = color ?? p.accent;
    final fg = filled ? Colors.white : tint;
    final Widget content;
    if (svg != null) {
      content = SvgPicture.asset(
        svg!,
        width: size * 0.55,
        height: size * 0.55,
        colorFilter: ColorFilter.mode(fg, BlendMode.srcIn),
      );
    } else if (icon != null) {
      content = Icon(icon, size: size * 0.52, color: fg);
    } else {
      content = FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            label ?? '',
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: size * 0.34,
            ),
          ),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? tint : null,
        gradient: filled
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tint.withValues(alpha: p.dark ? 0.26 : 0.18),
                  tint.withValues(alpha: p.dark ? 0.12 : 0.07),
                ],
              ),
        border: filled
            ? null
            : Border.all(color: tint.withValues(alpha: 0.22)),
        borderRadius: BorderRadius.circular(
          ModernStyle.classic ? size * 0.28 : size * 0.34,
        ),
      ),
      child: content,
    );
  }
}

/// Icon + title + optional subtitle row, used for menus and settings.
class ModernTile extends StatelessWidget {
  final IconData? icon;
  final String? svg;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? color;

  const ModernTile({
    super.key,
    this.icon,
    this.svg,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              if (icon != null || svg != null) ...[
                ModernIconBadge(icon: icon, svg: svg, size: 40, color: color),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppType.title(p).copyWith(fontSize: 15),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(subtitle!, style: AppType.muted(p)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  Icon(Icons.chevron_right_rounded, color: p.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card that stacks tiles with hairline dividers.
class ModernTileGroup extends StatelessWidget {
  final List<Widget> children;
  const ModernTileGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: ModernStyle.borderRadius,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Settings section that opens to show its controls.
class ModernExpandCard extends StatelessWidget {
  final IconData? icon;
  final String? svg;
  final String title;
  final List<Widget> children;

  const ModernExpandCard({
    super.key,
    this.icon,
    this.svg,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ModernCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: ModernStyle.borderRadius,
        child: Material(
          type: MaterialType.transparency,
          child: ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            expansionAnimationStyle: const AnimationStyle(
              duration: AppMotion.base,
              curve: AppMotion.standard,
            ),
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            leading: ModernIconBadge(icon: icon, svg: svg, size: 40),
            title: Text(title, style: AppType.title(p).copyWith(fontSize: 15)),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Gradient header card at the top of a screen.
class ModernHero extends StatelessWidget {
  final IconData? icon;
  final String? svg;
  final String title;
  final String? subtitle;
  final Widget? child;

  const ModernHero({
    super.key,
    this.icon,
    this.svg,
    required this.title,
    this.subtitle,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Reveal(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: p.dark
                ? const [Color(0xFF4A2A12), Color(0xFF2B1D13)]
                : [p.accent, p.accentDeep],
          ),
          borderRadius: BorderRadius.circular(ModernStyle.radius + 4),
          boxShadow: ModernStyle.shadow(p.dark),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null || svg != null) ...[
              ModernIconBadge(
                icon: icon,
                svg: svg,
                size: 46,
                color: Colors.white,
              ),
              const SizedBox(height: 14),
            ],
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.45,
                ),
              ),
            ],
            if (child != null) ...[const SizedBox(height: 14), child!],
          ],
        ),
      ),
    );
  }
}

class ModernSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  const ModernSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
      ),
    );
  }
}

class ModernLoader extends StatelessWidget {
  const ModernLoader({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Reveal(
        child: SizedBox(
          width: 34,
          height: 34,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
    ),
  );
}

class ModernErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ModernErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) => ModernEmptyState(
    icon: Icons.cloud_off_rounded,
    title: message,
    action: ModernSecondaryButton(
      text: modernText(const [
        'Retry',
        'फिर कोशिश करें',
        'ફરી પ્રયાસ કરો',
        'دوبارہ کوشش کریں',
        'إعادة المحاولة',
        'Jaribu tena',
      ]),
      icon: Icons.refresh_rounded,
      onPressed: onRetry,
    ),
  );
}

/// Reading card for Arabic, translation, references and notes.
class ModernTextBlock extends StatelessWidget {
  final String? label;
  final String text;
  final bool arabic;
  final bool rtl;
  final bool highlighted;
  final double? fontSize;
  final String? fontFamily;
  final bool copy;
  final Widget? trailing;
  final Widget? footer;

  const ModernTextBlock({
    super.key,
    this.label,
    required this.text,
    this.arabic = false,
    this.rtl = false,
    this.highlighted = false,
    this.fontSize,
    this.fontFamily,
    this.copy = false,
    this.trailing,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final right = rtl || arabic;
    final hasHeader =
        (label != null && label!.isNotEmpty) || copy || trailing != null;
    return ModernCard(
      framed: true,
      highlighted: highlighted || arabic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasHeader) ...[
            Row(
              children: [
                Expanded(
                  child: Text(label ?? '', style: AppType.eyebrow(p)),
                ),
                if (copy)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.copy_rounded, size: 18, color: p.inkFaint),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: text));
                      HapticFeedback.selectionClick();
                    },
                  ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 8),
          ],
          SelectableText(
            text,
            textDirection: right ? TextDirection.rtl : TextDirection.ltr,
            textAlign: arabic ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              color: p.ink,
              fontSize: fontSize ?? (arabic ? 27 : 16),
              height: arabic ? 2.0 : 1.7,
              fontFamily: fontFamily,
            ),
          ),
          if (footer != null) ...[const SizedBox(height: 12), footer!],
        ],
      ),
    );
  }
}

/// Large tap-to-count tasbih ring. [target] 0 means no limit.
class ModernCounter extends StatelessWidget {
  final int count;
  final int target;
  final String label;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onReset;
  final ValueChanged<int>? onTarget;

  const ModernCounter({
    super.key,
    required this.count,
    required this.label,
    required this.onIncrement,
    this.target = 33,
    this.onDecrement,
    this.onReset,
    this.onTarget,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final remainder = target > 0 ? count % target : 0;
    final progress = target == 0
        ? 0.0
        : count > 0 && remainder == 0
        ? 1.0
        : remainder / target;
    return ModernCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: AppType.title(p))),
              if (onReset != null)
                IconButton(
                  onPressed: onReset,
                  icon: const Icon(Icons.restart_alt_rounded),
                ),
            ],
          ),
          if (onTarget != null)
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final n in const [33, 99, 100, 0])
                  ChoiceChip(
                    label: Text(n == 0 ? '∞' : '$n'),
                    selected: target == n,
                    onSelected: (_) => onTarget!(n),
                  ),
              ],
            ),
          const SizedBox(height: 18),
          Semantics(
            button: true,
            label: '$label: $count',
            child: Pressable(
              onTap: onIncrement,
              pressedScale: 0.93,
              child: RepaintBoundary(
                child: SizedBox(
                  width: 216,
                  height: 216,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: progress),
                          duration: AppMotion.base,
                          curve: AppMotion.standard,
                          builder: (context, value, _) =>
                              CircularProgressIndicator(
                                value: value,
                                strokeWidth: 8,
                                strokeCap: StrokeCap.round,
                                backgroundColor: p.accentSoft,
                              ),
                        ),
                      ),
                      Container(
                        width: 186,
                        height: 186,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.accentSoft,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedSwitcher(
                              duration: AppMotion.fast,
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.75,
                                      end: 1,
                                    ).animate(animation),
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  ),
                              child: Text(
                                '$count',
                                key: ValueKey<int>(count),
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 52,
                                  fontWeight: FontWeight.w800,
                                  color: p.accent,
                                ),
                              ),
                            ),
                            Text(
                              target == 0 ? '∞' : '/ $target',
                              style: AppType.muted(p),
                            ),
                            const SizedBox(height: 6),
                            Icon(Icons.touch_app_outlined, color: p.accent),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (target > 0)
            Text('↻ ${count ~/ target}', style: AppType.title(p)),
          if (onDecrement != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: count == 0 ? null : onDecrement,
                    child: const Icon(Icons.undo_rounded),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: onIncrement,
                    child: const Icon(Icons.add_rounded),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Segmented tab bar used under an app bar.
class ModernTabBar extends StatelessWidget {
  final TabController controller;
  final List<Widget> tabs;
  const ModernTabBar({
    super.key,
    required this.controller,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.accentSoft,
        borderRadius: ModernStyle.borderRadius,
      ),
      child: TabBar(
        controller: controller,
        dividerColor: Colors.transparent,
        dividerHeight: 0,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: p.accent,
          borderRadius: BorderRadius.circular(ModernStyle.radius - 4),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: p.accent,
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        tabs: tabs,
      ),
    );
  }
}

/// Previous / next bar pinned under a reader.
class ModernPagerBar extends StatelessWidget {
  final String previousLabel;
  final String nextLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const ModernPagerBar({
    super.key,
    required this.previousLabel,
    required this.nextLabel,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left_rounded),
                  label: Text(
                    previousLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: Text(
                    nextLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> showModernConfirm(
  BuildContext context, {
  required String title,
  String? message,
  required String confirm,
  required String cancel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Screen body wrapper kept for existing screens. It used to blur everything
/// behind it, which dropped frames on low-end phones, so it now only hosts the
/// entrance scope.
class ModernGlassPanel extends StatelessWidget {
  final Widget child;
  final Color? color;
  final BorderRadius? borderRadius;
  const ModernGlassPanel({
    super.key,
    required this.child,
    this.color,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) => RevealScope(child: child);
}

/// Section header with a saffron gradient underline and accent chip.
class ModernSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color accentColor;
  final String? trailing;
  final EdgeInsetsGeometry padding;
  const ModernSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.accentColor = AppColorModern.primaryColor,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(
      Dimensions.PADDING_SIZE_DEFAULT,
      Dimensions.PADDING_SIZE_DEFAULT,
      Dimensions.PADDING_SIZE_DEFAULT,
      8,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentColor, accentColor.withValues(alpha: 0.5)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title.tr,
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.FONT_SIZE_LARGE,
                    color: dark ? Colors.white : AppColorModern.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!.tr,
              style: robotoRegular.copyWith(
                fontSize: Dimensions.FONT_SIZE_SMALL,
                color: dark
                    ? const Color(0xFFB0A698)
                    : AppColorModern.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// List row for hadith / dua / dhikr / surah / names.
/// Badge, title, optional subtitle, pill, Arabic text and chevron.
class ModernListItem extends StatelessWidget {
  final int index;
  final String title;
  final String? subtitle;
  final String? trailing;
  final Color? accentColor;
  final VoidCallback onTap;
  final Widget? leading;
  final bool isFirst;
  final bool isLast;
  final String? arabic;
  final TextStyle? arabicStyle;
  final Widget? trailingWidget;
  final EdgeInsetsGeometry margin;
  final bool framed;
  const ModernListItem({
    this.framed = true,
    super.key,
    required this.index,
    required this.title,
    this.subtitle,
    this.trailing,
    this.accentColor,
    required this.onTap,
    this.leading,
    this.isFirst = false,
    this.isLast = false,
    this.arabic,
    this.arabicStyle,
    this.trailingWidget,
    this.margin = const EdgeInsets.symmetric(
      horizontal: Dimensions.PADDING_SIZE_DEFAULT,
      vertical: 6,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final accent = accentColor ?? p.accent;
    return ModernCard(
      framed: framed,
      onTap: onTap,
      margin: margin,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          leading ?? ModernIconBadge(label: '$index', color: accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.title(p).copyWith(fontSize: 15),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.muted(p).copyWith(fontSize: 12.5),
                  ),
                ],
                if (arabic != null && arabic!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      arabic!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style:
                          arabicStyle ??
                          TextStyle(color: p.ink, fontSize: 18, height: 1.6),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null && trailing!.isNotEmpty) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: p.dark ? 0.16 : 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  trailing!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(width: 6),
          trailingWidget ??
              Icon(Icons.chevron_right_rounded, size: 22, color: p.inkFaint),
        ],
      ),
    );
  }
}

/// Lazy list with a short staggered entrance for the first screenful.
class ModernAnimatedList extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final EdgeInsetsGeometry padding;
  final bool shrinkWrap;
  const ModernAnimatedList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding = const EdgeInsets.only(bottom: 100),
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    return RevealScope(
      child: ListView.builder(
        primary: false,
        shrinkWrap: shrinkWrap,
        padding: padding,
        itemCount: itemCount,
        itemBuilder: (context, index) => Reveal(
          index: index,
          enabled: index < 10,
          child: itemBuilder(context, index),
        ),
      ),
    );
  }
}

/// Primary call-to-action: saffron gradient, soft glow, tactile press.
/// Pass [loading] to swap the label for a spinner (taps are ignored).
class ModernPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool loading;
  const ModernPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Pressable(
      onTap: loading ? null : onPressed,
      haptic: true,
      pressedScale: 0.97,
      child: AnimatedContainer(
        duration: AppMotion.base,
        curve: AppMotion.standard,
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(primary, Colors.white, 0.16)!,
              primary,
              Color.lerp(primary, Colors.black, 0.16)!,
            ],
            stops: const [0, 0.55, 1],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: loading ? 0.14 : 0.32),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: AppMotion.fast,
            child: loading
                ? const SizedBox(
                    key: ValueKey('spin'),
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    key: const ValueKey('label'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 20, color: Colors.white),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: robotoBold.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            letterSpacing: 0.2,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Quiet secondary action: tinted fill with a hairline border.
class ModernSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;
  const ModernSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final fg = dark ? Colors.white : primary;
    return Pressable(
      onTap: onPressed,
      pressedScale: 0.97,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: dark ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: primary.withValues(alpha: dark ? 0.45 : 0.55),
            width: 1.2,
          ),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradient square badge placed beside a section title.
/// Matches the Modern Hadith header style: primary → white fade from right,
/// rounded square with a soft glow shadow. Pass [icon] or [number].
class ModernTitleBadge extends StatelessWidget {
  final IconData? icon;
  final int? number;
  final double size;
  final Color? startColor;
  final Color? endColor;
  const ModernTitleBadge({
    super.key,
    this.icon,
    this.number,
    this.size = 44,
    this.startColor,
    this.endColor,
  });

  @override
  Widget build(BuildContext context) => ModernIconBadge(
    icon: icon,
    label: number == null ? null : '$number',
    size: size,
  );
}

/// Gradient pill tag (e.g., "Sahih", "Madinah", "Surah").
class ModernTag extends StatelessWidget {
  final String label;
  final Color color;
  const ModernTag({
    super.key,
    required this.label,
    this.color = AppColorModern.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.6)]),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: robotoMedium.copyWith(
          fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Empty state: icon on a soft halo with content rising in behind it.
class ModernEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  const ModernEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Reveal(
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.accentSoft,
                ),
                child: Icon(icon, size: 44, color: p.accent),
              ),
            ),
            const SizedBox(height: 20),
            Reveal(
              index: 1,
              child: Text(
                title.tr,
                textAlign: TextAlign.center,
                style: AppType.title(p),
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Reveal(
                index: 2,
                child: Text(
                  subtitle!.tr,
                  textAlign: TextAlign.center,
                  style: AppType.muted(p),
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 22),
              Reveal(index: 3, child: action!),
            ],
          ],
        ),
      ),
    );
  }
}
