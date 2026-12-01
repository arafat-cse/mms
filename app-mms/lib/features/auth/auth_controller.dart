import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import '../../core/push/push_service.dart';
import '../../core/reminders/dose_background.dart';
import '../../core/reminders/dose_notifier.dart';
import '../../core/reminders/local_reminders.dart';
import '../../core/reminders/widget_updater.dart';
import '../../core/storage/session_storage.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';

enum AuthStatus { loading, signedOut, signedIn }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.family,
    this.message,
    this.ended = false,
  });

  const AuthState.loading() : this(status: AuthStatus.loading);

  const AuthState.signedOut([String? message, bool ended = false])
      : this(status: AuthStatus.signedOut, message: message, ended: ended);

  final AuthStatus status;
  final User? user;
  final Family? family;

  /// Why the person was logged out (shown on the login screen once).
  final String? message;

  /// The login ended by itself (token removed); the login screen says so when [message] is null.
  final bool ended;

  bool get isSignedIn => status == AuthStatus.signedIn;
  bool get mustChangePassword => user?.mustChangePassword ?? false;
  bool get isOwner => user?.isOwner ?? false;

  /// A login that sees only one member (no adding/removing members, no logins).
  bool get isMemberLogin => user?.isMemberLogin ?? false;

  AuthState copyWith({User? user, Family? family}) => AuthState(
        status: status,
        user: user ?? this.user,
        family: family ?? this.family,
      );
}

final authProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Holds who is logged in. The token lives in secure storage; the user comes from `GET /me`.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(restore);
    return const AuthState.loading();
  }

  SessionStorage get _storage => ref.read(sessionStorageProvider);

  /// On app start: read the saved token and check it with the website.
  Future<void> restore() async {
    final api = ref.read(apiClientProvider);
    final server = await _storage.readServer();
    final token = await _storage.readToken();
    api.configure(server: server, token: token);
    if (token == null) {
      state = const AuthState.signedOut();
      return;
    }
    try {
      await _loadMe();
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _clear(e.code != null ? e.message : null, true);
      } else {
        // Website not reachable at start: keep the token (next start tries again), show why.
        state = AuthState.signedOut(e.message);
      }
    }
  }

  Future<void> _loadMe() async {
    final json = asJson(await ref.read(apiClientProvider).get('/me'));
    state = AuthState(
      status: AuthStatus.signedIn,
      user: User.fromJson(asJson(json['user'])),
      family: Family.fromJson(asJson(json['family'])),
    );
  }

  Future<void> refreshMe() async {
    try {
      await _loadMe();
    } on ApiException {
      // The caller's screen shows its own error; the login state stays.
    }
  }

  /// Throws [ApiException] with field errors for the login form.
  /// [server] is only used by debug builds (developer testing); the real app has the address built in.
  Future<void> login({
    String? server,
    required String email,
    required String password,
  }) async {
    final api = ref.read(apiClientProvider);
    final normalized = AppConfig.serverEditable && server != null && server.trim().isNotEmpty
        ? SessionStorage.normalizeServer(server)
        : AppConfig.defaultServer;
    api.configure(server: normalized);
    final json = asJson(await api.post('/auth/login', {
      'email': email.trim(),
      'password': password,
      'device_name': 'SmartMMS Android app',
    }));
    final token = asStringOr(json['token']);
    await _storage.writeServer(normalized);
    await _storage.writeToken(token);
    api.token = token;
    state = AuthState(
      status: AuthStatus.signedIn,
      user: User.fromJson(asJson(json['user'])),
      family: Family.fromJson(asJson(json['family'])),
    );
  }

  Future<void> logout() async {
    await ref.read(pushServiceProvider).unregister();
    try {
      await ref.read(apiClientProvider).post('/auth/logout');
    } on ApiException {
      // Logging out locally is enough when the website cannot be reached.
    }
    await _clear();
  }

  /// A 401 from any request: the token was deleted or the account switched off.
  void sessionEnded(ApiException error) {
    if (state.status == AuthStatus.signedOut) return;
    // account_disabled / password_changed carry a message written for people (in the app language).
    _clear(error.code != null ? error.message : null, true);
  }

  void mustChangePassword() {
    final user = state.user;
    if (user == null || user.mustChangePassword) return;
    state = AuthState(
      status: AuthStatus.signedIn,
      family: state.family,
      user: User(
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        isOwner: user.isOwner,
        mustChangePassword: true,
        memberId: user.memberId,
        memberName: user.memberName,
      ),
    );
  }

  /// Throws [ApiException] with field errors.
  Future<void> changePassword({
    required String current,
    required String password,
    required String confirmation,
  }) async {
    await ref.read(apiClientProvider).put('/me/password', {
      'current_password': current,
      'password': password,
      'password_confirmation': confirmation,
    });
    await _loadMe();
  }

  Future<void> updateName(String name) async {
    final json = asJson(await ref.read(apiClientProvider).put('/me', {'name': name.trim()}));
    state = state.copyWith(user: User.fromJson(asJson(json['user'])));
  }

  Future<void> _clear([String? message, bool ended = false]) async {
    await _storage.clearToken();
    ref.read(apiClientProvider).token = null;
    // Nobody's medicines stay on the home screen widget or in the notification shade.
    try {
      final locale = await DoseBackground.savedLocale();
      await WidgetUpdater.signedOut(lookupAppLocalizations(locale), locale.languageCode);
      await DoseNotifier.cancelAll();
      await LocalReminders.cancelAll();
    } catch (_) {
      // The widget / notifications are cosmetic; logging out must not fail because of them.
    }
    state = AuthState.signedOut(message, ended);
  }
}
