import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_controller.dart';
import '../../features/auth/change_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/board/board_screen.dart';
import '../../features/boxes/box_settings_screen.dart';
import '../../features/boxes/boxes_screen.dart';
import '../../features/diabetes/diabetes_list_screen.dart';
import '../../features/diabetes/diabetes_member_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/logins/logins_screen.dart';
import '../../features/medicines/medicine_edit_screen.dart';
import '../../features/medicines/medicine_wizard_screen.dart';
import '../../features/medicines/medicines_screen.dart';
import '../../features/medicines/schedule_form_screen.dart';
import '../../features/members/member_form_screen.dart';
import '../../features/members/members_screen.dart';
import '../../features/prescription/prescription_scan_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/reminders/reminders_screen.dart';
import '../../features/shell/home_shell.dart';
import '../../features/shell/more_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

int? _intParam(GoRouterState state, String name) =>
    int.tryParse(state.pathParameters[name] ?? state.uri.queryParameters[name] ?? '');

final routerProvider = Provider<GoRouter>((ref) {
  // go_router listens to this; it changes whenever the login state changes.
  final authChanges = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, _) => authChanges.value++);
  ref.onDispose(authChanges.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/home',
    refreshListenable: authChanges,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final path = state.matchedLocation;
      if (auth.status == AuthStatus.loading) return path == '/splash' ? null : '/splash';
      if (!auth.isSignedIn) return path == '/login' ? null : '/login';
      if (auth.mustChangePassword) return path == '/change-password' ? null : '/change-password';
      if (path == '/login' || path == '/splash') return '/home';
      if (path == '/logins' && (!auth.isOwner || auth.isMemberLogin)) return '/more';
      if (path == '/members/new' && auth.isMemberLogin) return '/members';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/change-password', builder: (_, _) => const ChangePasswordScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, _) => const BoardScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/medicines',
              builder: (_, state) => MedicinesScreen(memberId: _intParam(state, 'member')),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/members', builder: (_, _) => const MembersScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/more', builder: (_, _) => const MoreScreen()),
          ]),
        ],
      ),
      // Full-screen pages above the bottom bar.
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/members/new',
        builder: (_, _) => const MemberFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/members/:id/edit',
        builder: (_, state) => MemberFormScreen(memberId: _intParam(state, 'id')),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/medicine/new',
        builder: (_, state) => MedicineWizardScreen(
          memberId: _intParam(state, 'member'),
          insulin: state.uri.queryParameters['kind'] == 'insulin',
        ),
      ),
      // Before '/medicine/:id' so "scan" is not read as an id.
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/medicine/scan',
        builder: (_, state) => PrescriptionScanScreen(memberId: _intParam(state, 'member')),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/medicine/:id',
        builder: (_, state) => MedicineEditScreen(medicineId: _intParam(state, 'id')!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/medicine/:id/times/new',
        builder: (_, state) => ScheduleFormScreen(medicineId: _intParam(state, 'id')!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/medicine/:id/times/:sid',
        builder: (_, state) => ScheduleFormScreen(
          medicineId: _intParam(state, 'id')!,
          scheduleId: _intParam(state, 'sid'),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/boxes',
        builder: (_, _) => const BoxesScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/boxes/:id/settings',
        builder: (_, state) => BoxSettingsScreen(boxId: _intParam(state, 'id')!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/diabetes',
        builder: (_, _) => const DiabetesListScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/diabetes/:id',
        builder: (_, state) => DiabetesMemberScreen(memberId: _intParam(state, 'id')!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/logins',
        builder: (_, _) => const LoginsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/reminders',
        builder: (_, _) => const RemindersScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/profile',
        builder: (_, _) => const ProfileScreen(),
      ),
    ],
  );
});
