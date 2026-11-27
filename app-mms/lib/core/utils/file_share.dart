import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Saves a downloaded file (CSV) to the app's temp folder and opens the Android share sheet
/// (Drive, WhatsApp, email, Files…).
Future<void> shareFile(Uint8List bytes, String fileName, {String mime = 'text/csv'}) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path, mimeType: mime)], subject: fileName),
  );
}
