import 'dart:ui' as ui;

import 'package:shared_preferences/shared_preferences.dart';

import 'calc.dart';

class Settings {
  Settings({
    this.weightKg,
    this.bottleMl = 750,
    this.activity = Activity.normal,
    this.wakeMin = 390, // 6:30 AM
    this.sleepMin = 1350, // 10:30 PM
    this.remindersOn = true,
    this.intervalMin = 0, // 0 = automatic
    this.lang = 'en',
  });

  double? weightKg;
  int bottleMl;
  Activity activity;
  int wakeMin;
  int sleepMin;
  bool remindersOn;
  int intervalMin;
  String lang;

  int? get goalMl =>
      weightKg == null ? null : dailyGoalMl(weightKg!, activity);
}

/// All data lives on the phone (SharedPreferences). No internet is used.
class Store {
  static late SharedPreferences _p;

  static Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    _prune();
  }

  static void _prune() {
    final cutKey = dateKey(DateTime.now().subtract(const Duration(days: 90)));
    for (final k in _p.getKeys().toList()) {
      if (k.startsWith('log_') && k.substring(4).compareTo(cutKey) < 0) {
        _p.remove(k);
      }
    }
  }

  static Settings loadSettings() {
    final deviceLang = ui.PlatformDispatcher.instance.locale.languageCode;
    final actIndex = _p.getInt('activity') ?? Activity.normal.index;
    return Settings(
      weightKg: _p.getDouble('weight'),
      bottleMl: _p.getInt('bottle') ?? 750,
      activity: Activity.values[actIndex.clamp(0, Activity.values.length - 1).toInt()],
      wakeMin: _p.getInt('wake') ?? 390,
      sleepMin: _p.getInt('sleep') ?? 1350,
      remindersOn: _p.getBool('reminders') ?? true,
      intervalMin: _p.getInt('interval') ?? 0,
      lang: _p.getString('lang') ?? (deviceLang == 'ta' ? 'ta' : 'en'),
    );
  }

  static Future<void> saveSettings(Settings s) async {
    if (s.weightKg != null) await _p.setDouble('weight', s.weightKg!);
    await _p.setInt('bottle', s.bottleMl);
    await _p.setInt('activity', s.activity.index);
    await _p.setInt('wake', s.wakeMin);
    await _p.setInt('sleep', s.sleepMin);
    await _p.setBool('reminders', s.remindersOn);
    await _p.setInt('interval', s.intervalMin);
    await _p.setString('lang', s.lang);
  }

  static List<int> getLog(DateTime day) {
    final raw = _p.getStringList('log_${dateKey(day)}') ?? const <String>[];
    return raw.map((e) => int.tryParse(e) ?? 0).toList();
  }

  static int totalFor(DateTime day) => getLog(day).fold<int>(0, (a, b) => a + b);

  static Future<void> addDrink(DateTime day, int ml) async {
    final list = getLog(day)..add(ml);
    await _p.setStringList('log_${dateKey(day)}', list.map((e) => '$e').toList());
  }

  static Future<void> undoLast(DateTime day) async {
    final list = getLog(day);
    if (list.isEmpty) return;
    list.removeLast();
    await _p.setStringList('log_${dateKey(day)}', list.map((e) => '$e').toList());
  }
}
