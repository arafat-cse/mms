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
import '../members/members_data.dart';
import 'medicines_data.dart';
import 'schedule_inputs.dart';

/// Add-medicine wizard, the same 6 steps as the website. Saved in one request at the end.
class MedicineWizardScreen extends ConsumerStatefulWidget {
  const MedicineWizardScreen({super.key, this.memberId, this.insulin = false});

  final int? memberId;
  final bool insulin;

  @override
  ConsumerState<MedicineWizardScreen> createState() => _MedicineWizardScreenState();
}

class _MedicineWizardScreenState extends ConsumerState<MedicineWizardScreen> {
  static const _stepCount = 6;

  List<String> _titles(BuildContext context) {
    final l = context.l;
    return [l.stepWho, l.stepMedicine, l.stepCompartment, l.stepTimes, l.stepDaysDose, l.stepCheck];
  }

  /// Which request fields belong to which step (to jump to the step of a server error).
  static const _stepFields = [
    ['member_id'],
    ['name', 'strength', 'kind', 'insulin_type', 'notes'],
    ['slot'],
    ['times'],
    ['days', 'dose_text', 'insulin_units', 'meal', 'start_date', 'end_date'],
  ];

  late int _step = widget.memberId == null ? 0 : 1;
  late int? _memberId = widget.memberId;
  final _name = TextEditingController();
  final _strength = TextEditingController();
  final _notes = TextEditingController();
  final _doseText = TextEditingController();
  bool _doseDefaultSet = false;
  final _units = TextEditingController();
  late String _kind = widget.insulin ? 'insulin' : 'oral';
  String? _insulinType;
  int? _slot;
  bool _slotChosen = false;
  List<String> _times = [];
  Set<int> _days = {0, 1, 2, 3, 4, 5, 6};
  String _meal = 'any';
  String? _start;
  String? _end;
  String? _localError;
  ApiException? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _strength, _notes, _doseText, _units]) {
      c.dispose();
    }
    super.dispose();
  }

  Member? _member(List<Member> members) {
    for (final m in members) {
      if (m.id == _memberId) return m;
    }
    return null;
  }

  /// Plain check before Next, like the website. Returns a message or null.
  String? _check(int step, Member? member) {
    final l = context.l;
    switch (step) {
      case 0:
        return member == null ? l.chooseWho : null;
      case 1:
        if (_name.text.trim().isEmpty) return l.typeMedicineName;
        if (_kind == 'insulin' && _insulinType == null) return l.chooseInsulinType;
        return null;
      case 2:
        return _slotChosen ? null : l.chooseCompartment;
      case 3:
        return _times.isEmpty ? l.addOneTime : null;
      case 4:
        if (_days.isEmpty) return l.chooseOneDay;
        if (_kind == 'insulin') {
          final u = double.tryParse(_units.text.replaceAll(',', '.'));
          if (u == null || u < 0.5 || u > 300) return l.typeUnits;
        } else if (_doseText.text.trim().isEmpty) {
          return l.typeDose;
        }
        if (_start != null && _end != null && _end!.compareTo(_start!) < 0) {
          return l.endBeforeStart;
        }
        return null;
    }
    return null;
  }

  void _next(Member? member) {
    final problem = _check(_step, member);
    setState(() => _localError = problem);
    if (problem == null && _step < _stepCount - 1) setState(() => _step++);
  }

  void _back() {
    if (_step == 0) {
      context.pop();
    } else {
      setState(() {
        _step--;
        _localError = null;
      });
    }
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final insulin = _kind == 'insulin';
    final body = {
      'member_id': _memberId,
      'name': _name.text.trim(),
      'strength': _strength.text.trim(),
      'kind': _kind,
      'insulin_type': insulin ? _insulinType : null,
      'notes': _notes.text.trim(),
      'slot': _slot,
      'times': _times,
      'days': (_days.toList()..sort()),
      'dose_text': insulin ? null : _doseText.text.trim(),
      'insulin_units': insulin ? double.tryParse(_units.text.replaceAll(',', '.')) : null,
      'meal': _meal,
      'start_date': _start,
      'end_date': _end,
    };
    try {
      final result = await ref.read(medicinesRepositoryProvider).create(body);
      if (!mounted) return;
      refreshFamilyData(ref);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: AppColors.green, size: 40),
          title: Text(context.l.medicineSaved),
          content: Text(result.summary),
          actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(context.l.ok))],
        ),
      );
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        // Go to the first step that has an error.
        for (var i = 0; i < _stepFields.length; i++) {
          if (e.hasAny(_stepFields[i])) {
            _step = i;
            break;
          }
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(membersProvider);
    final l = context.l;
    final titles = _titles(context);
    if (!_doseDefaultSet) {
      _doseDefaultSet = true;
      _doseText.text = l.doseDefault;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.addMedicine)),
      body: AsyncView<List<Member>>(
        value: members,
        onRetry: () => ref.invalidate(membersProvider),
        builder: (list) {
          final member = _member(list);
          return Column(
            children: [
              _StepDots(step: _step, count: _stepCount),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      l.stepTitle(context.n(_step + 1), context.n(_stepCount), titles[_step]),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    if (_error != null && !_error!.isValidation) ...[
                      NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
                      const SizedBox(height: 12),
                    ],
                    ..._buildStep(list, member),
                    if (_localError != null) ...[
                      const SizedBox(height: 12),
                      NoticeBox(text: _localError!, tone: Tone.amber),
                    ],
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _busy ? null : _back,
                          child: Text(_step == 0 ? l.cancel : l.back),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _step == _stepCount - 1
                            ? FilledButton(
                                onPressed: _busy ? null : _save,
                                child: _busy
                                    ? const SizedBox.square(
                                        dimension: 22,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : Text(l.save),
                              )
                            : FilledButton(onPressed: () => _next(member), child: Text(l.next)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildStep(List<Member> members, Member? member) {
    final l = context.l;
    switch (_step) {
      case 0:
        if (members.isEmpty) {
          return [
            EmptyState(
              icon: Icons.person_add_alt,
              title: l.addMemberFirst,
              action: FilledButton(
                onPressed: () => context.push('/members/new'),
                child: Text(l.addMember),
              ),
            ),
          ];
        }
        return [
          for (final m in members)
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  width: 2,
                  color: m.id == _memberId ? AppColors.secondary : Colors.transparent,
                ),
              ),
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: MemberDot(color: m.color, size: 20),
                title: Text(m.name),
                subtitle: Text(
                  m.box == null ? l.noBoxYet : l.boxInfo(m.box!.serial, context.n(m.box!.slotCount)),
                ),
                trailing: m.id == _memberId ? const Icon(Icons.check_circle, color: AppColors.secondary) : null,
                onTap: () => setState(() {
                  if (_memberId != m.id) {
                    _slot = null;
                    _slotChosen = false;
                  }
                  _memberId = m.id;
                  _localError = null;
                }),
              ),
            ),
          if (_error?.field('member_id') != null)
            Text(_error!.field('member_id')!, style: const TextStyle(color: AppColors.red)),
        ];
      case 1:
        return [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l.medicineName,
              hintText: 'Metformin',
              errorText: _error?.field('name'),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _strength,
            decoration: InputDecoration(
              labelText: l.strengthOptional,
              hintText: '500 mg',
              errorText: _error?.field('strength'),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _KindCard(
                  icon: Icons.medication,
                  title: l.tabletOrOther,
                  selected: _kind == 'oral',
                  onTap: () => setState(() => _kind = 'oral'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KindCard(
                  icon: Icons.vaccines,
                  title: l.insulin,
                  selected: _kind == 'insulin',
                  onTap: () => setState(() => _kind = 'insulin'),
                ),
              ),
            ],
          ),
          if (_kind == 'insulin') ...[
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _insulinType,
              decoration: InputDecoration(labelText: l.insulinTypeLabel, errorText: _error?.field('insulin_type')),
              items: [
                for (final e in Labels.insulinTypes(l).entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _insulinType = v),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            maxLines: 2,
            decoration: InputDecoration(labelText: l.notesOptional, errorText: _error?.field('notes')),
          ),
        ];
      case 2:
        return [_CompartmentStep(
          member: member,
          slot: _slot,
          chosen: _slotChosen,
          errorText: _error?.field('slot'),
          onChanged: (slot) => setState(() {
            _slot = slot;
            _slotChosen = true;
            _localError = null;
          }),
        )];
      case 3:
        return [
          Text(
            l.whenBeep,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          TimesPicker(
            times: _times,
            errorText: _error?.field('times'),
            onChanged: (t) => setState(() {
              _times = t;
              _localError = null;
            }),
          ),
        ];
      case 4:
        return [
          Text(l.days, style: Theme.of(context).textTheme.titleSmall),
          DaysPicker(
            days: _days,
            errorText: _error?.field('days'),
            onChanged: (d) => setState(() => _days = d),
          ),
          const SizedBox(height: 16),
          if (_kind == 'insulin') ...[
            TextField(
              controller: _units,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(
                labelText: l.insulinUnits,
                suffixText: l.unitsSuffix,
                errorText: _error?.field('insulin_units'),
              ),
            ),
            const SizedBox(height: 8),
            NoticeBox(
              text: l.noDoseAdvice,
              tone: Tone.amber,
            ),
          ] else
            TextField(
              controller: _doseText,
              decoration: InputDecoration(
                labelText: l.dose,
                hintText: l.doseDefault,
                errorText: _error?.field('dose_text'),
              ),
            ),
          const SizedBox(height: 16),
          Text(l.meal, style: Theme.of(context).textTheme.titleSmall),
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
        ];
      default:
        return _summary(member);
    }
  }

  List<Widget> _summary(Member? member) {
    final l = context.l;
    final name = member?.name ?? '';
    final times = _times.map(context.n).join(' ${l.andWord} ');
    final sentence = member?.box == null
        ? l.summaryNoBox(name, times)
        : _slot == null
            ? l.summaryNoSlot(name, times)
            : l.summarySlot(name, times, context.n(_slot));
    final dose = _kind == 'insulin'
        ? Labels.units(context, double.tryParse(_units.text.replaceAll(',', '.')))
        : _doseText.text.trim();

    return [
      NoticeBox(text: sentence, tone: Tone.green, icon: Icons.notifications_active_outlined),
      const SizedBox(height: 16),
      SectionCard(
        child: Column(
          children: [
            InfoRow(l.who, Text(name)),
            InfoRow(l.stepMedicine, Text([_name.text.trim(), _strength.text.trim()].where((e) => e.isNotEmpty).join(' '))),
            InfoRow(l.kind, Text(_kind == 'insulin' ? l.insulinWithType(Labels.insulinType(l, _insulinType)) : l.tabletOrOther)),
            InfoRow(l.compartment, Text(_slot == null ? l.noCompartment : context.n(_slot))),
            InfoRow(l.times, Text(times)),
            InfoRow(l.days, Text(Labels.days(context, _days.toList()))),
            InfoRow(l.dose, Text(dose)),
            InfoRow(l.meal, Text(Labels.meal(l, _meal))),
            if (_start != null || _end != null)
              InfoRow(
                l.dates,
                Text(
                  '${_start == null ? l.nowWord : Labels.shortDate(context, _start)} → '
                  '${_end == null ? l.noEnd : Labels.shortDate(context, _end)}',
                ),
              ),
          ],
        ),
      ),
    ];
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step, required this.count});

  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: Container(
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i <= step ? AppColors.secondary : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KindCard extends StatelessWidget {
  const _KindCard({required this.icon, required this.title, required this.selected, required this.onTap});

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(width: 2, color: selected ? AppColors.secondary : Theme.of(context).dividerColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 36, color: selected ? AppColors.secondary : null),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

/// Picture of the box: every compartment with its name and what is already inside.
class _CompartmentStep extends ConsumerWidget {
  const _CompartmentStep({
    required this.member,
    required this.slot,
    required this.chosen,
    required this.onChanged,
    this.errorText,
  });

  final Member? member;
  final int? slot;
  final bool chosen;
  final ValueChanged<int?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = member;
    if (m == null) return const SizedBox.shrink();
    final l = context.l;
    final noneTile = _SlotTile(
      title: l.noCompartment,
      subtitle: m.box == null ? l.memberHasNoBox(m.name) : l.reminderOnly,
      selected: chosen && slot == null,
      onTap: () => onChanged(null),
    );
    if (m.box == null) return Column(children: [noneTile]);

    final compartments = ref.watch(compartmentsProvider(m.id));
    return AsyncView<List<Compartment>>(
      value: compartments,
      onRetry: () => ref.invalidate(compartmentsProvider(m.id)),
      builder: (list) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.whichCompartment, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.3,
            children: [
              for (final c in list)
                _SlotTile(
                  number: c.number,
                  title: c.label.isEmpty ? l.compartmentN(context.n(c.number)) : c.label,
                  subtitle: c.contents.isEmpty ? l.emptyCompartment : c.contents.join(', '),
                  selected: chosen && slot == c.number,
                  onTap: () => onChanged(c.number),
                ),
            ],
          ),
          const SizedBox(height: 8),
          noneTile,
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(errorText!, style: const TextStyle(color: AppColors.red)),
            ),
        ],
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    this.number,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final int? number;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(width: 2, color: selected ? AppColors.secondary : Theme.of(context).dividerColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (number != null) ...[
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.slot,
                      child: Text(context.n(number), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  if (selected) const Icon(Icons.check_circle, color: AppColors.secondary, size: 20),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
