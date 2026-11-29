import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_core/webview_core.dart';
import 'package:window_manager/window_manager.dart';

const _gameUrl = 'https://raw.githubusercontent.com/playswiper/Swiper/main/index.html';
const _gameOrigin = 'https://www.playswiper.com/';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(1180, 780),
      minimumSize: Size(360, 520),
      center: true,
      backgroundColor: Colors.black,
      title: 'Swiper',
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }
  runApp(const SwiperApp());
}

class SwiperApp extends StatelessWidget {
  const SwiperApp({super.key});
  @override
  Widget build(BuildContext context) => const MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Swiper',
        color: Colors.black,
        home: GameSurface(),
      );
}

class GameSurface extends StatefulWidget {
  const GameSurface({super.key});
  @override
  State<GameSurface> createState() => _GameSurfaceState();
}

class _GameSurfaceState extends State<GameSurface> {
  WebViewController? _web;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<String> _injectOfflineBridge(String html) async {
    final bridge = await rootBundle.loadString('assets/offline-bridge.js');
    final snapshot = await _readOfflineSnapshot();
    final snapshotJson = snapshot == null ? '' : jsonEncode(snapshot).replaceAll('<', r'\u003c');
    final snapshotScript = snapshot == null ? '' : '<script>window.__SWIPER_OFFLINE_SNAPSHOT__=' + snapshotJson + ';</script>';
    final payload = snapshotScript + '<script>$bridge</script>';
    final head = html.toLowerCase().indexOf('<head');
    if (head >= 0) {
      final start = html.indexOf('>', head);
      if (start >= 0) return html.substring(0, start + 1) + payload + html.substring(start + 1);
    }
    return payload + html;
  }


  Future<Map<String, dynamic>?> _readOfflineSnapshot() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File(dir.path + Platform.pathSeparator + 'swiper-offline-data.txt');
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, dynamic> && decoded['tables'] is Map) return decoded;
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>?> _fetchPublicRows(
    HttpClient client,
    String baseUrl,
    String key,
    String table,
    String query,
  ) async {
    try {
      final request = await client.getUrl(Uri.parse(baseUrl + '/rest/v1/' + table + '?' + query))
          .timeout(const Duration(seconds: 6));
      request.headers.set('apikey', key);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer ' + key);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(const Duration(seconds: 7));
      if (response.statusCode != HttpStatus.ok) return null;
      final body = await utf8.decoder.bind(response).join().timeout(const Duration(seconds: 8));
      final decoded = jsonDecode(body);
      if (decoded is! List) return null;
      return decoded.whereType<Map>().map((row) => Map<String, dynamic>.from(row)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _syncOfflineSnapshot(String html) async {
    final url = RegExp(r'SUPABASE_URL="([^"]+)"').firstMatch(html)?.group(1);
    final key = RegExp(r'SUPABASE_KEY="([^"]+)"').firstMatch(html)?.group(1);
    if (url == null || key == null) return;
    final baseUrl = url.replaceFirst(RegExp(r'/+
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File(dir.path + Platform.pathSeparator + 'swiper-offline-reference.txt');
      const text = '''
SWIPER OFFLINE DATA REFERENCE
=============================

Public read-only tables cached by the native app:

public.swipe_scores
  id, player_name, score, mode, difficulty, created_at, user_id
  Used for: saved leaderboard results.

public.swiper_levels
  id, user_id, creator_name, title, difficulty, pattern,
  preview_image, video_background, created_at
  Used for: saved community levels.

Only successful public GET responses are cached. The app does not cache
private profile data, chat, credentials, moderation records, wallet data,
or private database schemas. It does not replay writes while offline.

Shop, purchases, multiplayer, matchmaking, friends, chat, calls, trades,
radio, challenges, invites, publishing, and account changes need a live
connection and are grayed out while offline.

This is a safe offline reference, not a database backup.
''';
      await file.writeAsString(text, flush: true);
    } catch (_) {}
  }

  Future<void> _start() async {
    final controller = WebViewController();
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setBackgroundColor(Colors.black);
    await _writeOfflineReference();

    final bundled = await rootBundle.loadString('assets/game.html');
    final cached = await _readCache();
    final html = await _injectOfflineBridge(cached ?? bundled);
    await controller.loadHtmlString(html, baseUrl: _gameOrigin);
    if (_disposed) return;
    setState(() => _web = controller);
    unawaited(_syncOfflineSnapshot(cached ?? bundled));
    unawaited(_updateFromInternet(controller, cached ?? bundled));
  }

  Future<String?> _readCache() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File(dir.path + Platform.pathSeparator + 'swiper-game.html');
      if (await file.exists()) {
        final value = await file.readAsString();
        if (value.length > 10000 && value.toLowerCase().contains('<html')) return value;
      }
    } catch (_) {}
    return null;
  }

  Future<void> _updateFromInternet(WebViewController controller, String current) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 7);
      final request = await client.getUrl(Uri.parse(_gameUrl)).timeout(const Duration(seconds: 9));
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      request.headers.set(HttpHeaders.userAgentHeader, 'SwiperApp/2.1');
      final response = await request.close().timeout(const Duration(seconds: 12));
      if (response.statusCode != HttpStatus.ok) return;
      final latest = await utf8.decoder.bind(response).join().timeout(const Duration(seconds: 15));
      if (latest.length < 10000 || !latest.toLowerCase().contains('<html') || latest == current) return;

      final dir = await getApplicationSupportDirectory();
      final temp = File(dir.path + Platform.pathSeparator + 'swiper-game.html.tmp');
      final cache = File(dir.path + Platform.pathSeparator + 'swiper-game.html');
      await temp.writeAsString(latest, flush: true);
      await temp.rename(cache.path);
      if (!_disposed) {
        unawaited(_syncOfflineSnapshot(latest));
      await controller.loadHtmlString(await _injectOfflineBridge(latest), baseUrl: _gameOrigin);
      }
    } catch (_) {
      // Offline startup is intentionally silent; bundled/cached game remains available.
    } finally {
      client?.close(force: true);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _web?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _web;
    return Scaffold(
      backgroundColor: Colors.black,
      body: controller == null ? const SizedBox.expand() : WebViewWidget(controller: controller),
    );
  }
}
), '');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final previous = await _readOfflineSnapshot() ?? <String, dynamic>{'tables': <String, dynamic>{}};
      final tables = Map<String, dynamic>.from(previous['tables'] as Map? ?? {});
      final scores = await _fetchPublicRows(
        client, baseUrl, key, 'swipe_scores',
        'select=id,player_name,score,mode,difficulty,created_at,user_id&order=score.desc&limit=1000',
      );
      final levels = await _fetchPublicRows(
        client, baseUrl, key, 'swiper_levels',
        'select=id,user_id,creator_name,title,difficulty,pattern,created_at&order=created_at.desc&limit=100',
      );
      if (scores != null) {
        tables['swipe_scores'] = {
          'columns': scores.isEmpty
              ? ['id', 'player_name', 'score', 'mode', 'difficulty', 'created_at', 'user_id']
              : scores.first.keys.toList(),
          'rows': scores,
        };
      }
      if (levels != null) {
        tables['swiper_levels'] = {
          'columns': levels.isEmpty
              ? ['id', 'user_id', 'creator_name', 'title', 'difficulty', 'pattern', 'created_at']
              : levels.first.keys.toList(),
          'rows': levels,
        };
      }
      if (scores == null && levels == null) return;
      final snapshot = {
        'generatedAt': DateTime.now().toUtc().toIso8601String(),
        'tables': tables,
      };
      final dir = await getApplicationSupportDirectory();
      final file = File(dir.path + Platform.pathSeparator + 'swiper-offline-data.txt');
      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(snapshot), flush: true);
    } catch (_) {
      // Offline snapshot refresh must never interrupt a game session.
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _writeOfflineReference() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File(dir.path + Platform.pathSeparator + 'swiper-offline-reference.txt');
      const text = '''
SWIPER OFFLINE DATA REFERENCE
=============================

Public read-only tables cached by the native app:

public.swipe_scores
  id, player_name, score, mode, difficulty, created_at, user_id
  Used for: saved leaderboard results.

public.swiper_levels
  id, user_id, creator_name, title, difficulty, pattern,
  preview_image, video_background, created_at
  Used for: saved community levels.

Only successful public GET responses are cached. The app does not cache
private profile data, chat, credentials, moderation records, wallet data,
or private database schemas. It does not replay writes while offline.

Shop, purchases, multiplayer, matchmaking, friends, chat, calls, trades,
radio, challenges, invites, publishing, and account changes need a live
connection and are grayed out while offline.

This is a safe offline reference, not a database backup.
''';
      await file.writeAsString(text, flush: true);
    } catch (_) {}
  }

  Future<void> _start() async {
    final controller = WebViewController();
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setBackgroundColor(Colors.black);
    await _writeOfflineReference();

    final bundled = await rootBundle.loadString('assets/game.html');
    final cached = await _readCache();
    final html = await _injectOfflineBridge(cached ?? bundled);
    await controller.loadHtmlString(html, baseUrl: _gameOrigin);
    if (_disposed) return;
    setState(() => _web = controller);
    unawaited(_updateFromInternet(controller, cached ?? bundled));
  }

  Future<String?> _readCache() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File(dir.path + Platform.pathSeparator + 'swiper-game.html');
      if (await file.exists()) {
        final value = await file.readAsString();
        if (value.length > 10000 && value.toLowerCase().contains('<html')) return value;
      }
    } catch (_) {}
    return null;
  }

  Future<void> _updateFromInternet(WebViewController controller, String current) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 7);
      final request = await client.getUrl(Uri.parse(_gameUrl)).timeout(const Duration(seconds: 9));
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      request.headers.set(HttpHeaders.userAgentHeader, 'SwiperApp/2.1');
      final response = await request.close().timeout(const Duration(seconds: 12));
      if (response.statusCode != HttpStatus.ok) return;
      final latest = await utf8.decoder.bind(response).join().timeout(const Duration(seconds: 15));
      if (latest.length < 10000 || !latest.toLowerCase().contains('<html') || latest == current) return;

      final dir = await getApplicationSupportDirectory();
      final temp = File(dir.path + Platform.pathSeparator + 'swiper-game.html.tmp');
      final cache = File(dir.path + Platform.pathSeparator + 'swiper-game.html');
      await temp.writeAsString(latest, flush: true);
      await temp.rename(cache.path);
      if (!_disposed) {
        await controller.loadHtmlString(await _injectOfflineBridge(latest), baseUrl: _gameOrigin);
      }
    } catch (_) {
      // Offline startup is intentionally silent; bundled/cached game remains available.
    } finally {
      client?.close(force: true);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _web?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _web;
    return Scaffold(
      backgroundColor: Colors.black,
      body: controller == null ? const SizedBox.expand() : WebViewWidget(controller: controller),
    );
  }
}
