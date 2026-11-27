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
  static const _titles = ['Who', 'Medicine', 'Compartment', 'Times', 'Days and dose', 'Check'];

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
  final _doseText = TextEditingController(text: '1 tablet');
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
    switch (step) {
      case 0:
        return member == null ? 'Choose who takes this medicine.' : null;
      case 1:
        if (_name.text.trim().isEmpty) return 'Type the medicine name.';
        if (_kind == 'insulin' && _insulinType == null) return 'Choose the insulin type.';
        return null;
      case 2:
        return _slotChosen ? null : 'Choose a compartment (or "No compartment").';
      case 3:
        return _times.isEmpty ? 'Add at least one time.' : null;
      case 4:
        if (_days.isEmpty) return 'Choose at least one day.';
        if (_kind == 'insulin') {
          final u = double.tryParse(_units.text.replaceAll(',', '.'));
          if (u == null || u < 0.5 || u > 300) return 'Type the insulin units (0.5 to 300).';
        } else if (_doseText.text.trim().isEmpty) {
          return 'Type the dose, for example "1 tablet".';
        }
        if (_start != null && _end != null && _end!.compareTo(_start!) < 0) {
          return 'The end date cannot be before the start date.';
        }
        return null;
    }
    return null;
  }

  void _next(Member? member) {
    final problem = _check(_step, member);
    setState(() => _localError = problem);
    if (problem == null && _step < _titles.length - 1) setState(() => _step++);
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
          title: const Text('Medicine saved'),
          content: Text(result.summary),
          actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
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

    return Scaffold(
      appBar: AppBar(title: const Text('Add medicine')),
      body: AsyncView<List<Member>>(
        value: members,
        onRetry: () => ref.invalidate(membersProvider),
        builder: (list) {
          final member = _member(list);
          return Column(
            children: [
              _StepDots(step: _step, titles: _titles),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Step ${_step + 1} of ${_titles.length}: ${_titles[_step]}',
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
                          child: Text(_step == 0 ? 'Cancel' : 'Back'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _step == _titles.length - 1
                            ? FilledButton(
                                onPressed: _busy ? null : _save,
                                child: _busy
                                    ? const SizedBox.square(
                                        dimension: 22,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Text('Save'),
                              )
                            : FilledButton(onPressed: () => _next(member), child: const Text('Next')),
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
    switch (_step) {
      case 0:
        if (members.isEmpty) {
          return [
            EmptyState(
              icon: Icons.person_add_alt,
              title: 'Add a member first',
              action: FilledButton(
                onPressed: () => context.push('/members/new'),
                child: const Text('Add member'),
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
                  m.box == null ? 'No box yet' : '${m.box!.serial} · ${m.box!.slotCount} compartments',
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
              labelText: 'Medicine name',
              hintText: 'Metformin',
              errorText: _error?.field('name'),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _strength,
            decoration: InputDecoration(
              labelText: 'Strength (optional)',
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
                  title: 'Tablet or other',
                  selected: _kind == 'oral',
                  onTap: () => setState(() => _kind = 'oral'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KindCard(
                  icon: Icons.vaccines,
                  title: 'Insulin',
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
              decoration: InputDecoration(labelText: 'Insulin type', errorText: _error?.field('insulin_type')),
              items: [
                for (final e in Labels.insulinTypes.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _insulinType = v),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            maxLines: 2,
            decoration: InputDecoration(labelText: 'Notes (optional)', errorText: _error?.field('notes')),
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
            'When should the box beep? One dose time per chip.',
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
          Text('Days', style: Theme.of(context).textTheme.titleSmall),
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
                labelText: 'Insulin units',
                suffixText: 'units',
                errorText: _error?.field('insulin_units'),
              ),
            ),
            const SizedBox(height: 8),
            const NoticeBox(
              text: 'Type the units from the doctor\'s prescription. SmartMMS does not give dose advice.',
              tone: Tone.amber,
            ),
          ] else
            TextField(
              controller: _doseText,
              decoration: InputDecoration(
                labelText: 'Dose',
                hintText: '1 tablet',
                errorText: _error?.field('dose_text'),
              ),
            ),
          const SizedBox(height: 16),
          Text('Meal', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          MealPicker(meal: _meal, onChanged: (m) => setState(() => _meal = m)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DateField(
                  label: 'Start (optional)',
                  value: _start,
                  errorText: _error?.field('start_date'),
                  onChanged: (v) => setState(() => _start = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DateField(
                  label: 'End (optional)',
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
    final name = member?.name ?? '';
    final times = _times.join(' and ');
    final sentence = member?.box == null
        ? '$name has no box yet. Once a box is given it will beep at $times.'
        : _slot == null
            ? '$name\'s box will beep at $times.'
            : '$name\'s box will beep at $times and light compartment $_slot.';
    final dose = _kind == 'insulin'
        ? Labels.units(double.tryParse(_units.text.replaceAll(',', '.')))
        : _doseText.text.trim();

    return [
      NoticeBox(text: sentence, tone: Tone.green, icon: Icons.notifications_active_outlined),
      const SizedBox(height: 16),
      SectionCard(
        child: Column(
          children: [
            InfoRow('Who', Text(name)),
            InfoRow('Medicine', Text([_name.text.trim(), _strength.text.trim()].where((e) => e.isNotEmpty).join(' '))),
            InfoRow('Kind', Text(_kind == 'insulin' ? 'Insulin ${Labels.insulinType(_insulinType)}' : 'Tablet or other')),
            InfoRow('Compartment', Text(_slot == null ? 'No compartment' : '$_slot')),
            InfoRow('Times', Text(times)),
            InfoRow('Days', Text(Labels.days(_days.toList()))),
            InfoRow('Dose', Text(dose)),
            InfoRow('Meal', Text(Labels.meal(_meal))),
            if (_start != null || _end != null)
              InfoRow('Dates', Text('${_start ?? 'now'} → ${_end ?? 'no end'}')),
          ],
        ),
      ),
    ];
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step, required this.titles});

  final int step;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          for (var i = 0; i < titles.length; i++)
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
    final noneTile = _SlotTile(
      title: 'No compartment',
      subtitle: m.box == null ? '${m.name} has no box yet' : 'Reminder only, no light',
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
          Text('Which compartment lights up?', style: Theme.of(context).textTheme.bodyMedium),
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
                  title: c.label.isEmpty ? 'Compartment ${c.number}' : c.label,
                  subtitle: c.contents.isEmpty ? 'Empty' : c.contents.join(', '),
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
                      child: Text('$number', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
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
