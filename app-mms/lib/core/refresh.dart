import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/auth_controller.dart';
import '../features/board/board_data.dart';
import '../features/boxes/boxes_data.dart';
import '../features/diabetes/diabetes_data.dart';
import '../features/history/history_data.dart';
import '../features/logins/logins_data.dart';
import '../features/medicines/medicines_data.dart';
import '../features/members/members_data.dart';

/// After any change, reload everything that may show it (the website does the same with a page reload).
/// Providers are auto-dispose, so only the screens that are open fetch again.
void refreshFamilyData(WidgetRef ref) {
  ref.invalidate(boardProvider);
  ref.invalidate(membersProvider);
  ref.invalidate(memberProvider);
  ref.invalidate(memberFormOptionsProvider);
  ref.invalidate(compartmentsProvider);
  ref.invalidate(medicinesPageProvider);
  ref.invalidate(medicineProvider);
  ref.invalidate(boxesProvider);
  ref.invalidate(boxProvider);
  ref.invalidate(historyProvider);
  ref.invalidate(diabeticMembersProvider);
  ref.invalidate(diabetesOverviewProvider);
  ref.invalidate(glucoseLogProvider);
  ref.invalidate(insulinProvider);
  ref.invalidate(loginsProvider);
  // "Has a diabetic member" can change after editing a member.
  ref.read(authProvider.notifier).refreshMe();
}
