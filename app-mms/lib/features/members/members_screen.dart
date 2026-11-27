import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/refresh.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../models/models.dart';
import '../auth/auth_controller.dart';
import 'members_data.dart';

class MembersScreen extends ConsumerWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(membersProvider);
    final isOwner = ref.watch(authProvider).isOwner;

    return Scaffold(
      appBar: AppBar(title: const Text('Members')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/members/new'),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Add member'),
      ),
      body: AsyncView<List<Member>>(
        value: members,
        onRetry: () => ref.invalidate(membersProvider),
        builder: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(membersProvider.future),
          child: list.isEmpty
              ? ListView(children: const [
                  EmptyState(
                    icon: Icons.people_outline,
                    title: 'No members yet',
                    message: 'Add the people in your family who take medicines.',
                  ),
                ])
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _MemberTile(member: list[i], canDelete: isOwner),
                ),
        ),
      ),
    );
  }
}

class _MemberTile extends ConsumerWidget {
  const _MemberTile({required this.member, required this.canDelete});

  final Member member;
  final bool canDelete;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await confirmAction(
      context,
      title: 'Remove ${member.name}?',
      message: 'This deletes ${member.name}\'s medicines, dose times and history. '
          'The box stays with your family and becomes free.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final done = await runWithProgress(context, () => ref.read(membersRepositoryProvider).delete(member.id));
    if (done && context.mounted) {
      refreshFamilyData(ref);
      context.showMessage('${member.name} was removed.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = member.box;
    final theme = Theme.of(context);
    final subtitle = [
      if (member.relation != null && member.relation!.isNotEmpty) member.relation!,
      if (member.age != null) '${member.age} years',
    ].join(' · ');

    return Card(
      child: InkWell(
        onTap: () => context.push('/members/${member.id}/edit'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: MemberDot(color: member.color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: theme.textTheme.titleMedium),
                    if (subtitle.isNotEmpty) Text(subtitle, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        member.isDiabetic
                            ? StatusChip(
                                label: 'Diabetic ${Labels.diabetesType(member.diabetesType)}'.trim(),
                                tone: Tone.blue,
                              )
                            : const StatusChip(label: 'General', tone: Tone.gray),
                        if (box == null)
                          const StatusChip(label: 'No box yet', tone: Tone.gray)
                        else ...[
                          StatusChip(label: '${box.serial} · ${box.slotCount} compartments', tone: Tone.gray),
                          StatusChip.info(box.statusInfo),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit') context.push('/members/${member.id}/edit');
                  if (v == 'medicines') context.go('/medicines?member=${member.id}');
                  if (v == 'delete') _delete(context, ref);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(value: 'medicines', child: Text('Medicines')),
                  if (canDelete) const PopupMenuItem(value: 'delete', child: Text('Remove')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
