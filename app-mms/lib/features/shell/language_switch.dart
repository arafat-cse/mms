import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/locale_controller.dart';

/// English | বাংলা toggle, used on the login screen and in More.
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider).languageCode;
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'bn', label: Text('বাংলা')),
        ButtonSegment(value: 'en', label: Text('English')),
      ],
      selected: {current},
      showSelectedIcon: false,
      onSelectionChanged: (s) => ref.read(localeProvider.notifier).setLanguage(s.first),
    );
  }
}
