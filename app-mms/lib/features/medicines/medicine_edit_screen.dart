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
      appBar: AppBar(title: Text(context.l.editMedicine)),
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
      context.showMessage(context.l.changesSaved);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleMedicine() async {
    final off = m.active;
    final l = context.l;
    if (off) {
      final ok = await confirmAction(
        context,
        title: l.switchOffTitle(m.name),
        message: l.switchOffMessage,
        confirmLabel: l.switchOff,
      );
      if (!ok || !mounted) return;
    }
    final done = await runWithProgress(context, () => ref.read(medicinesRepositoryProvider).toggle(m.id));
    if (done && mounted) {
      refreshFamilyData(ref);
      context.showMessage(off ? l.switchedOffMsg(m.name) : l.switchedOnMsg(m.name));
    }
  }

  Future<void> _deleteMedicine() async {
    final l = context.l;
    final ok = await confirmAction(
      context,
      title: l.deleteMedicineTitle(m.name),
      message: l.deleteMedicineMessage,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await runWithProgress(context, () => ref.read(medicinesRepositoryProvider).delete(m.id));
    if (done && mounted) {
      refreshFamilyData(ref);
      context.showMessage(l.deletedMsg(m.name));
      context.pop();
    }
  }

  Future<void> _toggleTime(Schedule s) async {
    final done = await runWithProgress(context, () => ref.read(medicinesRepositoryProvider).toggleTime(s.id));
    if (done && mounted) refreshFamilyData(ref);
  }

  Future<void> _deleteTime(Schedule s) async {
    final l = context.l;
    final ok = await confirmAction(
      context,
      title: l.deleteTimeTitle(Labels.clock(context, s.time)),
      message: l.deleteTimeMessage,
      confirmLabel: l.delete,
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
    final l = context.l;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!m.active) ...[
          NoticeBox(text: l.medicineOffNotice, tone: Tone.amber),
          const SizedBox(height: 16),
        ],
        if (_error != null && !_error!.isValidation) ...[
          NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _name,
          decoration: InputDecoration(labelText: l.medicineName, errorText: _error?.field('name')),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _strength,
          decoration: InputDecoration(labelText: l.strengthOptional, errorText: _error?.field('strength')),
        ),
        if (m.isInsulin) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _insulinType,
            decoration: InputDecoration(labelText: l.insulinTypeLabel, errorText: _error?.field('insulin_type')),
            items: [
              for (final e in Labels.insulinTypes(l).entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _insulinType = v),
          ),
        ],
        const SizedBox(height: 16),
        compartments.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text(errorMessage(context, e)),
          data: (list) => DropdownButtonFormField<int?>(
            initialValue: _slot == null || list.any((c) => c.number == _slot) ? _slot : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.compartment, errorText: _error?.field('slot')),
            items: [
              DropdownMenuItem<int?>(value: null, child: Text(l.noCompartment)),
              for (final c in list)
                DropdownMenuItem<int?>(
                  value: c.number,
                  child: Text(
                    '${context.n(c.number)} · ${c.label}${c.contents.isEmpty ? '' : ' (${c.contents.join(', ')})'}',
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
          decoration: InputDecoration(labelText: l.notesOptional, errorText: _error?.field('notes')),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: _busy
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l.saveChanges),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: l.doseTimes,
          trailing: TextButton.icon(
            onPressed: () => context.push('/medicine/${m.id}/times/new'),
            icon: const Icon(Icons.add),
            label: Text(l.addTimes),
          ),
          child: Column(
            children: [
              if (m.schedules.isEmpty) Text(l.noDoseTimes),
              for (final s in m.schedules)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    s.enabled ? Icons.alarm : Icons.alarm_off,
                    color: s.enabled ? AppColors.secondary : AppColors.gray,
                  ),
                  title: Text(
                    Labels.clock(context, s.time),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: s.enabled ? null : TextDecoration.lineThrough,
                    ),
                  ),
                  subtitle: Text([
                    Labels.doseText(context, s.doseText, s.insulinUnits),
                    s.daysLabel.isEmpty ? Labels.days(context, s.days) : s.daysLabel,
                    if (s.meal != 'any') Labels.meal(l, s.meal),
                    if (s.startDate != null || s.endDate != null)
                      '${s.startDate == null ? '…' : Labels.shortDate(context, s.startDate)} → '
                          '${s.endDate == null ? '…' : Labels.shortDate(context, s.endDate)}',
                  ].where((e) => e.isNotEmpty).join(' · ')),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') context.push('/medicine/${m.id}/times/${s.id}');
                      if (v == 'toggle') _toggleTime(s);
                      if (v == 'delete') _deleteTime(s);
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'edit', child: Text(l.edit)),
                      PopupMenuItem(value: 'toggle', child: Text(s.enabled ? l.switchOff : l.switchOn)),
                      PopupMenuItem(value: 'delete', child: Text(l.delete)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: l.stopMedicine,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.stopMedicineHelp,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _toggleMedicine,
                child: Text(m.active ? l.switchOff : l.switchOnAgain),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
                onPressed: _deleteMedicine,
                child: Text(l.delete),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
