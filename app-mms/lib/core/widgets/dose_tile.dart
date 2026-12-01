import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/labels.dart';
import 'common.dart';

/// One dose row: time, compartment, medicine, dose, status. Used on Home, History and Diabetes.
class DoseTile extends StatelessWidget {
  const DoseTile({super.key, required this.dose, this.showMember = false, this.showDate = false});

  final Dose dose;
  final bool showMember;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final dosage = Labels.doseText(context, dose.doseText, dose.insulinUnits);
    final details = <String>[
      if (dosage.isNotEmpty) dosage,
      if (dose.meal != 'any') Labels.meal(l, dose.meal),
      if (dose.medicine.isInsulin && dose.insulinType != null) Labels.insulinType(l, dose.insulinType),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Labels.clock(context, dose.localTime), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                if (showDate)
                  Text(
                    Labels.shortDate(context, dose.localDate),
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showMember && dose.member != null)
                  Row(
                    children: [
                      MemberDot(color: dose.member!.color, size: 10),
                      const SizedBox(width: 6),
                      Text(dose.member!.name, style: theme.textTheme.bodySmall),
                    ],
                  ),
                Text(
                  dose.medicine.label,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (details.isNotEmpty) Text(details.join(' · '), style: theme.textTheme.bodySmall),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    SlotChip(number: dose.slot, label: dose.slotLabel),
                    if (dose.medicine.isInsulin) StatusChip(label: l.insulin, tone: Tone.blue),
                    if (dose.snoozeCount > 0)
                      StatusChip(label: l.snoozedTimes(context.n(dose.snoozeCount)), tone: Tone.gray),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusChip.info(dose.status),
              if (dose.confirmedLocalTime != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(l.atTime(Labels.clock(context, dose.confirmedLocalTime)), style: theme.textTheme.bodySmall),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
