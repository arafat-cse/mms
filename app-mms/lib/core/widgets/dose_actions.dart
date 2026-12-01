import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/models.dart';
import '../providers.dart';
import '../refresh.dart';
import '../theme/app_theme.dart';
import '../utils/labels.dart';
import 'common.dart';

/// "Taken" / "Missed" for a dose, like pressing the box button. The website tells the box at its next
/// check-in, so the box buzzer stops too. A dose that was marked missed can still be taken late.
class DoseActionBar extends ConsumerStatefulWidget {
  const DoseActionBar({super.key, required this.dose});

  final Dose dose;

  @override
  ConsumerState<DoseActionBar> createState() => _DoseActionBarState();
}

class _DoseActionBarState extends ConsumerState<DoseActionBar> {
  bool _busy = false;

  Future<void> _run(bool taken) async {
    final l = context.l;
    setState(() => _busy = true);
    try {
      await ref.read(apiClientProvider).post('/doses/${widget.dose.id}/${taken ? 'confirm' : 'miss'}');
      if (!mounted) return;
      context.showMessage(taken ? l.doseMarkedTaken : l.doseMarkedMissed);
      refreshFamilyData(ref);
    } catch (e) {
      if (mounted) context.showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final key = widget.dose.status.key;

    final Widget buttons;
    if (key == 'due' || key == 'snoozed') {
      buttons = Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: _busy ? null : () => _run(false),
            child: Text(l.doseActionMissed),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.green),
            onPressed: _busy ? null : () => _run(true),
            icon: const Icon(Icons.check),
            label: Text(l.doseActionTaken),
          ),
        ],
      );
    } else if (key == 'missed') {
      buttons = Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: _busy ? null : () => _run(true),
          child: Text(l.doseTakenLate),
        ),
      );
    } else {
      return const SizedBox.shrink();
    }

    return Padding(padding: const EdgeInsets.only(bottom: 4), child: buttons);
  }
}
