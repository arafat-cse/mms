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
import 'boxes_data.dart';

class BoxSettingsScreen extends ConsumerWidget {
  const BoxSettingsScreen({super.key, required this.boxId});

  final int boxId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = ref.watch(boxProvider(boxId));
    final zones = ref.watch(timezonesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l.boxSettings)),
      body: AsyncView<Box>(
        value: box,
        onRetry: () => ref.invalidate(boxProvider(boxId)),
        builder: (b) => AsyncView<List<TimezoneOption>>(
          value: zones,
          onRetry: () => ref.invalidate(timezonesProvider),
          builder: (z) => _SettingsForm(box: b, zones: z),
        ),
      ),
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.box, required this.zones});

  final Box box;
  final List<TimezoneOption> zones;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late final s = widget.box.settings;
  late int _tz = s.tzOffsetMin;
  late final _snooze = TextEditingController(text: '${s.snoozeMinutes}');
  late final _missed = TextEditingController(text: '${s.missedAfterMinutes}');
  late final _sync = TextEditingController(text: '${s.syncIntervalSec}');
  late bool _buzzer = s.buzzerEnabled;
  late bool _tempMonitor = s.tempMonitor;
  late final _tempMin = TextEditingController(text: s.tempMin?.toString() ?? '2');
  late final _tempMax = TextEditingController(text: s.tempMax?.toString() ?? '8');
  late final List<TextEditingController> _labels = [
    for (var i = 0; i < widget.box.brief.slotCount; i++)
      TextEditingController(text: i < widget.box.slotLabels.length ? widget.box.slotLabels[i] : ''),
  ];
  ApiException? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_snooze, _missed, _sync, _tempMin, _tempMax, ..._labels]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(boxesRepositoryProvider).update(widget.box.id, {
        'tz_offset_min': _tz,
        'snooze_minutes': int.tryParse(_snooze.text),
        'missed_after_minutes': int.tryParse(_missed.text),
        'sync_interval_sec': int.tryParse(_sync.text),
        'buzzer_enabled': _buzzer,
        'temp_monitor': _tempMonitor,
        'temp_min': double.tryParse(_tempMin.text.replaceAll(',', '.')),
        'temp_max': double.tryParse(_tempMax.text.replaceAll(',', '.')),
        'slot_labels': [for (final c in _labels) c.text.trim()],
      });
      if (!mounted) return;
      refreshFamilyData(ref);
      context.showMessage(context.l.settingsSaved);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _number(TextEditingController c, String label, String field, {String? suffix, String? helper, bool decimal = false}) {
    return TextField(
      controller: c,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal, signed: decimal),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(decimal ? r'[-0-9.,]' : r'[0-9]'))],
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        helperText: helper,
        helperMaxLines: 2,
        errorText: _error?.field(field),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final zones = [...widget.zones];
    if (!zones.any((z) => z.offsetMin == _tz)) {
      // An offset set by the company that is not in the list is kept.
      zones.insert(0, TimezoneOption(_tz, l.currentOffset(context.n(_tz))));
    }
    final title = Theme.of(context).textTheme.titleSmall;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(widget.box.brief.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        if (_error != null && !_error!.isValidation) ...[
          NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
          const SizedBox(height: 16),
        ],
        DropdownButtonFormField<int>(
          initialValue: _tz,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.timezone, errorText: _error?.field('tz_offset_min')),
          items: [
            for (final z in zones)
              DropdownMenuItem(value: z.offsetMin, child: Text(z.label, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setState(() => _tz = v ?? _tz),
        ),
        const SizedBox(height: 16),
        _number(_snooze, l.snooze, 'snooze_minutes', suffix: l.minutes, helper: l.snoozeHelp),
        const SizedBox(height: 16),
        _number(
          _missed,
          l.missedAfter,
          'missed_after_minutes',
          suffix: l.minutes,
          helper: l.missedHelp,
        ),
        const SizedBox(height: 16),
        _number(_sync, l.checkIn, 'sync_interval_sec', suffix: l.seconds, helper: l.checkInHelp),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.buzzer),
          subtitle: Text(l.buzzerHelp),
          value: _buzzer,
          onChanged: (v) => setState(() => _buzzer = v),
        ),
        const Divider(),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.watchTemp),
          subtitle: Text(l.watchTempHelp),
          value: _tempMonitor,
          onChanged: (v) => setState(() => _tempMonitor = v),
        ),
        if (_tempMonitor)
          Row(
            children: [
              Expanded(child: _number(_tempMin, l.lowestSafe, 'temp_min', suffix: '°C', decimal: true)),
              const SizedBox(width: 12),
              Expanded(child: _number(_tempMax, l.highestSafe, 'temp_max', suffix: '°C', decimal: true)),
            ],
          ),
        const Divider(height: 32),
        Text(l.compartmentNames, style: title),
        const SizedBox(height: 4),
        Text(
          l.compartmentNamesHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < _labels.length; i++) ...[
          TextField(
            controller: _labels[i],
            decoration: InputDecoration(
              labelText: l.compartmentN(context.n(i + 1)),
              prefixIcon: Padding(
                padding: const EdgeInsets.all(10),
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.slot,
                  child: Text(context.n(i + 1), style: const TextStyle(color: Colors.black, fontSize: 12)),
                ),
              ),
              errorText: _error?.field('slot_labels.$i'),
            ),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: _busy
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l.saveSettings),
        ),
      ],
    );
  }
}
