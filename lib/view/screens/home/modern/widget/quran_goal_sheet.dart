import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_milestone_controller.dart';
import 'package:nazar_e_alam/data/model/quran_reading_data.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_sheet.dart';

/// Choose how much to read each day and when to be reminded.
Future<void> openQuranGoalSheet(BuildContext context) => showModernSheet(
  context,
  title: modernText(const [
    'Daily Quran goal',
    'रोज़ का क़ुरआन लक्ष्य',
    'રોજનું કુરઆન લક્ષ્ય',
    'روزانہ قرآن کا ہدف',
    'هدف القرآن اليومي',
    'Lengo la kila siku la Quran',
  ]),
  builder: (_) => const _GoalForm(),
);

class _GoalForm extends StatefulWidget {
  const _GoalForm();

  @override
  State<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<_GoalForm> {
  final _controller = Get.find<QuranMilestoneController>();
  late bool _paras = _controller.goalInParas;
  late int _pages = _controller.goalPages.value > 0
      ? _controller.goalPages.value
      : 2;

  /// In quarter paras.
  late int _quarters = _controller.goalInParas
      ? _controller.goalQuarters.value
      : 2;
  late bool _remind = _controller.remind.value;
  late int _minutes = _controller.remindAt.value;

  void _save({bool remove = false}) {
    _controller.setGoal(
      pages: remove || _paras ? 0 : _pages,
      quarters: remove || !_paras ? 0 : _quarters,
      reminder: _remind,
      minutes: _minutes,
    );
    Navigator.pop(context);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _minutes ~/ 60, minute: _minutes % 60),
    );
    if (time != null && mounted) {
      setState(() => _minutes = time.hour * 60 + time.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final pages = modernText(const [
      'pages',
      'पेज',
      'પેજ',
      'صفحات',
      'صفحات',
      'kurasa',
    ]);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(pages)),
              ButtonSegment(value: true, label: Text(paraListTitle)),
            ],
            selected: {_paras},
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: p.accent,
              selectedForegroundColor: Colors.white,
            ),
            onSelectionChanged: (v) => setState(() => _paras = v.first),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final n
                  in _paras ? const [1, 2, 4, 8] : const [1, 2, 4, 10, 20])
                ChoiceChip(
                  label: Text(
                    _paras ? '${quarterLabel(n)} $paraWord' : '$n $pages',
                  ),
                  selected: (_paras ? _quarters : _pages) == n,
                  selectedColor: p.accentSoft,
                  onSelected: (_) =>
                      setState(() => _paras ? _quarters = n : _pages = n),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            modernText(const [
              'Reading in the Quran screen is counted automatically.',
              'क़ुरआन स्क्रीन पर पढ़ना अपने आप गिना जाता है।',
              'કુરઆન સ્ક્રીન પર વાંચન આપોઆપ ગણાય છે.',
              'قرآن اسکرین پر تلاوت خود بخود شمار ہوتی ہے۔',
              'تُحتسب القراءة في شاشة القرآن تلقائياً.',
              'Usomaji kwenye skrini ya Quran huhesabiwa wenyewe.',
            ]),
            textAlign: TextAlign.center,
            style: AppType.caption(p),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: p.accent,
            title: Text(
              modernText(const [
                'Remind me to read',
                'पढ़ने की याद दिलाएँ',
                'વાંચવાની યાદ અપાવો',
                'پڑھنے کی یاد دہانی',
                'ذكرني بالقراءة',
                'Nikumbushe kusoma',
              ]),
              style: AppType.body(p),
            ),
            value: _remind,
            onChanged: (v) => setState(() => _remind = v),
          ),
          if (_remind)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.schedule_rounded, color: p.accent),
              title: Text(
                TimeOfDay(
                  hour: _minutes ~/ 60,
                  minute: _minutes % 60,
                ).format(context),
                style: AppType.title(p),
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: _pickTime,
            ),
          const SizedBox(height: 8),
          ModernPrimaryButton(
            text: modernText(const [
              'Save goal',
              'लक्ष्य सेव करें',
              'લક્ષ્ય સેવ કરો',
              'ہدف محفوظ کریں',
              'حفظ الهدف',
              'Hifadhi lengo',
            ]),
            onPressed: _save,
          ),
          if (_controller.hasGoal)
            TextButton(
              onPressed: () => _save(remove: true),
              child: Text(
                modernText(const [
                  'Remove goal',
                  'लक्ष्य हटाएँ',
                  'લક્ષ્ય દૂર કરો',
                  'ہدف ہٹائیں',
                  'إزالة الهدف',
                  'Ondoa lengo',
                ]),
                style: TextStyle(color: p.danger),
              ),
            ),
        ],
      ),
    );
  }
}

/// ¼, ½, 1 or 2 from a count of quarter paras.
String quarterLabel(int quarters) => switch (quarters) {
  1 => '¼',
  2 => '½',
  _ => '${quarters ~/ 4}',
};
