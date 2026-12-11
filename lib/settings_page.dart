import 'package:flutter/material.dart';

import 'calc.dart';
import 'reminders.dart';
import 'store.dart';
import 'strings.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.firstRun = false});

  final bool firstRun;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Settings _s;
  final TextEditingController _weightCtl = TextEditingController();
  final TextEditingController _bottleCtl = TextEditingController();
  String? _error;

  static const List<int> _intervals = [0, 60, 90, 120, 180];

  @override
  void initState() {
    super.initState();
    _s = Store.loadSettings();
    final w = _s.weightKg;
    _weightCtl.text = w == null ? '' : (w % 1 == 0 ? '${w.toInt()}' : '$w');
    _bottleCtl.text = '${_s.bottleMl}';
  }

  @override
  void dispose() {
    _weightCtl.dispose();
    _bottleCtl.dispose();
    super.dispose();
  }

  double? _parseWeight() =>
      double.tryParse(_weightCtl.text.trim().replaceAll(',', '.'));

  int? _parseBottle() => int.tryParse(_bottleCtl.text.trim());

  Future<void> _pickTime(bool wake) async {
    final cur = wake ? _s.wakeMin : _s.sleepMin;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: cur ~/ 60, minute: cur % 60),
    );
    if (t == null) return;
    setState(() {
      final m = t.hour * 60 + t.minute;
      if (wake) {
        _s.wakeMin = m;
      } else {
        _s.sleepMin = m;
      }
    });
  }

  Future<void> _save() async {
    final w = _parseWeight();
    final b = _parseBottle();
    if (w == null || w < 20 || w > 200) {
      setState(() => _error = S.t('weight_error'));
      return;
    }
    if (b == null || b < 200 || b > 3000) {
      setState(() => _error = S.t('bottle_error'));
      return;
    }
    _s.weightKg = w;
    _s.bottleMl = b;
    await Store.saveSettings(_s);
    S.lang.value = _s.lang;

    var denied = false;
    if (_s.remindersOn) {
      denied = !(await Reminders.requestPermission());
    }
    await Reminders.apply(_s);

    if (!mounted) return;
    if (denied) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('perm_denied'))));
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(S.t('settings'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _weightCtl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: S.t('weight'),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bottleCtl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: S.t('bottle_size'),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            Text(S.t('activity'), style: tt.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(S.t('act_low'), _s.activity == Activity.low,
                    () => setState(() => _s.activity = Activity.low)),
                _chip(S.t('act_normal'), _s.activity == Activity.normal,
                    () => setState(() => _s.activity = Activity.normal)),
                _chip(S.t('act_high'), _s.activity == Activity.high,
                    () => setState(() => _s.activity = Activity.high)),
              ],
            ),
            const SizedBox(height: 12),
            _preview(),
            const Divider(height: 32),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(S.t('reminders')),
              value: _s.remindersOn,
              onChanged: (v) => setState(() => _s.remindersOn = v),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(S.t('wake')),
              trailing: Text(formatTime(_s.wakeMin), style: tt.titleMedium),
              onTap: () => _pickTime(true),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(S.t('sleep')),
              trailing: Text(formatTime(_s.sleepMin), style: tt.titleMedium),
              onTap: () => _pickTime(false),
            ),
            const SizedBox(height: 8),
            Text(S.t('interval'), style: tt.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _intervals.map((n) {
                final label =
                    n == 0 ? S.t('auto') : S.t('min_fmt', {'n': '$n'});
                return _chip(label, _s.intervalMin == n,
                    () => setState(() => _s.intervalMin = n));
              }).toList(),
            ),
            const Divider(height: 32),
            Text(S.t('language'), style: tt.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _chip('English', _s.lang == 'en', () {
                  setState(() => _s.lang = 'en');
                  S.lang.value = 'en';
                }),
                _chip('தமிழ்', _s.lang == 'ta', () {
                  setState(() => _s.lang = 'ta');
                  S.lang.value = 'ta';
                }),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: Text(S.t('save'))),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  Widget _preview() {
    final w = _parseWeight();
    final b = _parseBottle();
    if (w == null || w < 20 || w > 200 || b == null || b < 200 || b > 3000) {
      return const SizedBox.shrink();
    }
    final goal = dailyGoalMl(w, _s.activity);
    final plan = planReminders(
      wakeMin: _s.wakeMin,
      sleepMin: _s.sleepMin,
      goalMl: goal,
      bottleMl: b,
      intervalMin: _s.intervalMin,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.t('preview_goal', {
                'goal': '$goal',
                'b': bottlesText(bottlesFor(goal, b)),
                'bottle': '$b',
              }),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(S.t('preview_rem', {
              'n': '${plan.minutes.length}',
              'ml': '${plan.perReminderMl}',
            })),
          ],
        ),
      ),
    );
  }
}
