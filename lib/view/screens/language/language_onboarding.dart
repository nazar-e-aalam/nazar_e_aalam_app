// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../controller/localization_controller.dart';
import '../../../util/app_constants.dart';
import '../../../util/images.dart';

class LanguageOnboarding extends StatefulWidget {
  const LanguageOnboarding({super.key, required this.child});
  final Widget child;
  @override
  State<LanguageOnboarding> createState() => _LanguageOnboardingState();
}

class _LanguageOnboardingState extends State<LanguageOnboarding> {
  static const _key = 'language_onboarding_seen_v1';
  static const delay = Duration(seconds: 5);
  static bool _showing = false;
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  final _prefs = Get.find<SharedPreferences>();
  @override
  void initState() {
    super.initState();
    if (!_prefs.containsKey(AppConstants.LANGUAGE_CODE) &&
        !(_prefs.getBool(_key) ?? false)) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  Future<void> _tick() async {
    if (!mounted || _showing) return;
    if ((_prefs.getBool(_key) ?? false) ||
        _prefs.containsKey(AppConstants.LANGUAGE_CODE)) {
      _timer?.cancel();
      return;
    }
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        Get.key.currentState?.overlay == null ||
        Get.isDialogOpen == true ||
        Get.isBottomSheetOpen == true ||
        Get.find<LocalizationController>().allLanguages.isEmpty) {
      return;
    }
    _elapsed += const Duration(seconds: 1);
    if (_elapsed < delay) return;
    _showing = true;
    _timer?.cancel();
    try {
      await _prefs.setBool(_key, true);
      if (!mounted) return;
      final selected = await showModalBottomSheet<int>(
        context: Get.key.currentState!.overlay!.context,
        useRootNavigator: true,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const _LanguageSheet(),
      );
      if (selected != null) {
        final language = AppConstants.languages[selected];
        Get.find<LocalizationController>().setLanguage(
          Locale(language.languageCode!, language.countryCode),
          selected,
        );
      }
    } catch (error) {
      debugPrint('Language onboarding: $error');
      await _prefs.remove(_key);
      if (mounted) {
        _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      }
    } finally {
      _showing = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _LanguageSheet extends StatefulWidget {
  const _LanguageSheet();
  @override
  State<_LanguageSheet> createState() => _LanguageSheetState();
}

class _LanguageSheetState extends State<_LanguageSheet> {
  static const _autoSeconds = 10;

  /// Gujarati unless the reader picks another language.
  late int _selected = AppConstants.languages
      .indexWhere((l) => l.languageCode == 'guj')
      .clamp(0, AppConstants.languages.length - 1);
  int _left = _autoSeconds;
  Timer? _countdown;

  @override
  void initState() {
    super.initState();
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      // Never close something that was opened on top of this sheet.
      if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
      if (_left > 1) {
        setState(() => _left--);
        return;
      }
      timer.cancel();
      Navigator.of(context).pop(_selected);
    });
  }

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  static const _native = {
    'en': 'English',
    'hi': 'हिन्दी',
    'guj': 'ગુજરાતી',
    'ar': 'العربية',
    'sw': 'Kiswahili',
    'ur': 'اردو',
  };
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.primaryColor;
    final languages = AppConstants.languages;
    return Material(
      color: theme.scaffoldBackgroundColor,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(.12),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: SvgPicture.asset(
                    Images.Icon_select_language,
                    width: 52,
                    height: 52,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'onboarding_choose_language'.tr,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'onboarding_language_subtitle'.tr,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              // Chips rather than a dropdown, so the automatic continue never
              // closes a menu instead of this sheet.
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < languages.length; i++)
                    ChoiceChip(
                      avatar: Image.asset(languages[i].imageUrl!),
                      showCheckmark: false,
                      label: Text(
                        _native[languages[i].languageCode] ??
                            languages[i].languageName!,
                      ),
                      selected: _selected == i,
                      selectedColor: accent.withOpacity(.2),
                      onSelected: (_) => setState(() {
                        _selected = i;
                        _left = _autoSeconds;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'onboarding_change_anytime'.tr,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SvgPicture.asset(
                          Images.Icon_app_setting,
                          width: 25,
                          height: 25,
                          color: accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text('settings'.tr)),
                        const Icon(Icons.chevron_right),
                        SvgPicture.asset(
                          Images.Icon_select_language,
                          width: 25,
                          height: 25,
                          color: accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text('language_settings'.tr)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(_selected),
                child: Text('${'onboarding_continue'.tr} ($_left)'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('onboarding_not_now'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
