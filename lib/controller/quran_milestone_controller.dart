import 'dart:convert';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nazar_e_alam/data/model/quran_reading_data.dart';
import 'package:nazar_e_alam/helper/quran_reminder_service.dart';

/// A place in the Quran the reader can return to.
class QuranPlace {
  final int surah;
  final String name;

  /// 0 is the Arabic page view, 1 the ayah and translation view.
  final int tab;
  final int page;

  /// 0 when only the page is known.
  final int ayah;

  /// Where that row's top sat, as a fraction of the screen (negative when it
  /// had scrolled past), so reading resumes on the same line.
  final double align;

  /// Which reader it was: the two lay their pages out separately.
  final bool online;

  const QuranPlace({
    required this.surah,
    required this.name,
    required this.tab,
    this.page = 0,
    this.ayah = 0,
    this.align = 0,
    this.online = false,
  });

  Map<String, dynamic> toJson() => {
    'surah': surah,
    'name': name,
    'tab': tab,
    'page': page,
    'ayah': ayah,
    'align': align,
    'online': online,
  };

  static QuranPlace? decode(String? raw) {
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return QuranPlace(
        surah: json['surah'] as int,
        name: json['name'] as String,
        tab: json['tab'] as int,
        page: json['page'] as int,
        ayah: json['ayah'] as int,
        align: (json['align'] as num?)?.toDouble() ?? 0,
        online: json['online'] == true,
      );
    } catch (_) {
      return null;
    }
  }
}

/// The daily reading goal (pages or parts of a para), today's progress, the
/// streak and which ayahs of the Quran have been read. All kept on the phone.
class QuranMilestoneController extends GetxController implements GetxService {
  final SharedPreferences sharedPreferences;
  QuranMilestoneController({required this.sharedPreferences}) {
    _load();
  }

  static const _lastKey = 'quran_place_last';
  static const _savedKey = 'quran_place_saved';
  static const _goalKey = 'quran_goal_pages';
  static const _paraGoalKey = 'quran_goal_quarters';
  static const _timeKey = 'quran_goal_time';
  static const _remindKey = 'quran_goal_remind';
  static const _dayKey = 'quran_goal_day';
  static const _todayPagesKey = 'quran_goal_today';
  static const _todayAyahsKey = 'quran_goal_today_ayahs';
  static const _doneKey = 'quran_goal_done_days';
  static const _bitsKey = 'quran_read_bits';

  /// The goal is either [goalPages] a day or [goalQuarters] quarter paras.
  /// Both are 0 when no goal has been set.
  final RxInt goalPages = 0.obs;
  final RxInt goalQuarters = 0.obs;

  final RxInt pagesToday = 0.obs;

  /// Paras read today, for example 0.5 for half a para.
  final RxDouble parasToday = 0.0.obs;
  final RxInt parasDone = 0.obs;

  /// The para being read and how much of it is done, 0 to 1.
  final RxInt currentPara = 1.obs;
  final RxDouble currentParaProgress = 0.0.obs;

  final RxInt streak = 0.obs;
  final RxBool remind = true.obs;

  /// Reminder time in minutes after midnight.
  final RxInt remindAt = (20 * 60).obs;

  /// Where reading stopped, and the ayah the reader chose to save.
  final Rxn<QuranPlace> lastRead = Rxn<QuranPlace>();
  final Rxn<QuranPlace> savedAyah = Rxn<QuranPlace>();

  String _day = '';
  Set<String> _todayPages = {};
  Set<int> _todayAyahs = {};
  Set<String> _doneDays = {};
  Uint8List _bits = Uint8List((QuranReadingData.total + 7) ~/ 8);

  bool get goalInParas => goalQuarters.value > 0;
  bool get hasGoal => goalPages.value > 0 || goalInParas;

  /// Today's share of the goal, 0 to 1.
  double get todayRatio {
    if (!hasGoal) return 0;
    final ratio = goalInParas
        ? parasToday.value / (goalQuarters.value / 4)
        : pagesToday.value / goalPages.value;
    return ratio.clamp(0.0, 1.0);
  }

  /// A para goal allows for an ayah or two the reader scrolled past quickly.
  bool get doneToday => hasGoal && todayRatio >= (goalInParas ? 0.97 : 1);

  void recordPlace(QuranPlace place) {
    lastRead.value = place;
    sharedPreferences.setString(_lastKey, jsonEncode(place.toJson()));
    if (place.ayah > 0) {
      _setCurrentPara(QuranReadingData.paraOf(place.surah, place.ayah));
    }
  }

  bool isSaved(int surah, int ayah) =>
      savedAyah.value?.surah == surah && savedAyah.value?.ayah == ayah;

  /// Returns true when the ayah is now saved, false when it was removed.
  bool toggleSaved(QuranPlace place) {
    if (isSaved(place.surah, place.ayah)) {
      savedAyah.value = null;
      sharedPreferences.remove(_savedKey);
      return false;
    }
    savedAyah.value = place;
    sharedPreferences.setString(_savedKey, jsonEncode(place.toJson()));
    return true;
  }

  String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  void _load() {
    lastRead.value = QuranPlace.decode(sharedPreferences.getString(_lastKey));
    savedAyah.value = QuranPlace.decode(sharedPreferences.getString(_savedKey));
    goalPages.value = sharedPreferences.getInt(_goalKey) ?? 0;
    goalQuarters.value = sharedPreferences.getInt(_paraGoalKey) ?? 0;
    remind.value = sharedPreferences.getBool(_remindKey) ?? true;
    remindAt.value = sharedPreferences.getInt(_timeKey) ?? 20 * 60;
    _doneDays = (sharedPreferences.getStringList(_doneKey) ?? []).toSet();
    _day = sharedPreferences.getString(_dayKey) ?? '';
    _todayPages = (sharedPreferences.getStringList(_todayPagesKey) ?? [])
        .toSet();
    _todayAyahs = (sharedPreferences.getStringList(_todayAyahsKey) ?? [])
        .map(int.parse)
        .toSet();
    final bits = sharedPreferences.getString(_bitsKey);
    if (bits != null) {
      try {
        final decoded = base64Decode(bits);
        if (decoded.length == _bits.length) _bits = decoded;
      } catch (_) {}
    }
    final last = lastRead.value;
    if (last != null) {
      currentPara.value = QuranReadingData.paraOf(
        last.surah,
        last.ayah > 0 ? last.ayah : 1,
      );
    }
    _countParas();
    refreshDay();
  }

  /// Starts a fresh count when the date has changed.
  void refreshDay() {
    final today = _date(DateTime.now());
    if (_day != today) {
      _day = today;
      _todayPages = {};
      _todayAyahs = {};
    }
    pagesToday.value = _todayPages.length;
    _countToday();
    _countStreak();
  }

  void _countToday() {
    var paras = 0.0;
    for (var para = 1; para <= 30; para++) {
      final (from, to) = QuranReadingData.paraRange(para);
      final read = _todayAyahs.where((i) => i >= from && i < to).length;
      paras += read / (to - from);
    }
    parasToday.value = paras;
  }

  void _countStreak() {
    final now = DateTime.now();
    var count = 0;
    // Today may still be in progress, so it never breaks the run.
    if (_doneDays.contains(_date(now))) count++;
    for (var i = 1; i < 400; i++) {
      final day = DateTime(now.year, now.month, now.day - i);
      if (!_doneDays.contains(_date(day))) break;
      count++;
    }
    streak.value = count;
  }

  double _shareRead(int para) {
    final (from, to) = QuranReadingData.paraRange(para);
    var read = 0;
    for (var i = from; i < to; i++) {
      if (_bits[i >> 3] & (1 << (i & 7)) != 0) read++;
    }
    return read / (to - from);
  }

  void _countParas() {
    var done = 0;
    for (var para = 1; para <= 30; para++) {
      if (_shareRead(para) >= 0.9) done++;
    }
    parasDone.value = done;
    currentParaProgress.value = _shareRead(currentPara.value);
  }

  void _setCurrentPara(int para) {
    currentPara.value = para;
    currentParaProgress.value = _shareRead(para);
  }

  bool readToday(int surah, int ayah) =>
      _todayAyahs.contains(QuranReadingData.index(surah, ayah));

  /// Ayahs that stayed on screen long enough to be read.
  void markAyahs(int surah, Iterable<int> ayahs) {
    refreshDay();
    var changed = false;
    var newBits = false;
    var last = 0;
    for (final ayah in ayahs) {
      final i = QuranReadingData.index(surah, ayah);
      if (i < 0) continue;
      last = ayah;
      if (_todayAyahs.add(i)) changed = true;
      if (_bits[i >> 3] & (1 << (i & 7)) == 0) {
        _bits[i >> 3] |= 1 << (i & 7);
        newBits = true;
      }
    }
    if (last > 0) _setCurrentPara(QuranReadingData.paraOf(surah, last));
    if (newBits) {
      sharedPreferences.setString(_bitsKey, base64Encode(_bits));
      _countParas();
    }
    if (!changed) return;
    sharedPreferences.setString(_dayKey, _day);
    sharedPreferences.setStringList(_todayAyahsKey, [
      for (final i in _todayAyahs) '$i',
    ]);
    _countToday();
    _checkDone();
  }

  /// A whole page has been read.
  void markPage(int surah, int page) {
    refreshDay();
    if (!_todayPages.add('$surah:$page')) return;
    pagesToday.value = _todayPages.length;
    sharedPreferences.setString(_dayKey, _day);
    sharedPreferences.setStringList(_todayPagesKey, _todayPages.toList());
    _checkDone();
  }

  void _checkDone() {
    if (!doneToday || !_doneDays.add(_day)) return;
    final recent = (_doneDays.toList()..sort()).reversed.take(400).toList();
    sharedPreferences.setStringList(_doneKey, recent);
    _countStreak();
    syncReminders();
  }

  Future<void> setGoal({
    int pages = 0,
    int quarters = 0,
    required bool reminder,
    required int minutes,
  }) async {
    goalPages.value = pages;
    goalQuarters.value = quarters;
    remind.value = reminder;
    remindAt.value = minutes;
    await sharedPreferences.setInt(_goalKey, pages);
    await sharedPreferences.setInt(_paraGoalKey, quarters);
    await sharedPreferences.setBool(_remindKey, reminder);
    await sharedPreferences.setInt(_timeKey, minutes);
    _checkDone();
    if (reminder && hasGoal) await QuranReminderService.askPermission();
    await syncReminders();
  }

  Future<void> syncReminders() => QuranReminderService.sync(
    minutes: hasGoal && remind.value ? remindAt.value : null,
    doneToday: doneToday,
  );
}
