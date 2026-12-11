import 'package:flutter_test/flutter_test.dart';
import 'package:water_reminder/calc.dart';

void main() {
  test('70 kg normal activity gives 2450 ml (about 3.3 bottles of 750 ml)', () {
    final goal = dailyGoalMl(70, Activity.normal);
    expect(goal, 2450);
    expect(bottlesText(bottlesFor(goal, 750)), '3.3');
  });

  test('goal is clamped to a safe range', () {
    expect(dailyGoalMl(30, Activity.low), 1500);
    expect(dailyGoalMl(200, Activity.high), 4500);
  });

  test('automatic plan covers the goal and stays before bedtime', () {
    final plan = planReminders(
        wakeMin: 7 * 60, sleepMin: 23 * 60, goalMl: 2450, bottleMl: 750);
    expect(plan.minutes.length, 7);
    expect(plan.perReminderMl * plan.minutes.length >= 2450, isTrue);
    expect(plan.minutes.first, 9 * 60);
    expect(plan.minutes.last, 21 * 60);
  });

  test('sleep time after midnight still works', () {
    final plan = planReminders(
        wakeMin: 8 * 60, sleepMin: 30, goalMl: 2000, bottleMl: 750);
    expect(plan.minutes.isNotEmpty, isTrue);
  });

  test('time and date formatting', () {
    expect(formatTime(0), '12:00 AM');
    expect(formatTime(13 * 60 + 5), '1:05 PM');
    expect(dateKey(DateTime(2026, 3, 7)), '2026-03-07');
  });
}
