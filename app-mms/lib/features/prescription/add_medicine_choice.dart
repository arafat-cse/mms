import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';

/// "Add medicine" asks how: scan a prescription (several medicines at once) or type one in.
Future<void> showAddMedicineChoice(BuildContext context, {int? memberId}) {
  final l = context.l;
  final query = memberId == null ? '' : '?member=$memberId';
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.addMedicineHow, style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 12),
            _Choice(
              icon: Icons.document_scanner_outlined,
              title: l.scanPrescription,
              subtitle: l.scanSubtitle,
              highlight: true,
              onTap: () {
                Navigator.pop(sheet);
                context.push('/medicine/scan$query');
              },
            ),
            const SizedBox(height: 8),
            _Choice(
              icon: Icons.edit_outlined,
              title: l.typeItIn,
              subtitle: l.typeSubtitle,
              onTap: () {
                Navigator.pop(sheet);
                context.push('/medicine/new$query');
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: highlight ? AppColors.secondary : Theme.of(context).dividerColor, width: 1.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, size: 32, color: AppColors.secondary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
