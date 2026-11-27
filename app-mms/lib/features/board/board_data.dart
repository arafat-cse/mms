import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../models/models.dart';

final boardProvider = FutureProvider.autoDispose<Board>((ref) async {
  final json = await ref.watch(apiClientProvider).get('/board');
  return Board.fromJson(asJson(json));
});
