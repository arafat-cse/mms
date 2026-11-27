import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/password_field.dart';
import 'auth_controller.dart';

/// Change password. Forced (no way out except log out) while a temporary password is in use.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).changePassword(
            current: _current.text,
            password: _password.text,
            confirmation: _confirm.text,
          );
      if (!mounted) return;
      context.showMessage('Your password was changed.');
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final forced = ref.watch(authProvider).mustChangePassword;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Change password'),
        automaticallyImplyLeading: !forced,
        actions: [
          if (forced)
            TextButton(
              onPressed: () => ref.read(authProvider.notifier).logout(),
              child: const Text('Log out', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (forced) ...[
                  const NoticeBox(
                    text: 'You are using a temporary password. Choose your own password to continue.',
                    tone: Tone.amber,
                  ),
                  const SizedBox(height: 16),
                ],
                if (_error != null && !_error!.hasAny(['current_password', 'password'])) ...[
                  NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
                  const SizedBox(height: 16),
                ],
                PasswordField(
                  controller: _current,
                  label: forced ? 'Temporary password' : 'Current password',
                  errorText: _error?.field('current_password'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Type your current password.' : null,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _password,
                  label: 'New password',
                  helperText: 'At least 8 characters.',
                  errorText: _error?.field('password'),
                  validator: (v) => (v == null || v.length < 8) ? 'Use at least 8 characters.' : null,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _confirm,
                  label: 'New password again',
                  validator: (v) => v != _password.text ? 'The two new passwords are not the same.' : null,
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Save new password'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
