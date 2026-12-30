// ignore_for_file: deprecated_member_use
// Shared pieces for the user's own dhikr and dua screens.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';
import 'package:nazar_e_alam/helper/translator_helper.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:vibration/vibration.dart';

/// Arabic text style chosen in the Quran settings.
TextStyle userArabicStyle(BuildContext context, {double? size}) {
  final settings = Get.find<SettingsController>();
  return settings.selectedArabicFont.copyWith(
    fontSize: size ?? settings.arabicFontSize.value,
    color: AppPalette.of(context).ink,
  );
}

class ModernBismillah extends StatelessWidget {
  const ModernBismillah({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: SvgPicture.asset(
      Images.Bismillah,
      height: 46,
      fit: BoxFit.contain,
      color: AppPalette.of(context).accent,
    ),
  );
}

class ModernEntryField {
  final String hint;
  final bool required;
  final int lines;
  final bool arabic;
  const ModernEntryField(
    this.hint, {
    this.required = false,
    this.lines = 1,
    this.arabic = false,
  });
}

/// Form card for adding a personal entry. [onSubmit] receives the values in
/// the order of [fields].
class ModernEntryForm extends StatefulWidget {
  final List<ModernEntryField> fields;
  final String buttonLabel;
  final ValueChanged<List<String>> onSubmit;
  const ModernEntryForm({
    super.key,
    required this.fields,
    required this.buttonLabel,
    required this.onSubmit,
  });

  @override
  State<ModernEntryForm> createState() => _ModernEntryFormState();
}

class _ModernEntryFormState extends State<ModernEntryForm> {
  final formKey = GlobalKey<FormState>();
  late final List<TextEditingController> controllers = [
    for (final _ in widget.fields) TextEditingController(),
  ];

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    widget.onSubmit([for (final c in controllers) c.text]);
    formKey.currentState!.reset();
    for (final controller in controllers) {
      controller.clear();
    }
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: ModernStyle.page(context),
        children: [
          Reveal(
            child: ModernCard(
              child: Column(
                children: [
                  for (var i = 0; i < widget.fields.length; i++) ...[
                    if (i > 0) const SizedBox(height: 14),
                    TextFormField(
                      controller: controllers[i],
                      minLines: widget.fields[i].lines,
                      maxLines: widget.fields[i].lines == 1 ? 1 : 6,
                      textDirection: widget.fields[i].arabic
                          ? TextDirection.rtl
                          : null,
                      textInputAction: widget.fields[i].lines == 1
                          ? TextInputAction.next
                          : TextInputAction.newline,
                      decoration: InputDecoration(
                        labelText: widget.fields[i].hint,
                        alignLabelWithHint: true,
                      ),
                      validator: (value) =>
                          widget.fields[i].required &&
                              (value == null || value.trim().isEmpty)
                          ? 'this_field_must_not_be_empty'.tr
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
          Reveal(
            index: 2,
            child: ModernPrimaryButton(
              text: widget.buttonLabel,
              icon: Icons.add_rounded,
              onPressed: submit,
            ),
          ),
        ],
      ),
    );
  }
}

/// Swipe-to-delete list of personal entries. Must be rebuilt by an Obx that
/// removes the item inside [onDelete].
class ModernSavedList extends StatelessWidget {
  final int itemCount;
  final String emptyLabel;
  final String confirmMessage;
  final String Function(int) id;
  final String Function(int) title;
  final String Function(int) arabic;
  final void Function(int) onOpen;
  final void Function(String id) onDelete;
  const ModernSavedList({
    super.key,
    required this.itemCount,
    required this.emptyLabel,
    required this.confirmMessage,
    required this.id,
    required this.title,
    required this.arabic,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) {
      return ModernEmptyState(icon: Icons.edit_note_rounded, title: emptyLabel);
    }
    final p = AppPalette.of(context);
    return ListView.builder(
      padding: ModernStyle.page(context),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        final key = id(index);
        return Reveal(
          key: ValueKey(key),
          index: index,
          enabled: index < 8,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Dismissible(
              key: ValueKey('dismiss_$key'),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) => showModernConfirm(
                context,
                title: 'are_you_sure'.tr,
                message: confirmMessage,
                confirm: 'yes'.tr,
                cancel: 'cancel'.tr,
              ),
              onDismissed: (_) => onDelete(key),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: p.danger,
                  borderRadius: ModernStyle.borderRadius,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.white,
                ),
              ),
              child: ModernListItem(
                index: index + 1,
                title: title(index),
                arabic: arabic(index),
                arabicStyle: userArabicStyle(context, size: 22),
                margin: EdgeInsets.zero,
                onTap: () => onOpen(index),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Count, tap button and reset, pinned under a dhikr.
class ModernTasbihDock extends StatelessWidget {
  final RxInt count;
  final VoidCallback onIncrement;
  final VoidCallback onReset;
  const ModernTasbihDock({
    super.key,
    required this.count,
    required this.onIncrement,
    required this.onReset,
  });

  Future<void> _reset(BuildContext context) async {
    final ok = await showModernConfirm(
      context,
      title: 'are_you_sure_to_reset'.tr,
      confirm: 'yes'.tr,
      cancel: 'no'.tr,
    );
    if (ok) onReset();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.line)),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ModernStyle.radius + 8),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('count'.tr, style: AppType.muted(p)),
                    Obx(() {
                      final value = count.value;
                      return AnimatedSwitcher(
                        duration: AppMotion.fast,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.8,
                              end: 1,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: Text(
                          translateText('$value'),
                          key: ValueKey<int>(value),
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _reset(context),
                icon: Icon(Icons.restart_alt_rounded, color: p.inkMuted),
              ),
              const SizedBox(width: 10),
              Pressable(
                pressedScale: 0.88,
                onTap: () {
                  Vibration.vibrate(duration: 50);
                  onIncrement();
                },
                child: Container(
                  width: 92,
                  height: 92,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.accentSoft,
                    border: Border.all(color: p.accent, width: 2),
                  ),
                  child: SvgPicture.asset(
                    Images.Icon_Tap_Screen,
                    width: 56,
                    height: 56,
                    color: p.accent,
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
