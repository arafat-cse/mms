import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_exception.dart';
import '../../core/refresh.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../models/models.dart';
import '../members/members_data.dart';
import 'medicines_data.dart';

/// Edit a medicine, its dose times, switch it off or delete it.
class MedicineEditScreen extends ConsumerWidget {
  const MedicineEditScreen({super.key, required this.medicineId});

  final int medicineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicine = ref.watch(medicineProvider(medicineId));
    return Scaffold(
      appBar: AppBar(title: const Text('Edit medicine')),
      body: AsyncView<Medicine>(
        value: medicine,
        onRetry: () => ref.invalidate(medicineProvider(medicineId)),
        builder: (m) => _EditBody(key: ValueKey(m.id), medicine: m),
      ),
    );
  }
}

class _EditBody extends ConsumerStatefulWidget {
  const _EditBody({super.key, required this.medicine});

  final Medicine medicine;

  @override
  ConsumerState<_EditBody> createState() => _EditBodyState();
}

class _EditBodyState extends ConsumerState<_EditBody> {
  late final _name = TextEditingController(text: widget.medicine.name);
  late final _strength = TextEditingController(text: widget.medicine.strength);
  late final _notes = TextEditingController(text: widget.medicine.notes);
  late String? _insulinType = widget.medicine.insulinType;
  late int? _slot = widget.medicine.slot;
  ApiException? _error;
  bool _busy = false;

  Medicine get m => widget.medicine;

  @override
  void dispose() {
    _name.dispose();
    _strength.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(medicinesRepositoryProvider).update(m.id, {
        'name': _name.text.trim(),
        'strength': _strength.text.trim(),
        'insulin_type': m.isInsulin ? _insulinType : null,
        'notes': _notes.text.trim(),
        'slot': _slot,
      });
      if (!mounted) return;
      refreshFamilyData(ref);
      context.showMessage('Changes saved.');
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleMedicine() async {
    final off = m.active;
    if (off) {
      final ok = await confirmAction(
        context,
        title: 'Switch off ${m.name}?',
        message: 'The box stops reminding. The history stays. You can switch it on again later.',
        confirmLabel: 'Switch off',
      );
      if (!ok || !mounted) return;
    }
    final done = await runWithProgress(context, () => ref.read(medicinesRepositoryProvider).toggle(m.id));
    if (done && mounted) {
      refreshFamilyData(ref);
      context.showMessage(off ? '${m.name} was switched off.' : '${m.name} was switched on.');
    }
  }

  Future<void> _deleteMedicine() async {
    final ok = await confirmAction(
      context,
      title: 'Delete ${m.name}?',
      message: 'This deletes the medicine, its dose times AND its history. '
          'To keep the history, use "Switch off" instead.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await runWithProgress(context, () => ref.read(medicinesRepositoryProvider).delete(m.id));
    if (done && mounted) {
      refreshFamilyData(ref);
      context.showMessage('${m.name} was deleted.');
      context.pop();
    }
  }

  Future<void> _toggleTime(Schedule s) async {
    final done = await runWithProgress(context, () => ref.read(medicinesRepositoryProvider).toggleTime(s.id));
    if (done && mounted) refreshFamilyData(ref);
  }

  Future<void> _deleteTime(Schedule s) async {
    final ok = await confirmAction(
      context,
      title: 'Delete the ${s.time} dose time?',
      message: 'Its history is deleted too. To keep it, switch the time off instead.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await runWithProgress(context, () => ref.read(medicinesRepositoryProvider).deleteTime(s.id));
    if (done && mounted) refreshFamilyData(ref);
  }

  @override
  Widget build(BuildContext context) {
    final compartments = ref.watch(compartmentsProvider(m.memberId));
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!m.active) ...[
          const NoticeBox(text: 'This medicine is switched off. The box does not remind for it.', tone: Tone.amber),
          const SizedBox(height: 16),
        ],
        if (_error != null && !_error!.isValidation) ...[
          NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _name,
          decoration: InputDecoration(labelText: 'Medicine name', errorText: _error?.field('name')),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _strength,
          decoration: InputDecoration(labelText: 'Strength (optional)', errorText: _error?.field('strength')),
        ),
        if (m.isInsulin) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _insulinType,
            decoration: InputDecoration(labelText: 'Insulin type', errorText: _error?.field('insulin_type')),
            items: [
              for (final e in Labels.insulinTypes.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _insulinType = v),
          ),
        ],
        const SizedBox(height: 16),
        compartments.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text(errorText(e)),
          data: (list) => DropdownButtonFormField<int?>(
            initialValue: _slot == null || list.any((c) => c.number == _slot) ? _slot : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: 'Compartment', errorText: _error?.field('slot')),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('No compartment')),
              for (final c in list)
                DropdownMenuItem<int?>(
                  value: c.number,
                  child: Text(
                    '${c.number} · ${c.label}${c.contents.isEmpty ? '' : ' (${c.contents.join(', ')})'}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _slot = v),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _notes,
          maxLines: 2,
          decoration: InputDecoration(labelText: 'Notes (optional)', errorText: _error?.field('notes')),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: _busy
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save changes'),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: 'Dose times',
          trailing: TextButton.icon(
            onPressed: () => context.push('/medicine/${m.id}/times/new'),
            icon: const Icon(Icons.add),
            label: const Text('Add times'),
          ),
          child: Column(
            children: [
              if (m.schedules.isEmpty) const Text('No dose times yet.'),
              for (final s in m.schedules)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    s.enabled ? Icons.alarm : Icons.alarm_off,
                    color: s.enabled ? AppColors.secondary : AppColors.gray,
                  ),
                  title: Text(
                    s.time,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: s.enabled ? null : TextDecoration.lineThrough,
                    ),
                  ),
                  subtitle: Text([
                    Labels.doseText(s.doseText, s.insulinUnits),
                    s.daysLabel.isEmpty ? Labels.days(s.days) : s.daysLabel,
                    if (s.meal != 'any') Labels.meal(s.meal),
                    if (s.startDate != null || s.endDate != null) '${s.startDate ?? '…'} → ${s.endDate ?? '…'}',
                  ].where((e) => e.isNotEmpty).join(' · ')),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') context.push('/medicine/${m.id}/times/${s.id}');
                      if (v == 'toggle') _toggleTime(s);
                      if (v == 'delete') _deleteTime(s);
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'toggle', child: Text(s.enabled ? 'Switch off' : 'Switch on')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: 'Stop this medicine',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Switch off keeps the history. Delete removes the medicine and its history for good.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _toggleMedicine,
                child: Text(m.active ? 'Switch off' : 'Switch on again'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
                onPressed: _deleteMedicine,
                child: const Text('Delete'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
