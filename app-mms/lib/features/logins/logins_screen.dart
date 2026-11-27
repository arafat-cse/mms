import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../models/models.dart';
import 'logins_data.dart';

/// Owner only: logins for relatives, switch off, new temporary password.
class LoginsScreen extends ConsumerWidget {
  const LoginsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logins = ref.watch(loginsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Family logins')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addLogin(context, ref),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Add a login'),
      ),
      body: AsyncView<List<FamilyLogin>>(
        value: logins,
        onRetry: () => ref.invalidate(loginsProvider),
        builder: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(loginsProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              const NoticeBox(
                text: 'Give each relative their own login. They can see and change medicines, but only you '
                    'can manage logins, remove members and take boxes away.',
              ),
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
      title: Text(created ? 'Login created' : 'New temporary password'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const NoticeBox(
              text: 'This password is shown only once. Send it now.',
              tone: Tone.amber,
            ),
            const SizedBox(height: 12),
            InfoRow('Email', SelectableText(r.login.email)),
            InfoRow(
              'Password',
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
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied.')));
          },
          icon: const Icon(Icons.copy),
          label: const Text('Copy message'),
        ),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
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
        title: 'Switch off ${login.name}\'s login?',
        message: '${login.name} is logged out at once, on the website and in the app.',
        confirmLabel: 'Switch off',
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
      title: 'New temporary password for ${login.name}?',
      message: '${login.name} is logged out and must choose a new password at the next login.',
      confirmLabel: 'Make new password',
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
                StatusChip(label: login.isOwner ? 'Owner' : 'Family login', tone: Tone.blue),
                login.active
                    ? const StatusChip(label: 'On', tone: Tone.green)
                    : const StatusChip(label: 'Switched off', tone: Tone.red),
                if (login.mustChangePassword) const StatusChip(label: 'Temporary password', tone: Tone.amber),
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
                  PopupMenuItem(value: 'toggle', child: Text(login.active ? 'Switch off' : 'Switch on')),
                  const PopupMenuItem(value: 'reset', child: Text('New temporary password')),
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Add a login', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          if (_error != null && !_error!.isValidation) ...[
            NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: 'Name', errorText: _error?.field('name')),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: 'Email', errorText: _error?.field('email')),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            decoration: InputDecoration(
              labelText: 'Temporary password (optional)',
              helperText: 'Leave empty and one is made for you.',
              errorText: _error?.field('password'),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Create login'),
          ),
        ],
      ),
    );
  }
}
