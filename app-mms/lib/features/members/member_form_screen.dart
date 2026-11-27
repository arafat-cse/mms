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
import 'members_data.dart';

/// Add or edit a member (and give them a free box).
class MemberFormScreen extends ConsumerWidget {
  const MemberFormScreen({super.key, this.memberId});

  final int? memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = ref.watch(memberFormOptionsProvider(memberId));
    final member = memberId == null ? null : ref.watch(memberProvider(memberId!));

    return Scaffold(
      appBar: AppBar(title: Text(memberId == null ? 'Add member' : 'Edit member')),
      body: AsyncView<MemberFormOptions>(
        value: options,
        onRetry: () => ref.invalidate(memberFormOptionsProvider(memberId)),
        builder: (opts) {
          if (member == null) return _MemberForm(options: opts);
          return AsyncView<Member>(
            value: member,
            onRetry: () => ref.invalidate(memberProvider(memberId!)),
            builder: (m) => _MemberForm(options: opts, member: m),
          );
        },
      ),
    );
  }
}

String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

class _MemberForm extends ConsumerStatefulWidget {
  const _MemberForm({required this.options, this.member});

  final MemberFormOptions options;
  final Member? member;

  @override
  ConsumerState<_MemberForm> createState() => _MemberFormState();
}

class _MemberFormState extends ConsumerState<_MemberForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.member?.name);
  late final _relation = TextEditingController(text: widget.member?.relation);
  late final _age = TextEditingController(text: widget.member?.age?.toString());
  late final _notes = TextEditingController(text: widget.member?.notes);
  late final _low = TextEditingController(text: (widget.member?.glucoseLow ?? 70).toString());
  late final _high = TextEditingController(text: (widget.member?.glucoseHigh ?? 180).toString());
  late String? _color = widget.member?.colorHex ??
      (widget.options.colors.isNotEmpty ? widget.options.colors.first : null);
  late bool _diabetic = widget.member?.isDiabetic ?? false;
  late String? _diabetesType = widget.member?.diabetesType;
  late int? _deviceId = widget.member?.box?.id;
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    for (final c in [_name, _relation, _age, _notes, _low, _high]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final body = {
      'name': _name.text.trim(),
      'relation': _relation.text.trim(),
      'age': int.tryParse(_age.text),
      'color': _color,
      'notes': _notes.text.trim(),
      'type': _diabetic ? 'diabetic' : 'general',
      'diabetes_type': _diabetic ? _diabetesType : null,
      'glucose_low': _diabetic ? int.tryParse(_low.text) : null,
      'glucose_high': _diabetic ? int.tryParse(_high.text) : null,
      'device_id': _deviceId,
    };
    try {
      final saved = await ref.read(membersRepositoryProvider).save(widget.member?.id, body);
      if (!mounted) return;
      refreshFamilyData(ref);
      context.showMessage(widget.member == null ? '${saved.name} was added.' : 'Changes saved.');
      context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final opts = widget.options;
    final boxes = opts.freeBoxes;
    final known = {for (final b in boxes) b.id};
    final types = opts.diabetesTypes.isEmpty ? Labels.diabetesTypes.keys.toList() : opts.diabetesTypes;

    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null && !_error!.isValidation) ...[
            NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: 'Name', errorText: _error?.field('name')),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Type a name.' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _relation,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Relation (optional)',
              hintText: 'Mother, Father, Grandmother…',
              errorText: _error?.field('relation'),
            ),
          ),
          if (opts.relations.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final r in opts.relations.map(_capitalize))
                  ActionChip(label: Text(r), onPressed: () => setState(() => _relation.text = r)),
              ],
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            controller: _age,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: 'Age (optional)', errorText: _error?.field('age')),
          ),
          const SizedBox(height: 16),
          Text('Colour', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final hex in opts.colors)
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _color = hex),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colorFromHex(hex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 3,
                        color: _color == hex ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                      ),
                    ),
                    child: _color == hex ? const Icon(Icons.check, color: Colors.white) : null,
                  ),
                ),
            ],
          ),
          if (_error?.field('color') != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(_error!.field('color')!, style: const TextStyle(color: AppColors.red)),
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _notes,
            maxLines: 3,
            decoration: InputDecoration(labelText: 'Notes (optional)', errorText: _error?.field('notes')),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Diabetic member'),
            subtitle: const Text('Shows the Diabetes care pages: glucose log and insulin.'),
            value: _diabetic,
            onChanged: (v) => setState(() => _diabetic = v),
          ),
          if (_diabetic) ...[
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: types.contains(_diabetesType) ? _diabetesType : null,
              decoration: InputDecoration(labelText: 'Diabetes type', errorText: _error?.field('diabetes_type')),
              items: [
                for (final t in types) DropdownMenuItem(value: t, child: Text(Labels.diabetesType(t))),
              ],
              onChanged: (v) => setState(() => _diabetesType = v),
              validator: (v) => v == null ? 'Choose the diabetes type.' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _low,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Target low (mg/dL)',
                      errorText: _error?.field('glucose_low'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _high,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Target high (mg/dL)',
                      errorText: _error?.field('glucose_high'),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          DropdownButtonFormField<int?>(
            initialValue: _deviceId == null || known.contains(_deviceId) ? _deviceId : null,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Box',
              helperText: boxes.isEmpty ? 'Your family has no free box right now.' : null,
              errorText: _error?.field('device_id'),
            ),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('No box')),
              for (final b in boxes)
                DropdownMenuItem<int?>(
                  value: b.id,
                  child: Text('${b.title} · ${b.slotCount} compartments'),
                ),
            ],
            onChanged: (v) => setState(() => _deviceId = v),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(widget.member == null ? 'Add member' : 'Save changes'),
          ),
        ],
      ),
    );
  }
}
