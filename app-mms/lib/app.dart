import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/locale_controller.dart';
import 'core/push/push_service.dart';
import 'core/reminders/local_reminders.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_controller.dart';
import 'l10n/app_localizations.dart';

class SmartMmsApp extends ConsumerStatefulWidget {
  const SmartMmsApp({super.key});

  @override
  ConsumerState<SmartMmsApp> createState() => _SmartMmsAppState();
}

class _SmartMmsAppState extends ConsumerState<SmartMmsApp> {
  @override
  void initState() {
    super.initState();
    final push = ref.read(pushServiceProvider);
    final l = lookupAppLocalizations(ref.read(localeProvider));
    push.init(
      onOpen: (route) => ref.read(routerProvider).go(route),
      channelName: l.notificationChannelName,
      channelDescription: l.notificationChannelDesc,
    ).then((_) => _registerIfReady());

    // Logged in (with a real password) → tell the website where to send alerts.
    ref.listenManual(authProvider, (previous, next) {
      final wasReady = previous != null && previous.isSignedIn && !previous.mustChangePassword;
      if (!wasReady) _registerIfReady();
    });
    // Language changed → alerts come in the new language.
    ref.listenManual(localeProvider, (_, _) => _registerIfReady());
  }

  void _registerIfReady() {
    final auth = ref.read(authProvider);
    if (auth.isSignedIn && !auth.mustChangePassword) {
      // The reminders at dose time are the phone's own: they need the notification permission even
      // when Firebase is not set up.
      LocalReminders.requestPermissions();
      ref.read(pushServiceProvider).register();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
