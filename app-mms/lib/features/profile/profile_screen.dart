import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../auth/auth_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final _name = TextEditingController(text: ref.read(authProvider).user?.name);
  ApiException? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).updateName(_name.text);
      if (mounted) context.showMessage(context.l.nameSaved);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final server = ref.read(apiClientProvider).server;
    final l = context.l;

    return Scaffold(
      appBar: AppBar(title: Text(l.profile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.yourName, errorText: _error?.field('name')),
          ),
          if (_error != null && _error!.field('name') == null) ...[
            const SizedBox(height: 8),
            Text(_error!.message),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l.saveName),
          ),
          const SizedBox(height: 24),
          SectionCard(
            child: Column(
              children: [
                InfoRow(l.email, Text(auth.user?.email ?? '')),
                InfoRow(l.familyLabel, Text(auth.family?.name ?? '')),
                InfoRow(l.role, Text(auth.isOwner ? l.owner : (auth.isMemberLogin ? l.memberLogin : l.familyLogin))),
                if (AppConfig.serverEditable) InfoRow(l.website, Text(server)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.push('/change-password'),
            icon: const Icon(Icons.password),
            label: Text(l.changePassword),
          ),
          const SizedBox(height: 8),
          Text(
            l.changeEmailHelp,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
