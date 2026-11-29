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
    final payload = '<style>.swiper-offline-disabled{opacity:.30!important;filter:grayscale(1)!important;cursor:not-allowed!important;pointer-events:none!important}</style><script>$bridge</script>';
    final head = html.toLowerCase().indexOf('<head');
    if (head >= 0) {
      final start = html.indexOf('>', head);
      if (start >= 0) return html.substring(0, start + 1) + payload + html.substring(start + 1);
    }
    return payload + html;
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
