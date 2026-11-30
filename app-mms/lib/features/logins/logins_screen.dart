import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../models/models.dart';
import '../members/members_data.dart';
import 'logins_data.dart';

/// Owner only: logins for relatives, switch off, new temporary password.
class LoginsScreen extends ConsumerWidget {
  const LoginsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logins = ref.watch(loginsProvider);
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.familyLogins)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addLogin(context, ref),
        icon: const Icon(Icons.person_add_alt),
        label: Text(l.addLogin),
      ),
      body: AsyncView<List<FamilyLogin>>(
        value: logins,
        onRetry: () => ref.invalidate(loginsProvider),
        builder: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(loginsProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              NoticeBox(text: l.loginsNotice),
              const SizedBox(height: 12),
              for (final l in list) _LoginTile(login: l),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addLogin(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<TempPasswordResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const _AddLoginForm(),
      ),
    );
    if (result != null && context.mounted) {
      ref.invalidate(loginsProvider);
      await showPasswordCard(context, result, created: true);
    }
  }
}

/// The one-time card with the temporary password and a ready message to send.
Future<void> showPasswordCard(BuildContext context, TempPasswordResult r, {required bool created}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(created ? context.l.loginCreated : context.l.newTempPassword),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            NoticeBox(text: context.l.shownOnce, tone: Tone.amber),
            const SizedBox(height: 12),
            InfoRow(context.l.email, SelectableText(r.login.email)),
            InfoRow(
              context.l.password,
              SelectableText(
                r.temporaryPassword,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1),
              ),
            ),
            if (r.message.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(r.message),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: r.message.isNotEmpty ? r.message : r.temporaryPassword));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.copied)));
          },
          icon: const Icon(Icons.copy),
          label: Text(context.l.copyMessage),
        ),
        FilledButton(onPressed: () => Navigator.pop(context), child: Text(context.l.done)),
      ],
    ),
  );
}

class _LoginTile extends ConsumerWidget {
  const _LoginTile({required this.login});

  final FamilyLogin login;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    if (login.active) {
      final ok = await confirmAction(
        context,
        title: context.l.switchOffLoginTitle(login.name),
        message: context.l.switchOffLoginMessage(login.name),
        confirmLabel: context.l.switchOff,
        destructive: true,
      );
      if (!ok || !context.mounted) return;
    }
    final done = await runWithProgress(context, () => ref.read(loginsRepositoryProvider).toggle(login.id));
    if (done && context.mounted) ref.invalidate(loginsProvider);
  }

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final ok = await confirmAction(
      context,
      title: context.l.resetTitle(login.name),
      message: context.l.resetMessage(login.name),
      confirmLabel: context.l.makeNewPassword,
    );
    if (!ok || !context.mounted) return;
    TempPasswordResult? result;
    final done = await runWithProgress(context, () async {
      result = await ref.read(loginsRepositoryProvider).resetPassword(login.id);
    });
    if (done && context.mounted && result != null) {
      ref.invalidate(loginsProvider);
      await showPasswordCard(context, result!, created: false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(child: Text(login.name.isEmpty ? '?' : login.name[0].toUpperCase())),
        title: Text(login.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(login.email),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                StatusChip(
                  label: login.isOwner
                      ? l.owner
                      : (login.member != null ? l.forMember(login.member!.name) : l.familyLogin),
                  tone: Tone.blue,
                ),
                login.active
                    ? StatusChip(label: l.loginOn, tone: Tone.green)
                    : StatusChip(label: l.switchedOff, tone: Tone.red),
                if (login.mustChangePassword) StatusChip(label: l.temporaryPassword, tone: Tone.amber),
              ],
            ),
          ],
        ),
        isThreeLine: true,
        trailing: login.isOwner
            ? null
            : PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'toggle') _toggle(context, ref);
                  if (v == 'reset') _reset(context, ref);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'toggle', child: Text(login.active ? l.switchOff : l.switchOn)),
                  PopupMenuItem(value: 'reset', child: Text(l.newTempPassword)),
                ],
              ),
      ),
    );
  }
}

class _AddLoginForm extends ConsumerStatefulWidget {
  const _AddLoginForm();

  @override
  ConsumerState<_AddLoginForm> createState() => _AddLoginFormState();
}

class _AddLoginFormState extends ConsumerState<_AddLoginForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  ApiException? _error;
  bool _busy = false;

  /// null = the whole family; otherwise this login sees only that member.
  int? _memberId;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(loginsRepositoryProvider).create({
        'name': _name.text.trim(),
        'email': _email.text.trim(),
        if (_password.text.isNotEmpty) 'password': _password.text,
        'member_id': _memberId,
      });
      if (mounted) Navigator.pop(context, result);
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
          Text(l.addLogin, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          if (_error != null && !_error!.isValidation) ...[
            NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.name, errorText: _error?.field('name')),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: l.email, errorText: _error?.field('email')),
          ),
          const SizedBox(height: 16),
          ref.watch(membersProvider).maybeWhen(
                data: (members) => members.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: DropdownButtonFormField<int?>(
                          initialValue: _memberId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l.loginFor,
                            helperText: l.loginForMemberHelp,
                            helperMaxLines: 3,
                            errorText: _error?.field('member_id'),
                          ),
                          items: [
                            DropdownMenuItem<int?>(value: null, child: Text(l.wholeFamily)),
                            for (final m in members)
                              DropdownMenuItem<int?>(value: m.id, child: Text(l.onlyOneMember(m.name))),
                          ],
                          onChanged: (v) => setState(() => _memberId = v),
                        ),
                      ),
                orElse: () => const SizedBox.shrink(),
              ),
          TextField(
            controller: _password,
            decoration: InputDecoration(
              labelText: l.tempPasswordOptional,
              helperText: l.tempPasswordHelper,
              errorText: _error?.field('password'),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l.createLogin),
          ),
        ],
      ),
    );
  }
}
