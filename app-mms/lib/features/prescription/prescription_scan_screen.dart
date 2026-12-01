
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_exception.dart';
import '../../core/refresh.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../medicines/medicines_data.dart';
import '../medicines/schedule_inputs.dart';
import '../members/members_data.dart';
import 'prescription_data.dart';

enum _Step { member, photo, reading, review }

/// Photo of a prescription → medicines the family checks → added to the member's box.
/// Nothing is saved until the family presses "Add".
class PrescriptionScanScreen extends ConsumerStatefulWidget {
  const PrescriptionScanScreen({super.key, this.memberId});

  final int? memberId;

  @override
  ConsumerState<PrescriptionScanScreen> createState() => _PrescriptionScanScreenState();
}

class _PrescriptionScanScreenState extends ConsumerState<PrescriptionScanScreen> {
  static const _consentKey = 'smartmms_scan_consent_v1';

  late _Step _step = widget.memberId == null ? _Step.member : _Step.photo;
  late int? _memberId = widget.memberId;
  Uint8List? _photo;
  ScanResult? _result;
  final List<DraftMedicine> _drafts = [];
  final Map<String, String> _clock = Map.of(defaultClock);
  final Map<String, int> _slots = {};
  bool _saving = false;

  Member? _member(List<Member> members) {
    for (final m in members) {
      if (m.id == _memberId) return m;
    }
    return null;
  }

  Future<bool> _consent() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_consentKey) ?? false) return true;
    if (!mounted) return false;
    final l = context.l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.privacy_tip_outlined, size: 36),
        title: Text(l.scanConsentTitle),
        content: Text(l.scanConsentText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.iUnderstand)),
        ],
      ),
    );
    if (ok ?? false) await prefs.setBool(_consentKey, true);
    return ok ?? false;
  }

  Future<void> _takePhoto(ImageSource source) async {
    if (!await _consent()) return;
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _photo = bytes;
      _step = _Step.reading;
    });
    await _read();
  }

  Future<void> _read() async {
    try {
      final result = await ref.read(prescriptionRepositoryProvider).scan(_memberId!, _photo!);
      if (!mounted) return;
      setState(() {
        _result = result;
        _drafts
          ..clear()
          ..addAll(result.medicines);
        _slots
          ..clear()
          ..addAll(result.suggestedSlots);
        _step = _Step.review;
      });
    } catch (e) {
      if (!mounted) return;
      context.showError(e);
      setState(() => _step = _Step.photo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final members = ref.watch(membersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(_step == _Step.review ? l.checkTitle : l.scanPrescription)),
      body: AsyncView<List<Member>>(
        value: members,
        onRetry: () => ref.invalidate(membersProvider),
        builder: (list) {
          final member = _member(list);
          return switch (_step) {
            _Step.member => _MemberPicker(
                members: list,
                onPick: (m) => setState(() {
                  _memberId = m.id;
                  _step = _Step.photo;
                }),
              ),
            _Step.photo => _PhotoStep(member: member, onTake: _takePhoto),
            _Step.reading => _ReadingStep(photo: _photo!),
            _Step.review => _review(context, member),
          };
        },
      ),
    );
  }

  // ------------------------------------------------------------------ review

  Widget _review(BuildContext context, Member? member) {
    final l = context.l;
    final result = _result!;
    final hasBox = member?.box != null;
    final chosen = _drafts.where((d) => d.include).length;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => _zoom(context),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(_photo!, width: 96, height: 128, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (member != null) Text(member.name, style: Theme.of(context).textTheme.titleMedium),
                        Text(l.tapToZoom, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => setState(() => _step = _Step.photo),
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: Text(l.retakePhoto),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (result.manual)
                NoticeBox(text: result.problem!, tone: Tone.amber, icon: Icons.edit_note)
              else
                NoticeBox(
                  text: result.warnings.isEmpty ? l.checkEvery : result.warnings.join('\n'),
                  tone: Tone.amber,
                  icon: Icons.fact_check_outlined,
                ),
              const SizedBox(height: 16),
              _ClockRow(clock: _clock, onChanged: () => setState(() {})),
              if (hasBox) ...[
                const SizedBox(height: 12),
                _CompartmentRow(memberId: member!.id, slots: _slots, onChanged: () => setState(() {})),
              ],
              const SizedBox(height: 16),
              if (_drafts.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(l.noMedicinesFound),
                ),
              for (final d in _drafts)
                _DraftCard(
                  key: ObjectKey(d),
                  draft: d,
                  onChanged: () => setState(() {}),
                  onRemove: d.byHand ? () => setState(() => _drafts.remove(d)) : null,
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => setState(() => _drafts.add(DraftMedicine(byHand: true, amounts: {'morning': '1'}))),
                icon: const Icon(Icons.add),
                label: Text(l.addByHand),
              ),
              const SizedBox(height: 8),
              Text(l.startsToday, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving || chosen == 0 ? null : () => _save(member),
                icon: _saving
                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.playlist_add_check),
                label: Text(_saving ? l.addingMedicines : l.addNMedicines(context.n(chosen))),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _zoom(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog.fullscreen(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(maxScale: 6, child: Center(child: Image.memory(_photo!))),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filled(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ),
          ],
        ),
      ),
    );
  }

  /// A plain message when something is missing; null when every chosen medicine can be added.
  String? _problem(AppLocalizations l) {
    final chosen = _drafts.where((d) => d.include).toList();
    if (chosen.isEmpty) return l.nothingSelected;
    for (final d in chosen) {
      if (d.name.trim().isEmpty) return l.typeNameForAll;
      if (d.amounts.isEmpty) return l.chooseTimeFor(d.name);
      if (d.amounts.values.any((a) => a.trim().isEmpty)) return l.typeAmountFor(d.name);
      if (d.isInsulin) {
        if (!const ['rapid', 'short', 'intermediate', 'long', 'mixed'].contains(d.insulinType)) {
          return l.chooseInsulinFor(d.name);
        }
        if (d.amounts.values.any((a) => parseAmount(a) == null)) return l.insulinUnitsFor(d.name);
      }
    }
    return null;
  }

  Future<void> _save(Member? member) async {
    final l = context.l;
    final problem = _problem(l);
    if (problem != null) {
      context.showMessage(problem, error: true);
      return;
    }

    setState(() => _saving = true);
    final repo = ref.read(medicinesRepositoryProvider);
    final today = DateTime.now();
    final hasBox = member?.box != null;
    final plan = planAdditions(_drafts, hasBox ? _slots : const {});
    var added = 0;
    final failed = <String>[];
    final finished = <DraftMedicine, bool>{};

    for (final item in plan) {
      final d = item.draft;
      final end = d.durationDays > 0 && !d.ongoing ? today.add(Duration(days: d.durationDays - 1)) : null;
      final body = {
        'member_id': _memberId,
        'name': d.name.trim(),
        'strength': d.strength.trim(),
        'kind': d.isInsulin ? 'insulin' : 'oral',
        'insulin_type': d.isInsulin ? d.insulinType : null,
        'notes': d.rawText.isEmpty ? null : l.prescriptionSays(d.rawText),
        'slot': item.slot,
        'times': [for (final t in item.times) _clock[t]],
        'days': const [0, 1, 2, 3, 4, 5, 6],
        'dose_text': d.isInsulin ? null : '${item.amount} ${_unitName(l, d.unit)}',
        'insulin_units': d.isInsulin ? parseAmount(item.amount) : null,
        'meal': d.meal,
        'start_date': Labels.ymd(today),
        'end_date': end == null ? null : Labels.ymd(end),
      };
      try {
        await repo.create(body);
        added++;
        finished[d] = finished[d] ?? true;
      } on ApiException catch (e) {
        failed.add('${d.name}: ${e.message}');
        finished[d] = false;
      }
    }

    if (!mounted) return;
    refreshFamilyData(ref);
    setState(() {
      _saving = false;
      // Medicines that were added completely are unticked, so a second press only retries the rest.
      finished.forEach((d, ok) {
        if (ok) d.include = false;
      });
    });

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(failed.isEmpty ? Icons.check_circle : Icons.warning_amber_rounded,
            color: failed.isEmpty ? AppColors.green : AppColors.amber, size: 40),
        title: Text(l.addedResult(context.n(added))),
        content: failed.isEmpty
            ? null
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [Text(l.notAddedResult), for (final f in failed) Text('• $f')],
                ),
              ),
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.ok))],
      ),
    );
    if (failed.isEmpty && mounted) context.pop();
  }
}

String _unitName(AppLocalizations l, String unit) => switch (unit) {
      'tablet' => l.unitTablet,
      'capsule' => l.unitCapsule,
      'ml' => l.unitMl,
      'teaspoon' => l.unitTeaspoon,
      'units' => l.unitUnits,
      'drops' => l.unitDrops,
      'puffs' => l.unitPuffs,
      'sachet' => l.unitSachet,
      _ => l.unitOther,
    };

String _timeName(AppLocalizations l, String time) => switch (time) {
      'morning' => l.morning,
      'noon' => l.noon,
      'evening' => l.evening,
      _ => l.night,
    };

// -------------------------------------------------------------------- steps

class _MemberPicker extends StatelessWidget {
  const _MemberPicker({required this.members, required this.onPick});

  final List<Member> members;
  final ValueChanged<Member> onPick;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(context.l.scanWhose, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        for (final m in members)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: MemberDot(color: m.color, size: 20),
              title: Text(m.name),
              subtitle: Text(m.box == null ? context.l.noBoxYet : context.l.boxInfo(m.box!.serial, context.n(m.box!.slotCount))),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onPick(m),
            ),
          ),
      ],
    );
  }
}

class _PhotoStep extends StatelessWidget {
  const _PhotoStep({required this.member, required this.onTake});

  final Member? member;
  final ValueChanged<ImageSource> onTake;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.document_scanner_outlined, size: 72, color: AppColors.secondary),
        const SizedBox(height: 12),
        if (member != null)
          Text(member!.name, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(l.photoTips, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => onTake(ImageSource.camera),
          icon: const Icon(Icons.photo_camera),
          label: Text(l.takePhoto),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => onTake(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(l.chooseFromGallery),
        ),
        const SizedBox(height: 24),
        NoticeBox(text: l.checkEvery, tone: Tone.blue, icon: Icons.fact_check_outlined),
      ],
    );
  }
}

class _ReadingStep extends StatelessWidget {
  const _ReadingStep({required this.photo});

  final Uint8List photo;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(photo, height: 260, fit: BoxFit.contain),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(context.l.readingPrescription, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(context.l.readingTakesTime, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- review parts

/// Clock time for each time of day, for every medicine on this prescription.
class _ClockRow extends StatelessWidget {
  const _ClockRow({required this.clock, required this.onChanged});

  final Map<String, String> clock;
  final VoidCallback onChanged;

  Future<void> _pick(BuildContext context, String time) async {
    final parts = clock[time]!.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      ),
    );
    if (picked != null) {
      clock[time] = Labels.hm(picked.hour, picked.minute);
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.timesOfDay, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in scanTimes)
              ActionChip(
                avatar: const Icon(Icons.schedule, size: 18),
                label: Text('${_timeName(l, t)} ${Labels.clock(context, clock[t])}'),
                onPressed: () => _pick(context, t),
              ),
          ],
        ),
      ],
    );
  }
}

/// Which compartment lights for each time of day (suggested by the website, changeable).
class _CompartmentRow extends ConsumerWidget {
  const _CompartmentRow({required this.memberId, required this.slots, required this.onChanged});

  final int memberId;
  final Map<String, int> slots;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final compartments = ref.watch(compartmentsProvider(memberId));
    return compartments.maybeWhen(
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.compartmentsTitle, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            for (final t in scanTimes)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    SizedBox(width: 88, child: Text(_timeName(l, t))),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: list.any((c) => c.number == slots[t]) ? slots[t] : list.first.number,
                        isExpanded: true,
                        decoration: const InputDecoration(isDense: true),
                        items: [
                          for (final c in list)
                            DropdownMenuItem(
                              value: c.number,
                              child: Text('${context.n(c.number)} · ${c.label}', overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            slots[t] = v;
                            onChanged();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _DraftCard extends StatefulWidget {
  const _DraftCard({super.key, required this.draft, required this.onChanged, this.onRemove});

  final DraftMedicine draft;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  State<_DraftCard> createState() => _DraftCardState();
}

class _DraftCardState extends State<_DraftCard> {
  late final _name = TextEditingController(text: widget.draft.name);
  late final _strength = TextEditingController(text: widget.draft.strength);
  late final _days = TextEditingController(text: widget.draft.durationDays == 0 ? '' : '${widget.draft.durationDays}');
  late final Map<String, TextEditingController> _amounts = {
    for (final t in scanTimes) t: TextEditingController(text: widget.draft.amounts[t] ?? '1'),
  };

  DraftMedicine get d => widget.draft;

  @override
  void dispose() {
    for (final c in [_name, _strength, _days, ..._amounts.values]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed(VoidCallback change) {
    setState(change);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final low = d.confidence == 'low' && !d.byHand;
    const units = ['tablet', 'capsule', 'ml', 'teaspoon', 'drops', 'puffs', 'sachet', 'other'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: low ? AppColors.amber : Colors.transparent, width: 2),
      ),
      child: Opacity(
        opacity: d.include ? 1 : 0.55,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Checkbox(value: d.include, onChanged: (v) => _changed(() => d.include = v ?? false)),
                  Expanded(
                    child: TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      decoration: InputDecoration(labelText: l.medicineName),
                      onChanged: (v) => _changed(() => d.name = v),
                    ),
                  ),
                  if (widget.onRemove != null)
                    IconButton(onPressed: widget.onRemove, icon: const Icon(Icons.delete_outline)),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (low || d.note.isNotEmpty || d.rawText.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (low) StatusChip(label: l.checkThis, tone: Tone.amber, icon: Icons.visibility_outlined),
                          if (d.note.isNotEmpty) Text(d.note, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.amber)),
                        ],
                      ),
                      if (d.rawText.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(l.prescriptionSays(d.rawText), style: theme.textTheme.bodySmall),
                        ),
                    ],
                    const SizedBox(height: 10),
                    TextField(
                      controller: _strength,
                      decoration: InputDecoration(labelText: l.strengthOptional, hintText: '500 mg'),
                      onChanged: (v) => d.strength = v,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(l.isInsulin),
                      value: d.isInsulin,
                      onChanged: (v) => _changed(() {
                        d.form = v ? 'insulin' : 'tablet';
                        d.unit = v ? 'units' : 'tablet';
                        if (!v) d.insulinType = 'not_insulin';
                      }),
                    ),
                    if (d.isInsulin)
                      DropdownButtonFormField<String>(
                        initialValue: Labels.insulinTypes(l).containsKey(d.insulinType) ? d.insulinType : null,
                        decoration: InputDecoration(labelText: l.insulinTypeLabel, isDense: true),
                        hint: Text(l.insulinUnknown),
                        items: [
                          for (final e in Labels.insulinTypes(l).entries)
                            DropdownMenuItem(value: e.key, child: Text(e.value)),
                        ],
                        onChanged: (v) => _changed(() => d.insulinType = v ?? 'unknown'),
                      )
                    else
                      DropdownButtonFormField<String>(
                        initialValue: units.contains(d.unit) ? d.unit : 'other',
                        decoration: InputDecoration(labelText: l.unitLabel, isDense: true),
                        items: [for (final u in units) DropdownMenuItem(value: u, child: Text(_unitName(l, u)))],
                        onChanged: (v) => _changed(() => d.unit = v ?? 'tablet'),
                      ),
                    const SizedBox(height: 12),
                    // Time of day + amount, like "1+0+1" on the prescription.
                    for (final t in scanTimes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: FilterChip(
                                label: Text(_timeName(l, t)),
                                selected: d.amounts.containsKey(t),
                                onSelected: (on) => _changed(() {
                                  if (on) {
                                    d.amounts[t] = _amounts[t]!.text.trim().isEmpty ? '1' : _amounts[t]!.text.trim();
                                  } else {
                                    d.amounts.remove(t);
                                  }
                                }),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 96,
                              child: TextField(
                                controller: _amounts[t],
                                enabled: d.amounts.containsKey(t),
                                textAlign: TextAlign.center,
                                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9০-৯.,/½ ]'))],
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: l.amount,
                                  suffixText: d.isInsulin ? l.unitUnits : null,
                                ),
                                onChanged: (v) => _changed(() {
                                  if (d.amounts.containsKey(t)) d.amounts[t] = v.trim();
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                    MealPicker(meal: d.meal, onChanged: (m) => _changed(() => d.meal = m)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _days,
                            enabled: !d.ongoing,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: InputDecoration(labelText: l.durationDays, isDense: true),
                            onChanged: (v) => _changed(() => d.durationDays = int.tryParse(v) ?? 0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(l.ongoingLabel),
                            value: d.ongoing,
                            onChanged: (v) => _changed(() => d.ongoing = v ?? false),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
