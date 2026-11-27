import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/auth_controller.dart';
import 'network/api_client.dart';
import 'storage/session_storage.dart';

final sessionStorageProvider = Provider<SessionStorage>((ref) => SessionStorage());

/// One API client for the whole app. A 401 / "must change password" from any call updates the login state.
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  client.onUnauthorized = (error) => ref.read(authProvider.notifier).sessionEnded(error);
  client.onMustChangePassword = (_) => ref.read(authProvider.notifier).mustChangePassword();
  return client;
});
