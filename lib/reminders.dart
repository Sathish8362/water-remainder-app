import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'calc.dart';
import 'store.dart';
import 'strings.dart';

/// Daily repeating local notifications. They are scheduled on the phone itself,
/// so reminders work with no internet and survive a phone restart.
class Reminders {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationDetails _android = AndroidNotificationDetails(
    'water_reminders',
    'Water reminders',
    channelDescription: 'Reminders to drink water',
    importance: Importance.high,
    priority: Priority.high,
    icon: 'ic_notification',
  );

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    // This app is made for India, so reminders follow Indian Standard Time.
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    );
    await _plugin.initialize(settings);
  }

  /// Asks for the Android 13+ notification permission. Returns true if allowed.
  static Future<bool> requestPermission() async {
    final impl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await impl?.requestNotificationsPermission();
    return granted ?? false;
  }

  /// Cancels old reminders and schedules new ones from the current settings.
  static Future<void> apply(Settings s) async {
    await _plugin.cancelAll();
    final goal = s.goalMl;
    if (!s.remindersOn || goal == null) return;

    final plan = planReminders(
      wakeMin: s.wakeMin,
      sleepMin: s.sleepMin,
      goalMl: goal,
      bottleMl: s.bottleMl,
      intervalMin: s.intervalMin,
    );
    final title = S.t('notif_title');
    final body = S.t('notif_body', {'ml': '${plan.perReminderMl}'});

    for (var i = 0; i < plan.minutes.length; i++) {
      await _plugin.zonedSchedule(
        100 + i,
        title,
        body,
        _nextInstance(plan.minutes[i]),
        const NotificationDetails(android: _android),
        // Inexact = no special "alarms" permission needed; may be a few minutes late.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  static tz.TZDateTime _nextInstance(int minutes) {
    final now = tz.TZDateTime.now(tz.local);
    var t = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    if (t.isBefore(now)) {
      t = t.add(const Duration(days: 1));
    }
    return t;
  }
}
