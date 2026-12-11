// app/lib/services/app_prefs.dart
import 'dart:convert';
import 'dart:io';

class AppPrefs {
  static String aioStreamsUrl = '';

  static File _getFile() {
    final base = Platform.environment['APPDATA'] ??
        Platform.environment['HOME'] ??
        Directory.systemTemp.path;
    final dir = Directory('$base/meuapp_config');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return File('${dir.path}/prefs.json');
  }

  static Future<void> load() async {
    try {
      final f = _getFile();
      if (!await f.exists()) return;
      final data = jsonDecode(await f.readAsString());
      if (data is Map) {
        aioStreamsUrl = (data['aioStreamsUrl'] ?? '').toString();
      }
    } catch (_) {}
  }

  static Future<void> saveAioUrl(String url) async {
    aioStreamsUrl = url.trim();
    try {
      final f = _getFile();
      await f.writeAsString(jsonEncode({'aioStreamsUrl': aioStreamsUrl}));
    } catch (_) {}
  }
}

