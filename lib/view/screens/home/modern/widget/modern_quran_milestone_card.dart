import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_controller.dart';
import 'package:nazar_e_alam/controller/quran_milestone_controller.dart';
import 'package:nazar_e_alam/data/model/quran_reading_data.dart';
import 'package:nazar_e_alam/helper/route_helper.dart';
import 'package:nazar_e_alam/helper/translator_helper.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/home/modern/widget/quran_goal_sheet.dart';
import 'package:nazar_e_alam/view/screens/offline_quran/offline_surah_detail_screen.dart';

/// Home card for the daily Quran goal, used by both layouts. Without a goal
/// it invites the reader to set one; with a goal it shows the progress.
class ModernQuranMilestoneCard extends StatelessWidget {
  const ModernQuranMilestoneCard({super.key});

  @override
  Widget build(BuildContext context) => GetX<QuranMilestoneController>(
    builder: (c) {
      final p = AppPalette.of(context);
      final saved = c.savedAyah.value;
      final last = c.lastRead.value;
      final hasGoal = c.hasGoal;
      return ModernCard(
        focus: false,
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!hasGoal) ..._invite(context, p) else ..._progress(context, p, c),
            if (last != null)
              _ResumeRow(label: _continueLabel, place: last),
            if (saved != null) _ResumeRow(label: _savedLabel, place: saved),
          ],
        ),
      );
    },
  );

  List<Widget> _invite(BuildContext context, AppPalette p) => [
    Row(
      children: [
        Icon(Icons.flag_rounded, color: p.accent, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                modernText(const [
                  'Set your daily Quran goal',
                  'रोज़ का क़ुरआन लक्ष्य तय करें',
                  'રોજનું કુરઆન લક્ષ્ય નક્કી કરો',
                  'روزانہ قرآن کا ہدف مقرر کریں',
                  'حدد هدفك اليومي للقرآن',
                  'Weka lengo lako la kila siku la Quran',
                ]),
                style: AppType.title(p),
              ),
              const SizedBox(height: 2),
              Text(
                modernText(const [
                  'Read a little every day and see your progress.',
                  'हर दिन थोड़ा पढ़ें और अपनी प्रगति देखें।',
                  'રોજ થોડું વાંચો અને તમારી પ્રગતિ જુઓ.',
                  'ہر روز تھوڑا پڑھیں اور اپنی پیش رفت دیکھیں۔',
                  'اقرأ قليلاً كل يوم وتابع تقدمك.',
                  'Soma kidogo kila siku na uone maendeleo yako.',
                ]),
                style: AppType.muted(p),
              ),
            ],
          ),
        ),
      ],
    ),
    const SizedBox(height: 10),
    FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: Colors.white,
      ),
      onPressed: () => openQuranGoalSheet(context),
      child: Text(
        modernText(const [
          'Set goal',
          'लक्ष्य तय करें',
          'લક્ષ્ય નક્કી કરો',
          'ہدف مقرر کریں',
          'تحديد الهدف',
          'Weka lengo',
        ]),
      ),
    ),
  ];

  List<Widget> _progress(
    BuildContext context,
    AppPalette p,
    QuranMilestoneController c,
  ) {
    final ratio = c.todayRatio;
    final para = c.currentPara.value;
    final share = c.currentParaProgress.value.clamp(0.0, 1.0);
    final amount = c.goalInParas
        ? '${c.parasToday.value.toStringAsFixed(2)}/'
              '${quarterLabel(c.goalQuarters.value)} $paraWord'
        : '${c.pagesToday.value}/${c.goalPages.value} ${_pagesWord()}';
    return [
      Row(
        children: [
          SizedBox(
            width: 62,
            height: 62,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: ratio,
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                  backgroundColor: p.accentSoft,
                  color: p.accent,
                ),
                Center(
                  child: c.doneToday
                      ? Icon(Icons.check_rounded, color: p.accent, size: 28)
                      : Text(
                          translateText('${(ratio * 100).floor()}%'),
                          style: AppType.title(p),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  modernText(
                    c.doneToday
                        ? const [
                            "Today's goal complete",
                            'आज का लक्ष्य पूरा',
                            'આજનું લક્ષ્ય પૂરું',
                            'آج کا ہدف مکمل',
                            'اكتمل هدف اليوم',
                            'Lengo la leo limekamilika',
                          ]
                        : const [
                            "Today's reading",
                            'आज की तिलावत',
                            'આજની તિલાવત',
                            'آج کی تلاوت',
                            'قراءة اليوم',
                            'Usomaji wa leo',
                          ],
                  ),
                  style: AppType.title(p),
                ),
                const SizedBox(height: 4),
                Text(translateText(amount), style: AppType.muted(p)),
                Text(
                  translateText('${c.streak.value} ${_daysWord()}'),
                  style: AppType.caption(p),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'settings'.tr,
            icon: Icon(Icons.tune_rounded, color: p.accent),
            onPressed: () => openQuranGoalSheet(context),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Text(
            translateText('$paraWord $para · ${(share * 100).floor()}%'),
            style: AppType.caption(p),
          ),
          const Spacer(),
          Text(
            translateText('$paraListTitle ${c.parasDone.value}/30'),
            style: AppType.caption(p),
          ),
        ],
      ),
      const SizedBox(height: 5),
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: share,
          minHeight: 6,
          backgroundColor: p.accentSoft,
          color: p.accent,
        ),
      ),
    ];
  }
}

String _pagesWord() => modernText(const [
  'pages',
  'पेज',
  'પેજ',
  'صفحات',
  'صفحات',
  'kurasa',
]);

String _daysWord() => modernText(const [
  'day streak',
  'दिन लगातार',
  'દિવસ સતત',
  'دن مسلسل',
  'أيام متتالية',
  'siku mfululizo',
]);

String get _continueLabel => modernText(const [
  'Continue reading',
  'पढ़ना जारी रखें',
  'વાંચન ચાલુ રાખો',
  'پڑھنا جاری رکھیں',
  'تابع القراءة',
  'Endelea kusoma',
]);

String get _savedLabel => modernText(const [
  'Saved ayah',
  'सेव की गई आयत',
  'સેવ કરેલી આયત',
  'محفوظ آیت',
  'الآية المحفوظة',
  'Aya iliyohifadhiwa',
]);

class _ResumeRow extends StatelessWidget {
  final String label;
  final QuranPlace place;
  const _ResumeRow({required this.label, required this.place});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final where = place.ayah > 0
        ? '${modernText(const ['Ayah', 'आयत', 'આયત', 'آیت', 'آية', 'Aya'])} ${place.ayah}'
        : '${modernText(const ['Page', 'पेज', 'પેજ', 'صفحہ', 'صفحة', 'Ukurasa'])} ${place.page + 1}';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: p.accentSoft,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _resume(place),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.menu_book_rounded, size: 18, color: p.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: AppType.caption(p)),
                      Text(
                        '${place.name} · ${translateText(where)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.body(p),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: p.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the reader where the user stopped.
void _resume(QuranPlace place) {
  final args = <String, dynamic>{
    'resume': true,
    'initialTabIndex': place.tab,
    'pageNumber': place.page,
    'ayah': place.ayah,
    'align': place.align,
  };
  if (place.online) {
    // Back to the same reader, so the lines sit exactly as they were.
    final quran = Get.isRegistered<QuranController>()
        ? Get.find<QuranController>()
        : Get.put(QuranController());
    quran.suraNumber = place.surah;
    quran.fetchSuraDetaileData(suraId: '${place.surah}');
    Get.toNamed(RouteHelper.suraDetaile, arguments: args);
    return;
  }
  Get.to(
    () => OfflineSuraDetaileScreen(
      appBackButton: true,
      surahNumber: '${place.surah}',
    ),
    arguments: args,
  );
}
