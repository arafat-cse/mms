import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import 'app.dart';
import 'core/reminders/widget_actions.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The Taken / Missed buttons of the home screen widget run this code without the app screen.
  try {
    await HomeWidget.registerInteractivityCallback(widgetBackgroundCallback);
  } catch (e) {
    debugPrint('Home screen widget is not available: $e');
  }
  runApp(
    // No automatic retries: a failed request shows "Try again" instead of hammering the website.
    ProviderScope(retry: (_, _) => null, child: const SmartMmsApp()),
  );
}
