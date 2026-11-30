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
    final auth = ref.watch(authProvider);
    final isOwner = auth.isOwner;
    final l = context.l;

    return Scaffold(
      appBar: AppBar(title: Text(l.navMembers)),
      // A member login manages only its own member: no adding members.
      floatingActionButton: auth.isMemberLogin
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push('/members/new'),
              icon: const Icon(Icons.person_add_alt),
              label: Text(l.addMember),
            ),
      body: AsyncView<List<Member>>(
        value: members,
        onRetry: () => ref.invalidate(membersProvider),
        builder: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(membersProvider.future),
          child: list.isEmpty
              ? ListView(children: [
                  EmptyState(
                    icon: Icons.people_outline,
                    title: l.noMembersYet,
                    message: l.noMembersMessage,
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
    final l = context.l;
    final ok = await confirmAction(
      context,
      title: l.removeMemberTitle(member.name),
      message: l.removeMemberMessage(member.name),
      confirmLabel: l.remove,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final done = await runWithProgress(context, () => ref.read(membersRepositoryProvider).delete(member.id));
    if (done && context.mounted) {
      refreshFamilyData(ref);
      context.showMessage(l.memberRemoved(member.name));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = member.box;
    final theme = Theme.of(context);
    final l = context.l;
    final subtitle = [
      if (member.relation != null && member.relation!.isNotEmpty) Labels.relation(l, member.relation),
      if (member.age != null) l.yearsOld(context.n(member.age)),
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
                                label: l.diabeticType(Labels.diabetesType(l, member.diabetesType)).trim(),
                                tone: Tone.blue,
                              )
                            : StatusChip(label: l.general, tone: Tone.gray),
                        if (box == null)
                          StatusChip(label: l.noBoxYet, tone: Tone.gray)
                        else ...[
                          StatusChip(label: l.boxInfo(box.serial, context.n(box.slotCount)), tone: Tone.gray),
                          StatusChip.info(boxStatus(context, box)),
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
                  PopupMenuItem(value: 'edit', child: Text(l.edit)),
                  PopupMenuItem(value: 'medicines', child: Text(l.navMedicines)),
                  if (canDelete) PopupMenuItem(value: 'delete', child: Text(l.remove)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
