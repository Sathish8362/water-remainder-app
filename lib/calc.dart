// Pure Dart logic (no Flutter imports) so it is easy to test.

enum Activity { low, normal, high }

/// Millilitres of water per kg of body weight, by activity level.
/// 30-35 ml/kg is a common general guideline; "high" adds more for
/// exercise or hot, sweaty work.
const Map<Activity, int> mlPerKgByActivity = {
  Activity.low: 30,
  Activity.normal: 35,
  Activity.high: 40,
};

const int minGoalMl = 1500;
const int maxGoalMl = 4500;

/// Daily water goal in ml, rounded to the nearest 50 ml and kept in a sane range.
int dailyGoalMl(double weightKg, Activity activity) {
  final raw = weightKg * mlPerKgByActivity[activity]!;
  final rounded = (raw / 50).round() * 50;
  return rounded.clamp(minGoalMl, maxGoalMl).toInt();
}

double bottlesFor(int ml, int bottleMl) => ml / bottleMl;

String bottlesText(double bottles) => bottles.toStringAsFixed(1);

class ReminderPlan {
  const ReminderPlan(this.minutes, this.perReminderMl);

  /// Reminder times as minutes since midnight.
  final List<int> minutes;

  /// Suggested amount to drink at each reminder, in ml.
  final int perReminderMl;
}

/// Spreads reminders between wake-up and sleep time.
/// [intervalMin] == 0 means "automatic": about half a bottle per reminder.
ReminderPlan planReminders({
  required int wakeMin,
  required int sleepMin,
  required int goalMl,
  required int bottleMl,
  int intervalMin = 0,
}) {
  var span = sleepMin - wakeMin;
  if (span <= 0) span += 1440; // sleep time is after midnight
  if (span < 240) span = 240; // always assume at least 4 hours awake

  var interval = intervalMin;
  if (interval <= 0) {
    final halfBottle = bottleMl / 2;
    final drinks = (goalMl / halfBottle).ceil();
    interval = (span / (drinks + 1)).round().clamp(45, 180).toInt();
  }

  final times = <int>[];
  // Stop 30 minutes before bedtime so the last reminder is not at night.
  for (var offset = interval; offset <= span - 30; offset += interval) {
    times.add((wakeMin + offset) % 1440);
    if (times.length >= 24) break;
  }
  if (times.isEmpty) {
    times.add((wakeMin + span ~/ 2) % 1440);
  }

  final perMl = ((goalMl / times.length) / 50).ceil() * 50;
  return ReminderPlan(times, perMl);
}

String formatTime(int minutes) {
  final h24 = (minutes ~/ 60) % 24;
  final mm = minutes % 60;
  final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  final suffix = h24 < 12 ? 'AM' : 'PM';
  return '$h12:${mm.toString().padLeft(2, '0')} $suffix';
}

String dateKey(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}
