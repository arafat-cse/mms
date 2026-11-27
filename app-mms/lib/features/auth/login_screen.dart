import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/password_field.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _server = TextEditingController();
  bool _busy = false;
  bool _showServer = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    ref.read(sessionStorageProvider).readServer().then((s) {
      if (mounted) _server.text = s;
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _server.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).login(
            server: _server.text,
            email: _email.text,
            password: _password.text,
          );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          if (e.isNetwork) _showServer = true;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reason = ref.watch(authProvider).message;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.medication, size: 64, color: AppColors.primary),
                    const SizedBox(height: 8),
                    Text(
                      'SmartMMS',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'Log in to your family account',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    if (reason != null && _error == null) ...[
                      NoticeBox(text: reason, tone: Tone.amber),
                      const SizedBox(height: 16),
                    ],
                    if (_error != null && _error!.field('email') == null && _error!.field('password') == null) ...[
                      NoticeBox(text: _error!.message, tone: Tone.red, icon: Icons.error_outline),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(Icons.email_outlined),
                        errorText: _error?.field('email'),
                      ),
                      validator: (v) => (v == null || !v.contains('@')) ? 'Type your email address.' : null,
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      controller: _password,
                      label: 'Password',
                      errorText: _error?.field('password'),
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _submit(),
                      validator: (v) => (v == null || v.isEmpty) ? 'Type your password.' : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Log in'),
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () => setState(() => _showServer = !_showServer),
                      icon: Icon(_showServer ? Icons.expand_less : Icons.expand_more),
                      label: const Text('Website address'),
                    ),
                    if (_showServer) ...[
                      TextFormField(
                        controller: _server,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Website address',
                          helperText: 'Given by the company, for example https://smartmms.com',
                          prefixIcon: Icon(Icons.public),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Type the website address.' : null,
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'No account yet? Ask the company for one. Forgot your password? The family owner '
                      'can give you a new one under Family logins, or call support.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
