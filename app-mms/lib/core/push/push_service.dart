import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_exception.dart';
import '../providers.dart';

/// Firebase project values, given at build time (see README "Push notifications"):
/// `--dart-define-from-file=firebase.json` with FIREBASE_API_KEY, FIREBASE_APP_ID,
/// FIREBASE_SENDER_ID, FIREBASE_PROJECT_ID. Without them the app works, only without alerts.
class FirebaseSettings {
  FirebaseSettings._();

  static const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

  static bool get configured =>
      !kIsWeb && apiKey.isNotEmpty && appId.isNotEmpty && senderId.isNotEmpty && projectId.isNotEmpty;

  static FirebaseOptions get options => const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: senderId,
        projectId: projectId,
      );
}

enum PushStatus { notConfigured, starting, denied, enabled, failed }

final pushStatusProvider = NotifierProvider<PushStatusNotifier, PushStatus>(PushStatusNotifier.new);

class PushStatusNotifier extends Notifier<PushStatus> {
  @override
  PushStatus build() => FirebaseSettings.configured ? PushStatus.starting : PushStatus.notConfigured;

  void set(PushStatus value) => state = value;
}

final pushServiceProvider = Provider<PushService>((ref) => PushService(ref));

/// Receives alerts from the website (missed dose, temperature, box offline) through Firebase
/// Cloud Messaging and registers this phone with the website.
class PushService {
  PushService(this._ref);

  final Ref _ref;
  final _local = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String? _token;
  String _channelName = 'Alerts';

  static const channelId = 'smartmms_alerts';

  /// Called once at app start. [onOpen] gets the page to open when a notification is tapped.
  Future<void> init({
    required void Function(String route) onOpen,
    required String channelName,
    required String channelDescription,
  }) async {
    if (!FirebaseSettings.configured || _ready) return;
    _channelName = channelName;
    try {
      await Firebase.initializeApp(options: FirebaseSettings.options);

      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (response) {
          final route = response.payload;
          if (route != null && route.isNotEmpty) onOpen(route);
        },
      );
      // The website sends with this channel; it must exist before the first alert.
      await _local
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(AndroidNotificationChannel(
            channelId,
            channelName,
            description: channelDescription,
            importance: Importance.high,
          ));

      // App open: Firebase does not show the alert itself, so show it here.
      FirebaseMessaging.onMessage.listen(_showForeground);
      // App in the background / closed and the alert tapped.
      FirebaseMessaging.onMessageOpenedApp.listen((m) => onOpen(_route(m)));
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) onOpen(_route(initial));

      // Registration tokens are what the website sends to (FCM HTTP v1 `message.token`).
      // firebase_messaging 17 marks them deprecated in favour of installation ids; they still work.
      // ignore: deprecated_member_use
      FirebaseMessaging.instance.onTokenRefresh.listen((token) {
        _token = token;
        unawaited(register());
      });
      _ready = true;
    } catch (e) {
      debugPrint('Push init failed: $e');
      _setStatus(PushStatus.failed);
    }
  }

  static String _route(RemoteMessage m) {
    final route = m.data['route'];
    return route is String && route.startsWith('/') ? route : '/home';
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;
    await _local.show(
      id: message.hashCode & 0x7fffffff,
      title: n.title,
      body: n.body,
      payload: _route(message),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(n.body ?? ''),
        ),
      ),
    );
  }

  /// After login (and after the password is changed) and when the language changes:
  /// asks for permission once and tells the website this phone's token and language.
  Future<void> register() async {
    if (!_ready) return;
    final api = _ref.read(apiClientProvider);
    if (!api.hasToken) return;
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        _setStatus(PushStatus.denied);
        return;
      }
      // ignore: deprecated_member_use
      _token ??= await FirebaseMessaging.instance.getToken();
      final token = _token;
      if (token == null) {
        _setStatus(PushStatus.failed);
        return;
      }
      await api.post('/push-tokens', {
        'token': token,
        'platform': 'android',
        'locale': api.language,
      });
      _setStatus(PushStatus.enabled);
    } on ApiException catch (e) {
      // must_change_password: registered again after the new password is saved.
      if (!e.isForbidden) _setStatus(PushStatus.failed);
    } catch (e) {
      debugPrint('Push register failed: $e');
      _setStatus(PushStatus.failed);
    }
  }

  /// Before logout: this phone stops getting the family's alerts.
  Future<void> unregister() async {
    final token = _token;
    if (!_ready || token == null) return;
    try {
      await _ref.read(apiClientProvider).delete('/push-tokens', {'token': token});
    } catch (_) {
      // The website also removes it together with the login token.
    }
  }

  void _setStatus(PushStatus status) => _ref.read(pushStatusProvider.notifier).set(status);
}
