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

  Future<void> _start() async {
    final controller = WebViewController();
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setBackgroundColor(Colors.black);

    // The shipped HTML is loaded first, so the game is available without
    // waiting for a network request or an update check.
    final bundled = await rootBundle.loadString('assets/game.html');
    final cached = await _readCache();
    final firstVersion = cached ?? bundled;

    await controller.loadHtmlString(firstVersion, baseUrl: _gameOrigin);
    if (_disposed) return;
    setState(() => _web = controller);

    // Refresh in the background. A failed/absent connection never replaces
    // the installed game with an error page.
    unawaited(_updateFromInternet(controller, firstVersion));
  }

  Future<String?> _readCache() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File('${dir.path}/swiper-game.html');
      if (await file.exists()) {
        final value = await file.readAsString();
        if (value.length > 10000 && value.toLowerCase().contains('<html')) {
          return value;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> _updateFromInternet(
    WebViewController controller,
    String current,
  ) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 7);
      final request = await client.getUrl(Uri.parse(_gameUrl))
          .timeout(const Duration(seconds: 9));
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      request.headers.set(HttpHeaders.userAgentHeader, 'SwiperApp/2.0');
      final response = await request.close().timeout(const Duration(seconds: 12));
      if (response.statusCode != HttpStatus.ok) return;

      final latest = await utf8.decoder.bind(response).join()
          .timeout(const Duration(seconds: 15));
      if (latest.length < 10000 ||
          !latest.toLowerCase().contains('<html') ||
          latest == current) {
        return;
      }

      final dir = await getApplicationSupportDirectory();
      final temp = File('${dir.path}/swiper-game.html.tmp');
      final cache = File('${dir.path}/swiper-game.html');
      await temp.writeAsString(latest, flush: true);
      await temp.rename(cache.path);

      if (!_disposed) {
        await controller.loadHtmlString(latest, baseUrl: _gameOrigin);
      }
    } catch (_) {
      // Offline startup is intentionally silent; the bundled game remains.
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
      body: controller == null
          ? const SizedBox.expand()
          : WebViewWidget(controller: controller),
    );
  }
}
