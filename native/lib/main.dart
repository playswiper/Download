import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:flutter/scheduler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/window_manager.dart';

const bg = Color(0xFF080B11), panel = Color(0xFF111823), border = Color(0xFF29384A);
const blue = Color(0xFF83BFFF), gold = Color(0xFFE5BD76), muted = Color(0xFF8C9BAD);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    await windowManager.ensureInitialized();
    const opts = WindowOptions(size: Size(1180, 780), minimumSize: Size(820, 600),
      center: true, backgroundColor: bg, title: 'Swiper', titleBarStyle: TitleBarStyle.hidden);
    await windowManager.waitUntilReadyToShow(opts, () async {
      await windowManager.show(); await windowManager.focus();
    });
  }
  runApp(const SwiperApp());
}

class SwiperApp extends StatelessWidget {
  const SwiperApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Swiper', debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: blue, secondary: gold, surface: panel),
      useMaterial3: true, splashFactory: InkSparkle.splashFactory),
    home: const HomeScreen(),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController glow = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat(reverse: true);
  @override void dispose() { glow.dispose(); super.dispose(); }
  Future<void> online() async {
    final ok = await launchUrl(Uri.parse('https://playswiper.com/?native=1'), mode: LaunchMode.externalApplication);
    if (!ok && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open Swiper online.')));
  }
  void practice() => Navigator.of(context).push(PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (_, a, __) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Curves.easeOutCubic), child: const PracticeScreen())));
  @override Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(body: Stack(children: [
      Positioned.fill(child: AnimatedBuilder(animation: glow, builder: (_, __) => CustomPaint(painter: AmbientPainter(glow.value)))),
      SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(28, 20, 28, 12), child: Row(children: [
          SvgPicture.asset('assets/swiper-icon.svg', width: 42, height: 42, placeholderBuilder: (_) => const Icon(Icons.bolt, color: blue, size: 38)),
          const SizedBox(width: 12), const Text('SWIPER', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2.6)),
          const Spacer(), const Pill('NATIVE EDITION'),
          if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS))
            IconButton(onPressed: () => windowManager.minimize(), icon: const Icon(Icons.minimize_rounded)),
        ])),
        Expanded(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1060),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
            child: wide ? Row(children: [
              Expanded(flex: 6, child: HeroCopy(onOnline: online, onPractice: practice)),
              const SizedBox(width: 28), const Expanded(flex: 5, child: PreviewCard()),
            ]) : SingleChildScrollView(child: Column(children: [
              const HeroCopyMobile(), const SizedBox(height: 25), const PreviewCard(),
              const SizedBox(height: 22), ActionsRow(onOnline: online, onPractice: practice),
            ])))))),
        const Padding(padding: EdgeInsets.fromLTRB(22, 8, 22, 18), child: Row(children: [
          Text('BUILT FOR THE QUICK-THINKING.', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
          Spacer(), Text('PLAY  ·  DODGE  ·  SURVIVE', style: TextStyle(color: Color(0xFF657589), fontSize: 10, letterSpacing: 1.5)),
        ])),
      ])),
      const NativeDock(),
    ]));
  }
}

class HeroCopy extends StatelessWidget {
  final VoidCallback onOnline, onPractice;
  const HeroCopy({required this.onOnline, required this.onPractice});
  @override Widget build(BuildContext context) => Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Pill('THE ARCADE EXPERIENCE'), const SizedBox(height: 22),
    const Text('ONE MOVE.\nONE MORE\nSECOND.', style: TextStyle(fontSize: 60, height: .98, fontWeight: FontWeight.w900, letterSpacing: -2.6)),
    const SizedBox(height: 18), const Text('Read the lanes. Find the gap. Keep moving.', style: TextStyle(fontSize: 17, color: muted, height: 1.5)),
    const SizedBox(height: 32), ActionsRow(onOnline: onOnline, onPractice: onPractice),
    const SizedBox(height: 22), const Row(children: [
      Icon(Icons.offline_bolt_rounded, color: gold, size: 17), SizedBox(width: 8),
      Text('Practice runs locally — no connection needed.', style: TextStyle(color: muted, fontSize: 12)),
    ]),
  ]);
}
class HeroCopyMobile extends StatelessWidget {
  const HeroCopyMobile();
  @override Widget build(BuildContext context) => const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Pill('THE ARCADE EXPERIENCE'), SizedBox(height: 22),
    Text('ONE MOVE.\nONE MORE\nSECOND.', style: TextStyle(fontSize: 48, height: .98, fontWeight: FontWeight.w900, letterSpacing: -2)),
    SizedBox(height: 18), Text('Read the lanes. Find the gap. Keep moving.', style: TextStyle(fontSize: 16, color: muted, height: 1.5)),
  ]);
}
class ActionsRow extends StatelessWidget {
  final VoidCallback onOnline, onPractice;
  const ActionsRow({required this.onOnline, required this.onPractice});
  @override Widget build(BuildContext context) => Wrap(spacing: 12, runSpacing: 12, children: [
    SizedBox(height: 54, child: FilledButton.icon(onPressed: onPractice, icon: const Icon(Icons.sports_esports_rounded),
      label: const Text('PLAY PRACTICE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .7)),
      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE9EEF5), foregroundColor: const Color(0xFF101722),
        padding: const EdgeInsets.symmetric(horizontal: 23), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))))),
    SizedBox(height: 54, child: OutlinedButton.icon(onPressed: onOnline, icon: const Icon(Icons.public_rounded),
      label: const Text('PLAY ONLINE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .7)),
      style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFE6EDF7), side: const BorderSide(color: border),
        padding: const EdgeInsets.symmetric(horizontal: 22), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))))),
  ]);
}
class Pill extends StatelessWidget {
  final String text; const Pill(this.text);
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(color: const Color(0xFF172231), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0xFF34475E))),
    child: Text(text, style: const TextStyle(color: blue, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.25)));
}
class PreviewCard extends StatelessWidget {
  const PreviewCard();
  @override Widget build(BuildContext context) => Container(height: 370, width: double.infinity,
    decoration: BoxDecoration(color: const Color(0xCC0D131D), borderRadius: BorderRadius.circular(28), border: Border.all(color: border),
      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 45, offset: Offset(0, 22))]),
    child: Stack(children: [
      Positioned.fill(child: ClipRRect(borderRadius: BorderRadius.circular(28), child: CustomPaint(painter: PreviewPainter()))),
      const Positioned(left: 22, top: 20, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PRACTICE ARENA', style: TextStyle(color: muted, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.8)),
        SizedBox(height: 5), Text('Stay in motion.', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      ])),
      const Positioned(right: 22, top: 20, child: Pill('OFFLINE READY')),
      const Positioned(left: 22, bottom: 20, child: Row(children: [
        Icon(Icons.keyboard_double_arrow_up_rounded, color: blue, size: 18), SizedBox(width: 5),
        Text('SWITCH LANES', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w800)),
      ])),
    ]));
}

class NativeDock extends StatelessWidget {
  const NativeDock({super.key});
  Future<void> fullscreen(BuildContext context) async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final active = await windowManager.isFullScreen(); await windowManager.setFullScreen(!active);
    } else {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      Future.delayed(const Duration(seconds: 4), () => SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    }
  }
  Future<void> exit() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) { await windowManager.destroy(); }
    else { await SystemNavigator.pop(); }
  }
  @override Widget build(BuildContext context) => Positioned(bottom: 12, left: 0, right: 0,
    child: Center(child: Container(padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: const Color(0xE6090D14), border: Border.all(color: const Color(0xFF35465B)),
        borderRadius: BorderRadius.circular(15), boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 26, offset: Offset(0, 10))]),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        TextButton.icon(onPressed: () => fullscreen(context), icon: const Icon(Icons.fullscreen_rounded, size: 17),
          label: const Text('Full screen'), style: TextButton.styleFrom(foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10))),
        const SizedBox(width: 4),
        TextButton.icon(onPressed: exit, icon: const Icon(Icons.close_rounded, size: 17), label: const Text('Exit'),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFFFFC4CA), backgroundColor: const Color(0xFF281B21), padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10))),
      ]))));
}

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});
  @override State<PracticeScreen> createState() => _PracticeScreenState();
}
class Spike { double x; final int lane; Spike(this.x, this.lane); }
class _PracticeScreenState extends State<PracticeScreen> with SingleTickerProviderStateMixin {
  late final Ticker ticker = createTicker(tick);
  Duration last = Duration.zero;
  final List<Spike> spikes = [];
  final math.Random random = math.Random();
  int lane = 0, score = 0, best = 0;
  double elapsed = 0, spawn = 0;
  bool paused = false, over = false, started = false;
  @override void initState() { super.initState(); ticker.start(); }
  @override void dispose() { ticker.dispose(); super.dispose(); }
  void tick(Duration now) {
    if (!started || paused || over) { last = now; return; }
    final dt = (last == Duration.zero ? 0.0 : (now - last).inMicroseconds / 1000000).clamp(0.0, .05).toDouble();
    last = now; if (dt <= 0) return;
    elapsed += dt; spawn += dt;
    final interval = .9 - math.min(.35, elapsed * .002);
    if (spawn >= interval) { spawn = 0; spikes.add(Spike(1.08, random.nextInt(2))); }
    for (final spike in spikes) { spike.x -= dt * (.42 + math.min(.55, elapsed * .004)); }
    spikes.removeWhere((s) => s.x < -.15);
    score = (elapsed * 10).floor();
    for (final spike in spikes) {
      if (spike.lane == lane && spike.x < .23 && spike.x > .10) { over = true; best = math.max(best, score); break; }
    }
    if (mounted) setState(() {});
  }
  void start({bool reset = false}) => setState(() {
    if (reset) { spikes.clear(); elapsed = 0; spawn = 0; score = 0; lane = 0; }
    over = false; paused = false; started = true; last = Duration.zero;
  });
  void move(int value) { if (!over && !paused) setState(() => lane = value); }
  void swipe(DragEndDetails d) { final v = d.primaryVelocity ?? 0; if (v.abs() >= 40) move(v < 0 ? 0 : 1); }
  @override Widget build(BuildContext context) => Scaffold(body: Stack(children: [
    const Positioned.fill(child: CustomPaint(painter: AmbientPainter(.4))),
    SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(22, 14, 22, 86), child: Column(children: [
      Row(children: [
        IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
        const SizedBox(width: 8), const Text('PRACTICE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
        const Spacer(), ScoreChip(label: 'SCORE', value: score.toString()), const SizedBox(width: 8), ScoreChip(label: 'BEST', value: best.toString()),
      ]),
      const SizedBox(height: 16),
      Expanded(child: GestureDetector(behavior: HitTestBehavior.opaque, onVerticalDragEnd: swipe, onTap: () => move(1 - lane),
        child: Container(width: double.infinity, decoration: BoxDecoration(color: const Color(0xE90D141E), borderRadius: BorderRadius.circular(26), border: Border.all(color: border)),
          child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: ArenaPainter(spikes: spikes, lane: lane))),
            if (!started || paused || over) Center(child: Container(padding: const EdgeInsets.all(26), margin: const EdgeInsets.all(22),
              decoration: BoxDecoration(color: const Color(0xF0141D2A), border: Border.all(color: const Color(0xFF3A4A60)), borderRadius: BorderRadius.circular(22)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(over ? Icons.bolt_rounded : paused ? Icons.pause_rounded : Icons.swipe_rounded, color: gold, size: 34),
                const SizedBox(height: 12), Text(over ? 'RUN OVER' : paused ? 'PAUSED' : 'READY?', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
                const SizedBox(height: 8), Text(over ? 'Score  ' + score.toString() : 'Swipe up or down to switch lanes.', style: const TextStyle(color: muted)),
                const SizedBox(height: 18), FilledButton(onPressed: () => start(reset: over || !started), child: Text(over ? 'TRY AGAIN' : paused ? 'RESUME' : 'START PRACTICE')),
              ]))),
            Positioned(left: 14, right: 14, bottom: 14, child: Row(children: [
              const Text('UPPER LANE', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.4)),
              const Spacer(), Text(elapsed.toStringAsFixed(1) + 's', style: const TextStyle(color: blue, fontFeatures: [FontFeature.tabularFigures()])),
              const Spacer(), const Text('LOWER LANE', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.4)),
            ])),
          ])))),
      const SizedBox(height: 13), Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: started && !over ? () => setState(() => paused = !paused) : null,
          icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded), label: Text(paused ? 'Resume' : 'Pause'))),
        const SizedBox(width: 10), Expanded(child: OutlinedButton.icon(onPressed: () => start(reset: true),
          icon: const Icon(Icons.refresh_rounded), label: const Text('Restart'))),
      ]),
    ]))),
    const NativeDock(),
  ]));
}
class ScoreChip extends StatelessWidget {
  final String label, value; const ScoreChip({required this.label, required this.value});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
    child: Column(children: [
      Text(label, style: const TextStyle(color: muted, fontSize: 8, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
      Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, fontFeatures: [FontFeature.tabularFigures()])),
    ]));
}
class AmbientPainter extends CustomPainter {
  final double t; const AmbientPainter(this.t);
  @override void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = bg);
    final glow = Paint()..shader = RadialGradient(colors: [const Color(0x332B5D8C), Colors.transparent])
      .createShader(Rect.fromCircle(center: Offset(s.width * (.7 + .08 * t), s.height * .24), radius: s.width * .7));
    c.drawRect(Offset.zero & s, glow);
    final p = Paint()..color = const Color(0x0E8BB8E8)..strokeWidth = 1;
    for (double x = 0; x < s.width; x += 44) c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    for (double y = 0; y < s.height; y += 44) c.drawLine(Offset(0, y), Offset(s.width, y), p);
  }
  @override bool shouldRepaint(covariant AmbientPainter old) => old.t != t;
}
class PreviewPainter extends CustomPainter {
  const PreviewPainter();
  @override void paint(Canvas c, Size s) {
    final mid = s.height * .53;
    c.drawLine(Offset(18, mid), Offset(s.width - 18, mid), Paint()..color = const Color(0xFF26374A));
    final player = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.width * .25, mid - 36), width: 25, height: 25), const Radius.circular(7));
    c.drawRRect(player, Paint()..color = blue);
    for (int i = 0; i < 4; i++) {
      final x = s.width * (.48 + i * .13), y = mid + (i.isEven ? -36 : 36);
      final path = Path()..moveTo(x, y + 13)..lineTo(x + 17, y - 14)..lineTo(x + 34, y + 13)..close();
      c.drawPath(path, Paint()..color = const Color(0xFFE07D8C));
    }
    c.drawCircle(Offset(s.width * .25, mid - 36), 30, Paint()..color = blue.withOpacity(.12)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
  }
  @override bool shouldRepaint(covariant PreviewPainter old) => false;
}
class ArenaPainter extends CustomPainter {
  final List<Spike> spikes; final int lane;
  ArenaPainter({required this.spikes, required this.lane});
  @override void paint(Canvas c, Size s) {
    final mid = s.height * .5;
    final grid = Paint()..color = const Color(0x102F435A)..strokeWidth = 1;
    for (double x = 0; x < s.width; x += 38) c.drawLine(Offset(x, 0), Offset(x, s.height), grid);
    c.drawLine(Offset(12, mid), Offset(s.width - 12, mid), Paint()..color = const Color(0xFF273647)..strokeWidth = 1.2);
    final ys = [mid - s.height * .24, mid + s.height * .24];
    for (int i = 0; i < 2; i++) {
      final rect = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.width * .5, ys[i]), width: s.width - 34, height: s.height * .31), const Radius.circular(18));
      c.drawRRect(rect, Paint()..color = i == lane ? const Color(0x142D8BCB) : const Color(0x08000000));
    }
    final runner = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s.width * .19, ys[lane]), width: 30, height: 30), const Radius.circular(8));
    c.drawRRect(runner, Paint()..color = blue);
    c.drawRRect(runner.inflate(7), Paint()..color = blue.withOpacity(.12), style: PaintingStyle.stroke..strokeWidth = 2);
    for (final spike in spikes) {
      final x = spike.x * s.width, y = ys[spike.lane];
      final path = Path()..moveTo(x, y + 18)..lineTo(x + 18, y - 17)..lineTo(x + 36, y + 18)..close();
      c.drawPath(path, Paint()..color = const Color(0xFFE47C8D));
      c.drawPath(path, Paint()..color = const Color(0xFFFFB4C0).withOpacity(.22), style: PaintingStyle.stroke..strokeWidth = 1.2);
    }
  }
  @override bool shouldRepaint(covariant ArenaPainter old) => true;
}
