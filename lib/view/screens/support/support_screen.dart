// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/theme/app_motion.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:uuid/uuid.dart';

import '../../../data/support/crash_reporter.dart';
import '../../../data/support/support_service.dart';
import '../../base/custom_app_bar.dart';
import '../../base/custom_snackbar.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────────

bool _isClosed(dynamic item) => ['closed', 'resolved'].contains(item['status']);

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

DateTime? _parse(dynamic v) =>
    DateTime.tryParse(v?.toString() ?? '')?.toLocal();

String _two(int n) => n.toString().padLeft(2, '0');

String _clock(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

String _shortDate(DateTime d) {
  final now = DateTime.now();
  final base = '${d.day} ${_months[d.month - 1]}';
  return d.year == now.year ? base : '$base ${d.year}';
}

String _ago(dynamic v) {
  final d = _parse(v);
  if (d == null) return '';
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return _shortDate(d);
}

String _dayLabel(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return _shortDate(d);
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

class _Status {
  final String label;
  final Color color;
  final IconData icon;
  const _Status(this.label, this.color, this.icon);
}

_Status _statusOf(AppPalette p, dynamic raw) {
  final key = raw?.toString() ?? '';
  final label = _cap(key.replaceAll('_', ' '));
  switch (key) {
    case 'resolved':
      return _Status(label, p.success, Icons.check_circle_rounded);
    case 'closed':
      return _Status(label, p.inkFaint, Icons.lock_outline_rounded);
    case 'in_progress':
    case 'investigating':
      return _Status(label, p.info, Icons.autorenew_rounded);
    default:
      return _Status(
        label.isEmpty ? 'Open' : label,
        p.accent,
        Icons.chat_bubble_outline_rounded,
      );
  }
}

const _categories = <(String, String, IconData)>[
  ('bug', 'Bug report', Icons.bug_report_rounded),
  ('feature', 'Suggestion', Icons.lightbulb_rounded),
  ('content', 'Content correction', Icons.menu_book_rounded),
  ('other', 'Other', Icons.more_horiz_rounded),
];

String _categoryLabel(dynamic key) {
  for (final c in _categories) {
    if (c.$1 == key) return c.$2;
  }
  return '';
}

BoxDecoration _card(AppPalette p, {double radius = AppRadius.lg}) =>
    BoxDecoration(
      color: p.surface,
      borderRadius: BorderRadius.circular(radius),
      border: p.hairline,
      boxShadow: p.softShadow,
    );

InputDecoration _decor(AppPalette p, {String? hint, String? error}) {
  OutlineInputBorder outline(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    hintText: hint,
    errorText: error,
    counterText: '',
    filled: true,
    fillColor: p.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    hintStyle: TextStyle(color: p.inkFaint, fontWeight: FontWeight.w500),
    border: outline(p.line),
    enabledBorder: outline(p.line),
    disabledBorder: outline(p.line.withValues(alpha: 0.5)),
    focusedBorder: outline(p.accent, 1.6),
    errorBorder: outline(p.danger),
    focusedErrorBorder: outline(p.danger, 1.6),
  );
}

class _IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const _IconTile({required this.icon, required this.color, this.size = 44});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(icon, color: color, size: size * 0.5),
  );
}

class _StatusPill extends StatelessWidget {
  final _Status status;
  const _StatusPill(this.status);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
    decoration: BoxDecoration(
      color: status.color.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: status.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          status.label,
          style: TextStyle(
            color: status.color,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ],
    ),
  );
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final String? actionLabel;
  final VoidCallback? onAction;
  const _Notice({
    required this.icon,
    required this.text,
    required this.color,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: p.dark ? 0.14 : 0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: p.ink,
                fontSize: 13.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            Pressable(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.only(left: 12, top: 1),
                child: Text(
                  actionLabel!,
                  style: TextStyle(
                    color: color,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Saffron switch. Material 2 switches fall back to the *secondary* colour,
/// which is not part of this palette, so colours are set explicitly.
class _AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const _AppSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Switch(
      value: value,
      onChanged: onChanged,
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((states) {
        final on = states.contains(WidgetState.selected);
        final off = states.contains(WidgetState.disabled);
        if (on) return p.accent.withValues(alpha: off ? 0.45 : 1);
        return p.dark ? const Color(0xFF3A2E24) : const Color(0xFFDCCDB8);
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Pressable(
      onTap: onTap,
      haptic: true,
      pressedScale: 0.9,
      child: AnimatedContainer(
        duration: AppMotion.base,
        curve: AppMotion.standard,
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(16),
          border: p.hairline,
          boxShadow: p.softShadow,
        ),
        child: Icon(icon, size: 22, color: onTap == null ? p.inkFaint : p.ink),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1 · Support home
// ─────────────────────────────────────────────────────────────────────────────

class SupportScreen extends StatefulWidget {
  final bool compose;
  final String? ticketId;
  const SupportScreen({super.key, this.compose = false, this.ticketId});
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  late Future<dynamic> reports;
  String filter = 'All';
  @override
  void initState() {
    super.initState();
    reports = _formOnly
        ? Future.value(const [])
        : SupportService.json('tickets');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.ticketId != null) {
        open(widget.ticketId!);
      }
    });
  }

  void reload() {
    if (mounted) {
      setState(() {
        reports = SupportService.json('tickets');
      });
    }
  }

  Future<void> create() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _Composer()),
    );
    reload();
  }

  Future<void> open(String id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _Ticket(id: id)),
    );
    reload();
  }

  bool closed(dynamic item) => _isClosed(item);

  /// "Report an issue" shows the form itself, so Back returns to Settings.
  bool get _formOnly =>
      widget.compose && widget.ticketId == null && SupportService.available;

  @override
  Widget build(BuildContext context) {
    if (_formOnly) return const _Composer();
    final p = AppPalette.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      appBar: CustomAppBar(title: 'Support', isBackButtonExist: true),
      body: SafeArea(
        child: FutureBuilder<dynamic>(
          future: reports,
          builder: (context, s) {
            final items = (s.data?['items'] as List?) ?? [];
            final visible = items
                .where(
                  (x) =>
                      filter == 'All' ||
                      (filter == 'Active' ? !closed(x) : closed(x)),
                )
                .toList();
            final loading = s.connectionState != ConnectionState.done;

            return RefreshIndicator(
              color: p.accent,
              backgroundColor: p.surface,
              onRefresh: () async {
                reload();
                try {
                  await reports;
                } catch (_) {}
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
                children: [
                  Reveal(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'HELP & FEEDBACK',
                                style: AppType.eyebrow(p),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'We’re here for you.',
                                style: AppType.display(p),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _RoundIconButton(
                          icon: Icons.notifications_none_rounded,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => _Notifications(onOpen: open),
                              ),
                            );
                            reload();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Reveal(
                    index: 1,
                    child: Text(
                      'Report a problem, suggest an improvement or follow up with our team.',
                      style: AppType.muted(p),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Reveal(
                    index: 2,
                    child: _HeroAction(
                      enabled: SupportService.available,
                      onTap: create,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Reveal(
                    index: 3,
                    child: Row(
                      children: [
                        Expanded(
                          child: _Metric(
                            label: 'Active',
                            value: items.where((x) => !closed(x)).length,
                            icon: Icons.forum_outlined,
                            color: p.accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Metric(
                            label: 'Completed',
                            value: items.where(closed).length,
                            icon: Icons.task_alt_rounded,
                            color: p.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Reveal(
                    index: 4,
                    child: Text('Your conversations', style: AppType.title(p)),
                  ),
                  const SizedBox(height: 12),
                  Reveal(
                    index: 5,
                    child: _Segmented(
                      options: const ['All', 'Active', 'Completed'],
                      value: filter,
                      onChanged: (v) => setState(() => filter = v),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (loading)
                    const _TicketSkeletons()
                  else if (s.hasError)
                    _Notice(
                      icon: Icons.cloud_off_rounded,
                      color: p.danger,
                      text: SupportService.available
                          ? 'Could not load your reports.'
                          : 'Production authentication required',
                      actionLabel: SupportService.available ? 'Retry' : null,
                      onAction: SupportService.available ? reload : null,
                    )
                  else if (visible.isEmpty)
                    const ModernEmptyState(
                      icon: Icons.forum_outlined,
                      title: 'No conversations here yet.',
                      subtitle: 'When you send a report, the whole thread lives here.',
                    ),
                  if (!loading && !s.hasError)
                    for (var i = 0; i < visible.length; i++)
                      Reveal(
                        key: ValueKey('ticket-${visible[i]['id']}'),
                        index: i,
                        dy: 14,
                        child: _TicketCard(
                          item: visible[i],
                          onTap: () => open(visible[i]['id'].toString()),
                        ),
                      ),
                  const SizedBox(height: 22),
                  const Reveal(index: 6, child: _PrivacyCard()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeroAction extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;
  const _HeroAction({required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Pressable(
      onTap: enabled ? onTap : null,
      haptic: true,
      pressedScale: 0.98,
      child: AnimatedOpacity(
        duration: AppMotion.base,
        opacity: enabled ? 1 : 0.55,
        child: Container(
          clipBehavior: Clip.antiAlias,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: p.accentGradient,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: enabled ? p.accentGlow() : null,
          ),
          child: Stack(
            children: [
              Positioned(
                right: -18,
                bottom: -30,
                child: Icon(
                  Icons.edit_note_rounded,
                  size: 140,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Start a report',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tell us what happened',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.86),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.38),
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  const _Metric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _card(p),
      child: Row(
        children: [
          _IconTile(icon: icon, color: color, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: value.toDouble()),
                  duration: AppMotion.slow,
                  curve: AppMotion.standard,
                  builder: (context, v, _) => Text(
                    '${v.round()}',
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      height: 1.05,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.caption(p),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sliding-pill segmented control.
class _Segmented extends StatelessWidget {
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  const _Segmented({
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final found = options.indexOf(value);
    final index = found < 0 ? 0 : found;
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.dark ? const Color(0xFF1B140F) : const Color(0xFFF6EBDB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / options.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: AppMotion.base,
                curve: AppMotion.emphasized,
                left: index * w,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: p.dark ? 0.35 : 0.08,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: Row(
                  children: [
                    for (final o in options)
                      Expanded(
                        child: Pressable(
                          onTap: () => onChanged(o),
                          pressedScale: 0.96,
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: AppMotion.fast,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: o == value ? p.ink : p.inkMuted,
                              ),
                              child: Text(o),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback onTap;
  const _TicketCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final st = _statusOf(p, item['status']);
    final category = _categoryLabel(item['category']);
    final when = _ago(item['updated_at'] ?? item['created_at']);
    final meta = [category, when].where((e) => e.isNotEmpty).join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.98,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: _card(p),
          child: Row(
            children: [
              _IconTile(icon: st.icon, color: st.color),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'].toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.15,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        _StatusPill(st),
                        if (meta.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              meta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.caption(p),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, color: p.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketSkeletons extends StatelessWidget {
  const _TicketSkeletons();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: p.line,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return Pulse(
      child: Column(
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: _card(p),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: p.line,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(double.infinity, 13),
                        const SizedBox(height: 10),
                        bar(110, 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PrivacyCard extends StatefulWidget {
  const _PrivacyCard();
  @override
  State<_PrivacyCard> createState() => _PrivacyCardState();
}

class _PrivacyCardState extends State<_PrivacyCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      decoration: _card(p),
      child: Column(
        children: [
          Pressable(
            onTap: () => setState(() => expanded = !expanded),
            pressedScale: 0.99,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  _IconTile(
                    icon: Icons.shield_outlined,
                    color: p.info,
                    size: 42,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reliability & privacy',
                          style: TextStyle(
                            color: p.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CrashReporter.enabled
                              ? 'Crash diagnostics shared'
                              : 'Crash diagnostics off',
                          style: AppType.caption(p),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: AppMotion.base,
                    curve: AppMotion.standard,
                    child: Icon(Icons.expand_more_rounded, color: p.inkMuted),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: AppMotion.base,
            curve: AppMotion.standard,
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 10, 12),
                    child: Column(
                      children: [
                        Divider(height: 1, color: p.line),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Share critical crash diagnostics',
                                style: AppType.body(p),
                              ),
                            ),
                            _AppSwitch(
                              value: CrashReporter.enabled,
                              onChanged: (v) async {
                                await CrashReporter.setConsent(v);
                                if (mounted) setState(() {});
                              },
                            ),
                          ],
                        ),
                        if (CrashReporter.testMode)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () => unawaited(CrashReporter.test()),
                              child: const Text('Send controlled test report'),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2 · New report
// ─────────────────────────────────────────────────────────────────────────────

class _Composer extends StatefulWidget {
  const _Composer();
  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final title = TextEditingController(), description = TextEditingController();
  final files = <XFile>[];
  final requestId = const Uuid().v4();
  String category = 'bug';
  String? ticketId, error;
  bool busy = false, diagnostics = false;
  double progress = 0;
  String? titleError, descriptionError;
  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    try {
      final selected = await ImagePicker().pickMultiImage(
        maxWidth: 2560,
        maxHeight: 2560,
        imageQuality: 90,
      );
      if (!mounted || busy) return;
      for (final f in selected) {
        if (await f.length() > 6 * 1024 * 1024) {
          if (mounted) {
            setState(() {
              error = 'Some images exceed 6 MiB.';
            });
          }
          continue;
        }
        if (!mounted || busy) return;
        if (files.length < 10 && !files.any((x) => x.path == f.path)) {
          files.add(f);
        }
      }
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => error = 'Unable to select images.');
    }
  }

  Future<void> submit() async {
    if (busy) return;
    if (ticketId == null) {
      setState(() {
        titleError = title.text.trim().length < 3
            ? 'Title must contain at least 3 characters.'
            : null;
        descriptionError = description.text.trim().length < 5
            ? 'Description must contain at least 5 characters.'
            : null;
      });
      if (titleError != null || descriptionError != null) return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (ticketId == null) {
        final r = await SupportService.json(
          'tickets',
          body: {
            'request_id': requestId,
            'category': category,
            'title': title.text.trim(),
            'description': description.text.trim(),
            if (diagnostics) 'diagnostics': await SupportService.diagnostics(),
          },
        );
        ticketId = r['id'].toString();
      }
      while (files.isNotEmpty) {
        await SupportService.json(
          'tickets/$ticketId/attachments',
          file: File(files.first.path),
          onProgress: (v) {
            if (mounted) {
              setState(() {
                progress = v;
              });
            }
          },
        );
        files.removeAt(0);
        if (mounted) {
          setState(() {
            progress = 0;
          });
        }
      }
      if (mounted) {
        showCustomSnackBar('Report sent. Thank you.', isError: false);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => error = ticketId == null
              ? e.toString()
              : 'Report saved. Remaining attachments could not be uploaded. $e',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _label(AppPalette p, String text, {Widget? trailing}) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 2),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: p.inkMuted,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );

  Widget _counter(AppPalette p, TextEditingController c, int max) =>
      ListenableBuilder(
        listenable: c,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.only(top: 6, right: 4),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text('${c.text.length} / $max', style: AppType.caption(p)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final locked = busy || ticketId != null;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: CustomAppBar(title: 'New report', isBackButtonExist: true),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          children: [
            Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NEW REPORT', style: AppType.eyebrow(p)),
                  const SizedBox(height: 10),
                  Text('Tell us what happened', style: AppType.display(p)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 15,
                        color: p.inkMuted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Your report is private. Screenshots are optional.',
                          style: AppType.muted(p),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Reveal(
              index: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(p, 'REPORT TYPE'),
                  _CategoryGrid(
                    value: category,
                    enabled: !locked,
                    onChanged: (v) => setState(() => category = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Reveal(
              index: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(p, 'TITLE'),
                  TextField(
                    controller: title,
                    enabled: !locked,
                    maxLength: 160,
                    textCapitalization: TextCapitalization.sentences,
                    style: AppType.body(p),
                    onChanged: (_) {
                      if (titleError != null) setState(() => titleError = null);
                    },
                    decoration: _decor(
                      p,
                      hint: 'A short summary of the problem',
                      error: titleError,
                    ),
                  ),
                  _counter(p, title, 160),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Reveal(
              index: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(p, 'DESCRIPTION'),
                  TextField(
                    controller: description,
                    enabled: !locked,
                    maxLength: 8000,
                    minLines: 5,
                    maxLines: 10,
                    textCapitalization: TextCapitalization.sentences,
                    style: AppType.body(p),
                    onChanged: (_) {
                      if (descriptionError != null) {
                        setState(() => descriptionError = null);
                      }
                    },
                    decoration: _decor(
                      p,
                      hint: 'Tell us what happened or what could improve',
                      error: descriptionError,
                    ),
                  ),
                  _counter(p, description, 8000),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Reveal(
              index: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(
                    p,
                    'SCREENSHOTS',
                    trailing: Text(
                      '${files.length} / 10',
                      style: AppType.caption(p),
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (files.length < 10)
                        _AddTile(onTap: busy ? null : pick),
                      for (final f in files)
                        Reveal(
                          key: ValueKey(f.path),
                          dy: 8,
                          child: _Thumb(
                            file: File(f.path),
                            size: 88,
                            onRemove: busy
                                ? null
                                : () => setState(() => files.remove(f)),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Reveal(
              index: 5,
              child: _DiagnosticsCard(
                value: diagnostics,
                onChanged: locked
                    ? null
                    : (v) => setState(() => diagnostics = v),
              ),
            ),
            AnimatedSize(
              duration: AppMotion.base,
              curve: AppMotion.standard,
              alignment: Alignment.topCenter,
              child: busy && ticketId != null && files.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: _UploadBar(
                        value: progress,
                        label: progress >= 1
                            ? 'Processing image on server…'
                            : 'Uploading image • ${(progress * 100).floor()}%',
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            AnimatedSize(
              duration: AppMotion.base,
              curve: AppMotion.standard,
              alignment: Alignment.topCenter,
              child: error != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: _Notice(
                        icon: Icons.error_outline_rounded,
                        color: p.danger,
                        text: error!,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const SizedBox(height: 26),
            Reveal(
              index: 6,
              child: ModernPrimaryButton(
                text: ticketId == null ? 'Submit report' : 'Retry attachments',
                icon: ticketId == null
                    ? Icons.send_rounded
                    : Icons.refresh_rounded,
                loading: busy,
                onPressed: submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;
  const _CategoryGrid({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in _categories)
              SizedBox(
                width: w,
                child: Pressable(
                  onTap: enabled ? () => onChanged(c.$1) : null,
                  haptic: true,
                  pressedScale: 0.97,
                  child: AnimatedContainer(
                    duration: AppMotion.base,
                    curve: AppMotion.standard,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.$1 == value ? p.accentSoft : p.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: c.$1 == value ? p.accent : p.line,
                        width: c.$1 == value ? 1.6 : 1,
                      ),
                    ),
                    child: Opacity(
                      opacity: enabled || c.$1 == value ? 1 : 0.5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _IconTile(
                                icon: c.$3,
                                color: c.$1 == value ? p.accent : p.inkMuted,
                                size: 38,
                              ),
                              const Spacer(),
                              AnimatedScale(
                                duration: AppMotion.base,
                                curve: AppMotion.spring,
                                scale: c.$1 == value ? 1 : 0,
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  color: p.accent,
                                  size: 22,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            c.$2,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AddTile extends StatelessWidget {
  final VoidCallback? onTap;
  const _AddTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Pressable(
      onTap: onTap,
      pressedScale: 0.94,
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: p.accentSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.accent.withValues(alpha: 0.45)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined, color: p.accent, size: 26),
            const SizedBox(height: 4),
            Text(
              'Add',
              style: TextStyle(
                color: p.accent,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final File file;
  final double size;
  final VoidCallback? onRemove;
  const _Thumb({required this.file, required this.size, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(file, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: 5,
            right: 5,
            child: Pressable(
              onTap: onRemove,
              pressedScale: 0.85,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.58),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 15,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagnosticsCard extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const _DiagnosticsCard({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: _card(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconTile(icon: Icons.memory_rounded, color: p.info, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Include basic app diagnostics',
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'App version, device model, OS and theme. No personal identifiers.',
                      style: AppType.caption(p).copyWith(height: 1.35),
                    ),
                  ],
                ),
              ),
              _AppSwitch(value: value, onChanged: onChanged),
            ],
          ),
          AnimatedSize(
            duration: AppMotion.base,
            curve: AppMotion.standard,
            alignment: Alignment.topCenter,
            child: value
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(0, 10, 8, 2),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.surfaceAlt,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FutureBuilder<Map<String, dynamic>>(
                        future: SupportService.diagnostics(),
                        builder: (context, s) => Text(
                          s.hasData
                              ? s.data!.entries
                                    .map(
                                      (e) =>
                                          '${e.key.replaceAll("_", " ")}: ${e.value}',
                                    )
                                    .join(' • ')
                              : s.hasError
                              ? 'Unable to load diagnostics'
                              : 'Collecting device information…',
                          style: AppType.caption(p)
                              .copyWith(color: p.inkMuted, height: 1.5),
                        ),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _UploadBar extends StatelessWidget {
  final double value;
  final String label;
  const _UploadBar({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: p.inkMuted,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: value >= 1
              ? LinearProgressIndicator(
                  minHeight: 6,
                  backgroundColor: p.accentSoft,
                  valueColor: AlwaysStoppedAnimation(p.accent),
                )
              : TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: value),
                  duration: AppMotion.fast,
                  builder: (context, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 6,
                    backgroundColor: p.accentSoft,
                    valueColor: AlwaysStoppedAnimation(p.accent),
                  ),
                ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3 · Conversation
// ─────────────────────────────────────────────────────────────────────────────

class _Ticket extends StatefulWidget {
  final String id;
  const _Ticket({required this.id});
  @override
  State<_Ticket> createState() => _TicketState();
}

class _TicketState extends State<_Ticket> {
  Map<String, dynamic>? data;
  final reply = TextEditingController();
  final scroll = ScrollController();
  final pending = <XFile>[];
  double uploadProgress = 0;
  bool replySaved = false;
  int _seen = -1;

  Future<void> pickReply() async {
    try {
      final selected = await ImagePicker().pickMultiImage(
        maxWidth: 2560,
        maxHeight: 2560,
        imageQuality: 90,
      );
      for (final f in selected) {
        if (!mounted || busy) return;
        if (await f.length() > 6 * 1024 * 1024) {
          if (mounted) {
            setState(() {
              error = "Maximum 6 MiB per image";
            });
          }
          continue;
        }
        if (!mounted || busy) return;
        if (pending.length + ((data?["attachments"] as List?)?.length ?? 0) <
                10 &&
            !pending.any((x) => x.path == f.path)) {
          setState(() {
            pending.add(f);
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = "Unable to select images";
        });
      }
    }
  }

  Timer? timer;
  bool busy = false, loading = false;
  String? error;
  @override
  void initState() {
    super.initState();
    refresh();
    timer = Timer.periodic(const Duration(seconds: 15), (_) => refresh());
  }

  @override
  void dispose() {
    timer?.cancel();
    reply.dispose();
    scroll.dispose();
    super.dispose();
  }

  /// Keeps the newest message in view: jumps on first load, glides when a
  /// new message arrives, and leaves the scroll position alone otherwise.
  void _afterData() {
    final n = (data?['messages'] as List?)?.length ?? 0;
    final first = _seen == -1;
    final grew = n > _seen;
    _seen = n;
    if (!first && !grew) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final max = scroll.position.maxScrollExtent;
      if (first) {
        scroll.jumpTo(max);
      } else {
        scroll.animateTo(
          max,
          duration: AppMotion.slow,
          curve: AppMotion.standard,
        );
      }
    });
  }

  Future<void> refresh() async {
    if (loading || busy) return;
    loading = true;
    try {
      final result = await SupportService.json('tickets/${widget.id}');
      if (mounted) {
        setState(() {
          data = Map<String, dynamic>.from(result as Map);
        });
        _afterData();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
        });
      }
    } finally {
      loading = false;
    }
  }

  Future<void> send() async {
    if (busy || loading || (reply.text.trim().isEmpty && pending.isEmpty)) {
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (!replySaved && reply.text.trim().isNotEmpty) {
        final result = await SupportService.json(
          'tickets/${widget.id}/messages',
          body: {'body': reply.text.trim()},
        );
        replySaved = false;
        if (!mounted) return;
        setState(() {
          reply.clear();
          data = Map<String, dynamic>.from(result as Map);
        });
        _afterData();
      }
      while (pending.isNotEmpty) {
        await SupportService.json(
          'tickets/${widget.id}/attachments',
          file: File(pending.first.path),
          onProgress: (v) {
            if (mounted) {
              setState(() {
                uploadProgress = v;
              });
            }
          },
        );
        pending.removeAt(0);
        if (!mounted) return;
        setState(() {
          uploadProgress = 0;
        });
      }
      replySaved = false;
      final result = await SupportService.json('tickets/${widget.id}');
      if (mounted) {
        setState(() {
          data = Map<String, dynamic>.from(result as Map);
        });
        _afterData();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  List<Widget> _thread(Map<String, dynamic> d) {
    final out = <Widget>[];
    DateTime? lastDay;

    void day(DateTime? t) {
      if (t == null) return;
      final dayOnly = DateTime(t.year, t.month, t.day);
      if (lastDay == null || lastDay != dayOnly) {
        lastDay = dayOnly;
        out.add(
          _DaySeparator(
            key: ValueKey('day-${dayOnly.toIso8601String()}'),
            label: _dayLabel(t),
          ),
        );
      }
    }

    final created = _parse(d['created_at']);
    day(created);
    out.add(
      _Bubble(
        key: const ValueKey('description'),
        own: true,
        text: d['description'].toString(),
        time: created,
      ),
    );

    // Messages and images in one timeline, oldest first. Images with no
    // date stay right after the description; with no author they are the
    // user's own.
    final entries =
        <({DateTime at, int order, bool own, dynamic m, dynamic a})>[];
    final start = created ?? DateTime.fromMillisecondsSinceEpoch(0);
    var order = 0;
    for (final a in (d['attachments'] as List?) ?? const []) {
      final author = a['author'];
      entries.add((
        at: _parse(a['created_at']) ?? start,
        order: order++,
        own: author == null || author == 'user',
        m: null,
        a: a,
      ));
    }
    for (final m in (d['messages'] as List?) ?? const []) {
      entries.add((
        at: _parse(m['created_at']) ?? start,
        order: order++,
        own: m['author'] == 'user',
        m: m,
        a: null,
      ));
    }
    entries.sort((x, y) {
      final byTime = x.at.compareTo(y.at);
      return byTime != 0 ? byTime : x.order.compareTo(y.order);
    });

    var i = 0;
    while (i < entries.length) {
      final e = entries[i];
      day(e.at == start && created == null ? null : e.at);
      if (e.m != null) {
        out.add(
          _Bubble(
            key: ValueKey('msg-${e.m['id'] ?? e.order}'),
            own: e.own,
            text: e.m['body'].toString(),
            time: _parse(e.m['created_at']),
          ),
        );
        i++;
        continue;
      }
      // Neighbouring images from the same side share one group.
      final ids = <dynamic>[];
      while (i < entries.length &&
          entries[i].a != null &&
          entries[i].own == e.own &&
          DateUtils.isSameDay(entries[i].at, e.at)) {
        ids.add(entries[i].a['id']);
        i++;
      }
      out.add(
        _SharedImages(
          key: ValueKey('images-${ids.first}'),
          ticketId: widget.id,
          ids: ids,
          own: e.own,
        ),
      );
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final d = data;
    final p = AppPalette.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      appBar: CustomAppBar(title: 'Conversation', isBackButtonExist: true),
      body: SafeArea(
        child: d == null
            ? Center(
                child: error == null
                    ? SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.6,
                          color: p.accent,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(24),
                        child: _Notice(
                          icon: Icons.cloud_off_rounded,
                          color: p.danger,
                          text: 'Unable to load this conversation.',
                          actionLabel: 'Retry',
                          onAction: () {
                            setState(() => error = null);
                            refresh();
                          },
                        ),
                      ),
              )
            : Column(
                children: [
                  _TicketHeader(data: d),
                  Expanded(
                    child: RefreshIndicator(
                      color: p.accent,
                      backgroundColor: p.surface,
                      onRefresh: refresh,
                      child: ListView(
                        controller: scroll,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: _thread(d),
                      ),
                    ),
                  ),
                  _replyArea(context, d, p),
                ],
              ),
      ),
    );
  }

  Widget _replyArea(
    BuildContext context,
    Map<String, dynamic> d,
    AppPalette p,
  ) {
    final closed = _isClosed(d);
    final attachmentCount = (d['attachments'] as List?)?.length ?? 0;
    final atLimit = pending.length + attachmentCount >= 10;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: AppMotion.base,
            curve: AppMotion.standard,
            alignment: Alignment.topCenter,
            child: error != null
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: _Notice(
                      icon: Icons.error_outline_rounded,
                      color: p.danger,
                      text: error!,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          AnimatedSize(
            duration: AppMotion.base,
            curve: AppMotion.standard,
            alignment: Alignment.topCenter,
            child: pending.isNotEmpty
                ? SizedBox(
                    height: 92,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      children: [
                        for (final f in pending)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Reveal(
                              key: ValueKey(f.path),
                              dy: 6,
                              child: _Thumb(
                                file: File(f.path),
                                size: 76,
                                onRemove: busy
                                    ? null
                                    : () => setState(() => pending.remove(f)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          AnimatedSize(
            duration: AppMotion.base,
            curve: AppMotion.standard,
            alignment: Alignment.topCenter,
            child: busy && pending.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                    child: _UploadBar(
                      value: uploadProgress,
                      label: uploadProgress >= 1
                          ? 'Processing image…'
                          : 'Uploading ${(uploadProgress * 100).round()}%',
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          if (closed)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: p.surfaceAlt,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 17,
                      color: p.inkMuted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'This conversation is closed.',
                      style: TextStyle(
                        color: p.inkMuted,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _RoundIconButton(
                    icon: Icons.add_photo_alternate_outlined,
                    onTap: busy || atLimit ? null : pickReply,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: reply,
                      enabled: !busy && !replySaved,
                      maxLength: 8000,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      style: AppType.body(p),
                      decoration: _decor(p, hint: 'Write a reply…').copyWith(
                        fillColor: p.dark
                            ? const Color(0xFF1B140F)
                            : const Color(0xFFFFFAF2),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: p.line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: p.line),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: p.line.withValues(alpha: 0.5),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: p.accent, width: 1.6),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ListenableBuilder(
                    listenable: reply,
                    builder: (context, _) {
                      final can =
                          reply.text.trim().isNotEmpty || pending.isNotEmpty;
                      return _SendButton(
                        active: can && !busy && !loading,
                        busy: busy,
                        onTap: send,
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  final bool active;
  final bool busy;
  final VoidCallback onTap;
  const _SendButton({
    required this.active,
    required this.busy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Pressable(
      onTap: active ? onTap : null,
      haptic: true,
      pressedScale: 0.9,
      child: AnimatedContainer(
        duration: AppMotion.base,
        curve: AppMotion.standard,
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          gradient: active || busy ? p.accentGradient : null,
          color: active || busy ? null : p.surfaceAlt,
          shape: BoxShape.circle,
          boxShadow: active ? p.accentGlow(0.7) : null,
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: AppMotion.fast,
            child: busy
                ? const SizedBox(
                    key: ValueKey('busy'),
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    Icons.arrow_upward_rounded,
                    key: const ValueKey('send'),
                    size: 22,
                    color: active ? Colors.white : p.inkFaint,
                  ),
          ),
        ),
      ),
    );
  }
}

class _TicketHeader extends StatelessWidget {
  final Map<String, dynamic> data;
  const _TicketHeader({required this.data});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final st = _statusOf(p, data['status']);
    final category = _categoryLabel(data['category']);
    final opened = _parse(data['created_at']);
    final meta = [
      category,
      if (opened != null) 'Opened ${_shortDate(opened)}',
    ].where((e) => e.isNotEmpty).join(' · ');
    return Reveal(
      dy: 8,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        padding: const EdgeInsets.all(14),
        decoration: _card(p, radius: 20),
        child: Row(
          children: [
            _IconTile(icon: st.icon, color: st.color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['title'].toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.title(p),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _StatusPill(st),
                      if (meta.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.caption(p),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaySeparator extends StatelessWidget {
  final String label;
  const _DaySeparator({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: p.line, height: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(label, style: AppType.caption(p)),
          ),
          Expanded(child: Divider(color: p.line, height: 1)),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final bool own;
  final String text;
  final DateTime? time;
  const _Bubble({
    super.key,
    required this.own,
    required this.text,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final maxW = MediaQuery.sizeOf(context).width * 0.78;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
      bottomLeft: Radius.circular(own ? 20 : 6),
      bottomRight: Radius.circular(own ? 6 : 20),
    );
    return Reveal(
      dy: 10,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          mainAxisAlignment: own
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!own) ...[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.accentSoft,
                ),
                child: Icon(
                  Icons.support_agent_rounded,
                  size: 18,
                  color: p.accent,
                ),
              ),
              const SizedBox(width: 8),
            ],
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxW),
              child: Column(
                crossAxisAlignment: own
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (!own)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 5),
                      child: Text(
                        'Support team',
                        style: AppType.caption(p).copyWith(
                          color: p.inkMuted,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      gradient: own ? p.accentGradient : null,
                      color: own ? null : p.surface,
                      borderRadius: radius,
                      border: own ? null : p.hairline,
                      boxShadow: own ? p.accentGlow(0.5) : p.softShadow,
                    ),
                    child: SelectableText(
                      text,
                      style: TextStyle(
                        color: own ? Colors.white : p.ink,
                        fontSize: 14.5,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (time != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 5, left: 4, right: 4),
                      child: Text(_clock(time!), style: AppType.caption(p)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SharedImages extends StatelessWidget {
  final String ticketId;
  final List<dynamic> ids;
  final bool own;
  const _SharedImages({
    super.key,
    required this.ticketId,
    required this.ids,
    required this.own,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Reveal(
      dy: 10,
      child: Padding(
        padding: EdgeInsets.only(bottom: 14, left: own ? 0 : 40),
        child: Align(
          alignment: own ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * 0.74),
            child: Wrap(
              alignment: own ? WrapAlignment.end : WrapAlignment.start,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final id in ids)
                  _Attachment(
                    key: ValueKey(id),
                    path: 'tickets/$ticketId/attachments/$id',
                    size: ids.length == 1 ? 200 : 118,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Attachment extends StatefulWidget {
  final String path;
  final double size;
  const _Attachment({super.key, required this.path, this.size = 120});
  @override
  State<_Attachment> createState() => _AttachmentState();
}

class _AttachmentState extends State<_Attachment> {
  late var future = SupportService.request(widget.path);
  double get _size => widget.size;

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: future,
    builder: (context, s) {
      final p = AppPalette.of(context);
      if (s.connectionState != ConnectionState.done) {
        return Pulse(
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              color: p.line,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        );
      }
      if (!s.hasData || s.data!.statusCode != 200) {
        return Pressable(
          onTap: () => setState(() {
            future = SupportService.request(widget.path);
          }),
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              borderRadius: BorderRadius.circular(18),
              border: p.hairline,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.refresh_rounded, color: p.inkMuted),
                const SizedBox(height: 6),
                Text(
                  'Tap to retry',
                  style: AppType.caption(p).copyWith(color: p.inkMuted),
                ),
              ],
            ),
          ),
        );
      }
      final bytes = s.data!.bodyBytes;
      return Pressable(
        pressedScale: 0.96,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Scaffold(
              backgroundColor: Colors.black,
              appBar: AppBar(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                elevation: 0,
                title: const Text('Attachment'),
              ),
              body: Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 5,
                  child: Image.memory(bytes, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            width: _size,
            height: _size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: p.surfaceAlt,
                    child: Icon(Icons.broken_image_outlined, color: p.inkFaint),
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                    child: const Icon(
                      Icons.open_in_full_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 4 · Notifications
// ─────────────────────────────────────────────────────────────────────────────

class _Notifications extends StatefulWidget {
  final Future<void> Function(String) onOpen;
  const _Notifications({required this.onOpen});
  @override
  State<_Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<_Notifications> {
  late Future<dynamic> data = SupportService.json('notifications');

  Future<void> _open(dynamic n) async {
    try {
      await SupportService.json('notifications/${n['id']}/read', body: {});

      if (!mounted || !context.mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _Ticket(id: n['ticket_id'].toString()),
        ),
      );

      if (mounted) {
        setState(() {
          data = SupportService.json('notifications');
        });
      }
    } catch (_) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open notification')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      appBar: CustomAppBar(title: 'Notifications', isBackButtonExist: true),
      body: FutureBuilder<dynamic>(
        future: data,
        builder: (context, s) {
          if (s.connectionState != ConnectionState.done) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              children: const [_TicketSkeletons()],
            );
          }
          if (s.hasError) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Align(
                alignment: Alignment.topCenter,
                child: _Notice(
                  icon: Icons.cloud_off_rounded,
                  color: p.danger,
                  text: 'Could not load notifications.',
                  actionLabel: 'Retry',
                  onAction: () => setState(() {
                    data = SupportService.json('notifications');
                  }),
                ),
              ),
            );
          }
          final rows = s.data as List;
          if (rows.isEmpty) {
            return const ModernEmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'No notifications',
              subtitle: 'Replies from our team will show up here.',
            );
          }
          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              for (var i = 0; i < rows.length; i++)
                Reveal(
                  key: ValueKey('n-${rows[i]['id']}'),
                  index: i,
                  dy: 12,
                  child: _NotificationRow(
                    n: rows[i],
                    onTap: () => _open(rows[i]),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  final dynamic n;
  final VoidCallback onTap;
  const _NotificationRow({required this.n, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final unread = n['read'] != true;
    final when = _ago(n['created_at']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.98,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: _card(p).copyWith(
            border: Border.all(
              color: unread ? p.accent.withValues(alpha: 0.45) : p.line,
            ),
          ),
          child: Row(
            children: [
              _IconTile(
                icon: unread
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_none_rounded,
                color: unread ? p.accent : p.inkMuted,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n['text'].toString(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 14.5,
                        height: 1.35,
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    if (when.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(when, style: AppType.caption(p)),
                    ],
                  ],
                ),
              ),
              if (unread) ...[
                const SizedBox(width: 10),
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: p.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
