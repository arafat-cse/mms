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
import '../auth/auth_controller.dart';
import '../logins/logins_screen.dart' show showPasswordCard;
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
      appBar: AppBar(title: Text(memberId == null ? context.l.addMember : context.l.editMember)),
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
  bool _relationTranslated = false;
  late final _age = TextEditingController(text: widget.member?.age?.toString());
  late final _notes = TextEditingController(text: widget.member?.notes);
  late final _loginEmail = TextEditingController();
  late final _loginPassword = TextEditingController();
  bool _giveLogin = false;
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
    for (final c in [_name, _relation, _age, _notes, _low, _high, _loginEmail, _loginPassword]) {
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
      if (_giveLogin && _loginEmail.text.trim().isNotEmpty) 'login_email': _loginEmail.text.trim(),
      if (_giveLogin && _loginEmail.text.trim().isNotEmpty && _loginPassword.text.isNotEmpty)
        'login_password': _loginPassword.text,
    };
    try {
      final saved = await ref.read(membersRepositoryProvider).saveWithLogin(widget.member?.id, body);
      if (!mounted) return;
      refreshFamilyData(ref);
      final l = context.l;
      final name = saved.member.name;
      context.showMessage(saved.newLogin != null
          ? l.memberAddedWithLogin(name)
          : (widget.member == null ? l.memberAdded(name) : l.changesSaved));
      final newLogin = saved.newLogin;
      if (newLogin != null) {
        // The password is shown once: the owner sends it to the person.
        await showPasswordCard(context, newLogin, created: true);
      }
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// "Give this person their own login": email + optional temporary password (owner only).
  List<Widget> _loginSection(BuildContext context) {
    final l = context.l;
    final existing = widget.member?.login;
    if (existing != null) {
      return [
        const SizedBox(height: 8),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.vpn_key_outlined),
          title: Text(l.hasOwnLogin(existing.email, existing.active ? l.loginOn : l.switchedOff)),
          subtitle: Text(l.hasOwnLoginManage),
        ),
      ];
    }
    return [
      const SizedBox(height: 8),
      const Divider(),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.giveOwnLoginThisPerson),
        subtitle: Text(l.ownLoginHelp),
        value: _giveLogin,
        onChanged: (v) => setState(() => _giveLogin = v),
      ),
      if (_giveLogin) ...[
        const SizedBox(height: 8),
        TextField(
          controller: _loginEmail,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: l.loginEmailLabel,
            prefixIcon: const Icon(Icons.email_outlined),
            errorText: _error?.field('login_email'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _loginPassword,
          decoration: InputDecoration(
            labelText: l.loginTempPasswordLabel,
            helperText: l.loginTempPasswordHelp,
            helperMaxLines: 2,
            prefixIcon: const Icon(Icons.lock_outline),
            errorText: _error?.field('login_password'),
          ),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final opts = widget.options;
    final l = context.l;
    // A stored relation code ("mother") is shown in the app language once.
    if (!_relationTranslated) {
      _relationTranslated = true;
      _relation.text = Labels.relation(l, _relation.text);
    }
    final boxes = opts.freeBoxes;
    final known = {for (final b in boxes) b.id};
    final types = opts.diabetesTypes.isEmpty ? Labels.diabetesTypes(l).keys.toList() : opts.diabetesTypes;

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
            decoration: InputDecoration(labelText: l.name, errorText: _error?.field('name')),
            validator: (v) => (v == null || v.trim().isEmpty) ? l.typeName : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _relation,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l.relationOptional,
              hintText: l.relationHint,
              errorText: _error?.field('relation'),
            ),
          ),
          if (opts.relations.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final r in opts.relations.map((code) => Labels.relation(l, code)))
                  ActionChip(label: Text(r), onPressed: () => setState(() => _relation.text = r)),
              ],
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            controller: _age,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: l.ageOptional, errorText: _error?.field('age')),
          ),
          const SizedBox(height: 16),
          Text(l.colour, style: Theme.of(context).textTheme.labelLarge),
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
            decoration: InputDecoration(labelText: l.notesOptional, errorText: _error?.field('notes')),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.diabeticMember),
            subtitle: Text(l.diabeticMemberHelp),
            value: _diabetic,
            onChanged: (v) => setState(() => _diabetic = v),
          ),
          if (_diabetic) ...[
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: types.contains(_diabetesType) ? _diabetesType : null,
              decoration: InputDecoration(labelText: l.diabetesTypeLabel, errorText: _error?.field('diabetes_type')),
              items: [
                for (final t in types) DropdownMenuItem(value: t, child: Text(Labels.diabetesType(l, t))),
              ],
              onChanged: (v) => setState(() => _diabetesType = v),
              validator: (v) => v == null ? l.chooseDiabetesType : null,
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
                      labelText: l.targetLow,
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
                      labelText: l.targetHigh,
                      errorText: _error?.field('glucose_high'),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (ref.watch(authProvider).isOwner && !ref.watch(authProvider).isMemberLogin) ..._loginSection(context),
          const SizedBox(height: 16),
          DropdownButtonFormField<int?>(
            initialValue: _deviceId == null || known.contains(_deviceId) ? _deviceId : null,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l.box,
              helperText: boxes.isEmpty ? l.noFreeBox : null,
              errorText: _error?.field('device_id'),
            ),
            items: [
              DropdownMenuItem<int?>(value: null, child: Text(l.noBox)),
              for (final b in boxes)
                DropdownMenuItem<int?>(
                  value: b.id,
                  child: Text(l.boxInfo(b.title, context.n(b.slotCount))),
                ),
            ],
            onChanged: (v) => setState(() => _deviceId = v),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(widget.member == null ? l.addMember : l.saveChanges),
          ),
        ],
      ),
    );
  }
}
