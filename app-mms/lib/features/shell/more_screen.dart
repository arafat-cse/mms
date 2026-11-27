import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/common.dart';
import '../auth/auth_controller.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final family = auth.family;
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.family_restroom)),
            title: Text(family?.name ?? ''),
            subtitle: Text('${user?.name ?? ''} · ${auth.isOwner ? 'Owner' : 'Family login'}'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: const Text('Boxes'),
            subtitle: const Text('Online status, settings, test the box'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/boxes'),
          ),
          if (family?.hasDiabeticMember ?? false)
            ListTile(
              leading: const Icon(Icons.bloodtype_outlined),
              title: const Text('Diabetes care'),
              subtitle: const Text('Glucose log, insulin schedule'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/diabetes'),
            ),
          if (auth.isOwner)
            ListTile(
              leading: const Icon(Icons.manage_accounts_outlined),
              title: const Text('Family logins'),
              subtitle: const Text('Give relatives their own login'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/logins'),
            ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            subtitle: const Text('Your name and password'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log out'),
            onTap: () async {
              final ok = await confirmAction(
                context,
                title: 'Log out?',
                message: 'You will need your email and password to log in again.',
                confirmLabel: 'Log out',
              );
              if (ok) await ref.read(authProvider.notifier).logout();
            },
          ),
        ],
      ),
    );
  }
}
