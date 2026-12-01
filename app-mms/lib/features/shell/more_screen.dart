import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/push/push_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../auth/auth_controller.dart';
import 'language_switch.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final push = ref.watch(pushStatusProvider);
    final family = auth.family;
    final user = auth.user;
    final l = context.l;

    final (pushText, pushTone) = switch (push) {
      PushStatus.enabled => (l.notificationsOn, Tone.green),
      PushStatus.denied => (l.notificationsDenied, Tone.amber),
      PushStatus.notConfigured => (l.notificationsNotSetUp, Tone.gray),
      PushStatus.failed => (l.errorGeneric, Tone.red),
      PushStatus.starting => ('…', Tone.gray),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l.navMore)),
      body: ListView(
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.family_restroom)),
            title: Text(family?.name ?? ''),
            subtitle: Text('${user?.name ?? ''} · ${auth.isOwner ? l.owner : (auth.isMemberLogin ? l.memberLogin : l.familyLogin)}'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(l.language),
            trailing: const LanguageSwitch(),
          ),
          ListTile(
            leading: Icon(
              push == PushStatus.enabled ? Icons.notifications_active : Icons.notifications_off_outlined,
              color: pushTone.color,
            ),
            title: Text(l.notifications),
            subtitle: Text(pushText),
            trailing: push == PushStatus.denied || push == PushStatus.failed
                ? TextButton(
                    onPressed: () => ref.read(pushServiceProvider).register(),
                    child: Text(l.notificationsTurnOn),
                  )
                : null,
          ),
          ListTile(
            leading: const Icon(Icons.alarm_on_outlined),
            title: Text(l.reminders),
            subtitle: Text(l.remindersSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/reminders'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(l.boxes),
            subtitle: Text(l.boxesSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/boxes'),
          ),
          if (family?.hasDiabeticMember ?? false)
            ListTile(
              leading: const Icon(Icons.bloodtype_outlined),
              title: Text(l.diabetesCare),
              subtitle: Text(l.diabetesSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/diabetes'),
            ),
          if (auth.isOwner && !auth.isMemberLogin)
            ListTile(
              leading: const Icon(Icons.manage_accounts_outlined),
              title: Text(l.familyLogins),
              subtitle: Text(l.familyLoginsSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/logins'),
            ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(l.profile),
            subtitle: Text(l.profileSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l.logOut),
            onTap: () async {
              final ok = await confirmAction(
                context,
                title: l.logOutQuestion,
                message: l.logOutMessage,
                confirmLabel: l.logOut,
              );
              if (ok) await ref.read(authProvider.notifier).logout();
            },
          ),
        ],
      ),
    );
  }
}
