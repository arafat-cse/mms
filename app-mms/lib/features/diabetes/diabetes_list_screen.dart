import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../models/models.dart';
import 'diabetes_data.dart';

/// Picker of diabetic members. Opens the member straight away when there is only one (like the website).
class DiabetesListScreen extends ConsumerWidget {
  const DiabetesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(diabeticMembersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l.diabetesCare)),
      body: AsyncView<List<DiabeticSummary>>(
        value: list,
        onRetry: () => ref.invalidate(diabeticMembersProvider),
        builder: (items) {
          if (items.length == 1) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) context.pushReplacement('/diabetes/${items.first.member.id}');
            });
            return const Center(child: CircularProgressIndicator());
          }
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.bloodtype_outlined,
              title: context.l.noDiabeticMember,
              message: context.l.noDiabeticMessage,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final item in items)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: MemberDot(color: item.member.color, size: 20),
                    title: Text(item.member.name),
                    subtitle: Text(
                      item.latest == null
                          ? context.l.noReadingYet
                          : context.l.latestValue(
                              context.n(item.latest!.valueMgdl),
                              Labels.shortDate(context, item.latest!.localDate),
                              Labels.clock(context, item.latest!.localTime),
                            ),
                    ),
                    trailing: item.latest == null ? null : StatusChip.info(item.latest!.level),
                    onTap: () => context.push('/diabetes/${item.member.id}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
