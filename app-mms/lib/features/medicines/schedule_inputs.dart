import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';

/// Quick time buttons (same as the website) + any time, as removable chips.
class TimesPicker extends StatelessWidget {
  const TimesPicker({
    super.key,
    required this.times,
    required this.onChanged,
    this.single = false,
    this.errorText,
  });

  final List<String> times;
  final ValueChanged<List<String>> onChanged;

  /// Editing one dose time: picking replaces the time.
  final bool single;
  final String? errorText;



  void _add(String time) {
    if (single) {
      onChanged([time]);
      return;
    }
    if (times.contains(time) || times.length >= 12) return;
    onChanged([...times, time]..sort());
  }

  Future<void> _pick(BuildContext context) async {
    final initial = times.isNotEmpty ? times.last : '08:00';
    final parts = initial.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      ),
    );
    if (picked != null) _add(Labels.hm(picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final quick = {l.morning: '08:00', l.noon: '13:00', l.evening: '20:00', l.night: '22:00'};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in quick.entries)
              OutlinedButton(
                onPressed: () => _add(e.value),
                child: Text('${e.key} ${Labels.clock(context, e.value)}'),
              ),
            FilledButton.tonalIcon(
              onPressed: () => _pick(context),
              icon: const Icon(Icons.schedule),
              label: Text(single ? l.chooseTime : l.otherTime),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (times.isEmpty)
          Text(l.noTimeYet, style: Theme.of(context).textTheme.bodySmall)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in times)
                InputChip(
                  avatar: const Icon(Icons.alarm, size: 18),
                  label: Text(Labels.clock(context, t), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  onDeleted: single ? null : () => onChanged([...times]..remove(t)),
                ),
            ],
          ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(errorText!, style: const TextStyle(color: AppColors.red)),
          ),
      ],
    );
  }
}

/// "Every day" + 7 day buttons. Days are 0 = Sunday … 6 = Saturday.
class DaysPicker extends StatelessWidget {
  const DaysPicker({super.key, required this.days, required this.onChanged, this.errorText});

  final Set<int> days;
  final ValueChanged<Set<int>> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final everyDay = days.length == 7;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l.everyDay),
          value: everyDay,
          onChanged: (v) => onChanged(v ? {0, 1, 2, 3, 4, 5, 6} : <int>{}),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var d = 0; d < 7; d++)
              FilterChip(
                label: Text(Labels.dayShort(context.l)[d]),
                selected: days.contains(d),
                onSelected: (on) {
                  final next = {...days};
                  on ? next.add(d) : next.remove(d);
                  onChanged(next);
                },
              ),
          ],
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(errorText!, style: const TextStyle(color: AppColors.red)),
          ),
      ],
    );
  }
}

class MealPicker extends StatelessWidget {
  const MealPicker({super.key, required this.meal, required this.onChanged});

  final String meal;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: [
        for (final e in Labels.meals(context.l).entries) ButtonSegment(value: e.key, label: Text(e.value)),
      ],
      selected: {meal},
      onSelectionChanged: (s) => onChanged(s.first),
      showSelectedIcon: false,
    );
  }
}

/// Optional date with a clear button. Value is "YYYY-MM-DD" or null.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(value ?? '') ?? now,
          firstDate: DateTime(now.year - 2),
          lastDate: DateTime(now.year + 5),
        );
        if (picked != null) onChanged(Labels.ymd(picked));
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          suffixIcon: value == null
              ? const Icon(Icons.calendar_today, size: 20)
              : IconButton(icon: const Icon(Icons.clear), onPressed: () => onChanged(null)),
        ),
        child: Text(value == null ? context.l.notSet : Labels.niceDate(context, value!)),
      ),
    );
  }
}
