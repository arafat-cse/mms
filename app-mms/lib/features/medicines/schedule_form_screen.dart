import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_exception.dart';
import '../../core/refresh.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../models/models.dart';
import 'medicines_data.dart';
import 'schedule_inputs.dart';

/// Add dose times to a medicine, or edit one dose time.
class ScheduleFormScreen extends ConsumerWidget {
  const ScheduleFormScreen({super.key, required this.medicineId, this.scheduleId});

  final int medicineId;
  final int? scheduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicine = ref.watch(medicineProvider(medicineId));
    return Scaffold(
      appBar: AppBar(title: Text(scheduleId == null ? context.l.addDoseTimes : context.l.editDoseTime)),
      body: AsyncView<Medicine>(
        value: medicine,
        onRetry: () => ref.invalidate(medicineProvider(medicineId)),
        builder: (m) {
          Schedule? schedule;
          if (scheduleId != null) {
            for (final s in m.schedules) {
              if (s.id == scheduleId) schedule = s;
            }
            if (schedule == null) {
              return EmptyState(icon: Icons.alarm_off, title: context.l.doseTimeRemoved);
            }
          }
          return _ScheduleForm(medicine: m, schedule: schedule);
        },
      ),
    );
  }
}

class _ScheduleForm extends ConsumerStatefulWidget {
  const _ScheduleForm({required this.medicine, this.schedule});

  final Medicine medicine;
  final Schedule? schedule;

  @override
  ConsumerState<_ScheduleForm> createState() => _ScheduleFormState();
}

class _ScheduleFormState extends ConsumerState<_ScheduleForm> {
  late List<String> _times = widget.schedule == null ? [] : [widget.schedule!.time];
  late Set<int> _days = widget.schedule == null ? {0, 1, 2, 3, 4, 5, 6} : widget.schedule!.days.toSet();
  late String _meal = widget.schedule?.meal ?? 'any';
  late String? _start = widget.schedule?.startDate;
  late String? _end = widget.schedule?.endDate;
  late final _doseText = TextEditingController(text: widget.schedule?.doseText);
  late final _units = TextEditingController(text: _unitsText(widget.schedule?.insulinUnits));
  bool _doseDefaultSet = false;

  static String _unitsText(double? u) {
    if (u == null) return '';
    return u == u.roundToDouble() ? u.toInt().toString() : u.toString();
  }
  ApiException? _error;
  String? _localError;
  bool _busy = false;

  bool get _insulin => widget.medicine.isInsulin;

  @override
  void dispose() {
    _doseText.dispose();
    _units.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l;
    String? problem;
    if (_times.isEmpty) problem = l.chooseATime;
    if (_days.isEmpty) problem = l.chooseOneDay;
    if (_insulin && double.tryParse(_units.text.replaceAll(',', '.')) == null) {
      problem = l.typeTheUnits;
    }
    if (!_insulin && _doseText.text.trim().isEmpty) problem = l.typeTheDose;
    setState(() => _localError = problem);
    if (problem != null) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    final body = <String, dynamic>{
      'days': (_days.toList()..sort()),
      'dose_text': _insulin ? null : _doseText.text.trim(),
      'insulin_units': _insulin ? double.tryParse(_units.text.replaceAll(',', '.')) : null,
      'meal': _meal,
      'start_date': _start,
      'end_date': _end,
    };
    final repo = ref.read(medicinesRepositoryProvider);
    try {
      if (widget.schedule == null) {
        await repo.addTimes(widget.medicine.id, {...body, 'times': _times});
      } else {
        await repo.updateTime(widget.schedule!.id, {...body, 'time': _times.first});
      }
      if (!mounted) return;
      refreshFamilyData(ref);
      context.showMessage(context.l.doseTimesSaved);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleSmall;
    final l = context.l;
    if (!_doseDefaultSet) {
      _doseDefaultSet = true;
      if (widget.schedule == null && !_insulin) _doseText.text = l.doseDefault;
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(widget.medicine.label, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        if (_error != null && !_error!.isValidation) ...[
          NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
          const SizedBox(height: 16),
        ],
        Text(widget.schedule == null ? l.times : l.time, style: titleStyle),
        const SizedBox(height: 8),
        TimesPicker(
          times: _times,
          single: widget.schedule != null,
          errorText: _error?.field('times') ?? _error?.field('time'),
          onChanged: (t) => setState(() => _times = t),
        ),
        const SizedBox(height: 16),
        Text(l.days, style: titleStyle),
        DaysPicker(days: _days, errorText: _error?.field('days'), onChanged: (d) => setState(() => _days = d)),
        const SizedBox(height: 16),
        if (_insulin)
          TextField(
            controller: _units,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            decoration: InputDecoration(
              labelText: l.insulinUnits,
              suffixText: l.unitsSuffix,
              errorText: _error?.field('insulin_units'),
            ),
          )
        else
          TextField(
            controller: _doseText,
            decoration: InputDecoration(labelText: l.dose, errorText: _error?.field('dose_text')),
          ),
        const SizedBox(height: 16),
        Text(l.meal, style: titleStyle),
        const SizedBox(height: 8),
        MealPicker(meal: _meal, onChanged: (m) => setState(() => _meal = m)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DateField(
                label: l.startOptional,
                value: _start,
                errorText: _error?.field('start_date'),
                onChanged: (v) => setState(() => _start = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DateField(
                label: l.endOptional,
                value: _end,
                errorText: _error?.field('end_date'),
                onChanged: (v) => setState(() => _end = v),
              ),
            ),
          ],
        ),
        if (_localError != null) ...[
          const SizedBox(height: 16),
          NoticeBox(text: _localError!, tone: Tone.amber),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: _busy
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l.save),
        ),
      ],
    );
  }
}
