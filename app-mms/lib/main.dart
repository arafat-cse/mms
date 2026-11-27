import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  runApp(
    // No automatic retries: a failed request shows "Try again" instead of hammering the website.
    ProviderScope(retry: (_, _) => null, child: const SmartMmsApp()),
  );
}
