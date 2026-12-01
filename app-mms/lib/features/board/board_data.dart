import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/locale_controller.dart';
import '../../core/providers.dart';
import '../../core/reminders/dose_background.dart';
import '../../models/models.dart';

final boardProvider = FutureProvider.autoDispose<Board>((ref) async {
  final json = await ref.watch(apiClientProvider).get('/board');
  final board = Board.fromJson(asJson(json));
  // Keep the home screen widget and the reminder on the screen in step with what the website says
  // (a dose taken on the box, on another phone or here).
  unawaited(DoseBackground.afterBoardLoaded(board, ref.read(localeProvider)));
  return board;
});
