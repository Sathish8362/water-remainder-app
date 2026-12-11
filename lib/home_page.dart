import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'calc.dart';
import 'reminders.dart';
import 'settings_page.dart';
import 'store.dart';
import 'strings.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late Settings _s;
  DateTime _today = DateTime.now();
  List<int> _log = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _s = Store.loadSettings();
    _log = Store.getLog(_today);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (_s.weightKg == null) {
        await _openSettings();
      } else {
        await Reminders.apply(_s); // keeps reminders fresh after app updates
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back after midnight must show the new day.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    setState(() {
      _s = Store.loadSettings();
      _today = DateTime.now();
      _log = Store.getLog(_today);
    });
  }

  Future<void> _openSettings() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SettingsPage(firstRun: _s.weightKg == null),
      ),
    );
    if (changed == true) _refresh();
  }

  Future<void> _add(int ml) async {
    await Store.addDrink(DateTime.now(), ml);
    _refresh();
  }

  Future<void> _undo() async {
    await Store.undoLast(DateTime.now());
    _refresh();
  }

  Future<void> _custom() async {
    final ctl = TextEditingController();
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('custom_title')),
        content: TextField(
          controller: ctl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(suffixText: S.t('ml')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(ctl.text.trim())),
            child: Text(S.t('add')),
          ),
        ],
      ),
    );
    ctl.dispose();
    if (value != null && value >= 50 && value <= 3000) {
      await _add(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final goal = _s.goalMl;
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('app_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: S.t('settings'),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: goal == null ? _setupCard() : _content(goal),
      ),
    );
  }

  Widget _setupCard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.water_drop, size: 56),
                const SizedBox(height: 12),
                Text(S.t('set_weight_first'), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _openSettings,
                  child: Text(S.t('set_up')),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _content(int goal) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final total = _log.fold<int>(0, (a, b) => a + b);
    final pct = (total / goal).clamp(0.0, 1.0).toDouble();
    final left = goal - total > 0 ? goal - total : 0;
    final bottle = _s.bottleMl;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 220,
                  height: 220,
                  child: CircularProgressIndicator(
                    value: pct,
                    strokeWidth: 14,
                    backgroundColor: cs.surfaceContainerHighest,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$total', style: tt.displayMedium),
                    Text('/ $goal ${S.t('ml')}', style: tt.titleMedium),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          S.t('left_line', {
            'ml': '$left',
            'b': bottlesText(bottlesFor(left, bottle)),
          }),
          textAlign: TextAlign.center,
          style: tt.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          S.t('goal_line', {
            'goal': '$goal',
            'w': _s.weightKg == null ? '' : _fmt(_s.weightKg!),
            'k': '${mlPerKgByActivity[_s.activity]}',
            'b': bottlesText(bottlesFor(goal, bottle)),
            'bottle': '$bottle',
          }),
          textAlign: TextAlign.center,
          style: tt.bodySmall,
        ),
        if (total >= goal) ...[
          const SizedBox(height: 12),
          Card(
            color: cs.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                S.t('goal_done'),
                textAlign: TextAlign.center,
                style: tt.titleMedium,
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => _add(bottle),
              icon: const Icon(Icons.water_drop),
              label: Text(S.t('add_bottle', {'ml': '$bottle'})),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _add(bottle ~/ 2),
              icon: const Icon(Icons.water_drop_outlined),
              label: Text(S.t('add_half', {'ml': '${bottle ~/ 2}'})),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _add(250),
              icon: const Icon(Icons.local_drink),
              label: Text(S.t('add_glass')),
            ),
            OutlinedButton.icon(
              onPressed: _custom,
              icon: const Icon(Icons.edit),
              label: Text(S.t('add_other')),
            ),
          ],
        ),
        if (_log.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _undo,
              icon: const Icon(Icons.undo),
              label: Text(S.t('undo', {'ml': '${_log.last}'})),
            ),
          ),
        const SizedBox(height: 20),
        Text(S.t('history'), style: tt.titleMedium),
        const SizedBox(height: 8),
        _history(goal, cs),
        const SizedBox(height: 20),
        Text(S.t('note'), style: tt.bodySmall),
        const SizedBox(height: 8),
        Text(S.t('battery_tip'), style: tt.bodySmall),
      ],
    );
  }

  Widget _history(int goal, ColorScheme cs) {
    final days = List<DateTime>.generate(
      7,
      (i) => _today.subtract(Duration(days: 6 - i)),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: days.map((d) {
        final ml = Store.totalFor(d);
        final f = (ml / goal).clamp(0.0, 1.0).toDouble();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$ml', style: const TextStyle(fontSize: 11)),
            const SizedBox(height: 4),
            Container(
              width: 24,
              height: 6 + 74 * f,
              decoration: BoxDecoration(
                color: f >= 1 ? cs.primary : cs.primaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 4),
            Text(S.weekday(d.weekday), style: const TextStyle(fontSize: 11)),
          ],
        );
      }).toList(),
    );
  }

  String _fmt(double v) => v % 1 == 0 ? v.toInt().toString() : v.toString();
}
