import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/password_field.dart';
import '../shell/language_switch.dart';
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
            server: AppConfig.serverEditable ? _server.text : null,
            email: _email.text,
            password: _password.text,
          );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          if (e.isNetwork && AppConfig.serverEditable) _showServer = true;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final reason = auth.message ?? (auth.ended ? context.l.loginEnded : null);
    final theme = Theme.of(context);
    final l = context.l;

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
                      l.loginTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                    const Center(child: LanguageSwitch()),
                    const SizedBox(height: 12),
                    if (AppConfig.missingServer) ...[
                      NoticeBox(text: l.appNotConfigured, tone: Tone.red, icon: Icons.error_outline),
                      const SizedBox(height: 16),
                    ],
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
                        labelText: l.email,
                        prefixIcon: const Icon(Icons.email_outlined),
                        errorText: _error?.field('email'),
                      ),
                      validator: (v) => (v == null || !v.contains('@')) ? l.typeEmail : null,
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      controller: _password,
                      label: l.password,
                      errorText: _error?.field('password'),
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _submit(),
                      validator: (v) => (v == null || v.isEmpty) ? l.typePassword : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(l.logIn),
                    ),
                    // Families never see this: only debug builds (testing against the developer's PC).
                    if (AppConfig.serverEditable) ...[
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: () => setState(() => _showServer = !_showServer),
                        icon: Icon(_showServer ? Icons.expand_less : Icons.expand_more),
                        label: Text(l.websiteAddress),
                      ),
                    ],
                    if (AppConfig.serverEditable && _showServer) ...[
                      TextFormField(
                        controller: _server,
                        keyboardType: TextInputType.url,
                        decoration: InputDecoration(
                          labelText: l.websiteAddress,
                          helperText: l.websiteHelper,
                          prefixIcon: const Icon(Icons.public),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? l.typeWebsite : null,
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      l.loginHelp,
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
