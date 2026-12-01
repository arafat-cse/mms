import 'dose_background.dart';

/// A button on the home screen widget was pressed (home_widget background callback; runs without the
/// app screen). The Kotlin widget builds `smartmms://dose?action=confirm|miss&id=N`.
@pragma('vm:entry-point')
Future<void> widgetBackgroundCallback(Uri? uri) async {
  if (uri == null || uri.host != 'dose') return;
  final id = int.tryParse(uri.queryParameters['id'] ?? '');
  final action = uri.queryParameters['action'];
  if (id == null || (action != 'confirm' && action != 'miss')) return;

  // On success or "already closed" the widget is redrawn with the new state by apply().
  await DoseBackground.apply([id], taken: action == 'confirm');
}
