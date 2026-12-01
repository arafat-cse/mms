import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/refresh.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../models/models.dart';
import 'diabetes_data.dart';

/// Add or edit a glucose reading in a bottom sheet. Shows the website's safety note if one comes back.
Future<void> showGlucoseForm(BuildContext context, {required int memberId, GlucoseReading? reading}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _GlucoseForm(memberId: memberId, reading: reading),
    ),
  );
}

class _GlucoseForm extends ConsumerStatefulWidget {
  const _GlucoseForm({required this.memberId, this.reading});

  final int memberId;
  final GlucoseReading? reading;

  @override
  ConsumerState<_GlucoseForm> createState() => _GlucoseFormState();
}

class _GlucoseFormState extends ConsumerState<_GlucoseForm> {
  late final _value = TextEditingController(text: widget.reading?.valueMgdl.toString());
  late final _note = TextEditingController(text: widget.reading?.note);
  late String _context = widget.reading?.context ?? 'fasting';
  // The time is typed in the member's box time; a phone in the same country shows the same clock.
  late DateTime _when = widget.reading == null
      ? DateTime.now()
      : DateTime.tryParse('${widget.reading!.localDate}T${widget.reading!.localTime}') ?? DateTime.now();
  ApiException? _error;
  bool _busy = false;

  @override
  void dispose() {
    _value.dispose();
    _note.dispose();
    super.dispose();
  }

  String get _whenText =>
      '${Labels.ymd(_when)} ${Labels.hm(_when.hour, _when.minute)}';

  Future<void> _pickWhen() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: DateTime(_when.year - 2),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      ),
    );
    if (time == null) return;
    setState(() => _when = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _save() async {
    final value = int.tryParse(_value.text);
    if (value == null) {
      setState(() => _error = ApiException(
            message: context.l.typeGlucose,
            statusCode: 422,
            errors: {'value_mgdl': [context.l.typeGlucose]},
          ));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(diabetesRepositoryProvider).saveReading(
        memberId: widget.memberId,
        readingId: widget.reading?.id,
        body: {
          'value_mgdl': value,
          'context': _context,
          'measured_at': _whenText,
          'note': _note.text.trim(),
        },
      );
      if (!mounted) return;
      refreshFamilyData(ref);
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final l = context.l;
      final shown = context.n(result.reading.valueMgdl);
      navigator.pop();
      if (result.safetyNote != null) {
        await showDialog<void>(
          context: navigator.context,
          builder: (context) => AlertDialog(
            icon: const Icon(Icons.warning_amber_rounded, color: AppColors.red, size: 40),
            title: Text(l.readingSaved(shown)),
            content: Text(result.safetyNote!),
            actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.ok))],
          ),
        );
      } else {
        messenger.showSnackBar(SnackBar(content: Text(l.readingSaved(shown))));
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.reading == null ? l.addReading : l.editReading,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (_error != null && !_error!.isValidation) ...[
            NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _value,
            autofocus: widget.reading == null,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              labelText: l.glucose,
              suffixText: 'mg/dL',
              errorText: _error?.field('value_mgdl'),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _context,
            decoration: InputDecoration(labelText: l.whenMeasured, errorText: _error?.field('context')),
            items: [
              for (final e in Labels.glucoseContexts(l).entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _context = v ?? _context),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pickWhen,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l.dateTime,
                suffixIcon: const Icon(Icons.edit_calendar),
                errorText: _error?.field('measured_at'),
              ),
              child: Text('${context.n(Labels.ymd(_when))} ${Labels.clock(context, Labels.hm(_when.hour, _when.minute))}'),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: l.noteOptional, errorText: _error?.field('note')),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l.saveReading),
          ),
        ],
      ),
    );
  }
}
