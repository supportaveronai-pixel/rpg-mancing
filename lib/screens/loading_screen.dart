import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../state.dart';
import 'home_screen.dart';

class LoadingScreen extends StatefulWidget {
  final GameState state;
  const LoadingScreen({super.key, required this.state});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  final List<String> _tips = const [
    'Tip: Ikan langka lebih sering menggigit saat pakai umpan bagus!',
    'Tip: Tekan TARIK tepat saat ikan menggigit, jangan terlambat!',
    'Tip: Naikkan level untuk membuka lokasi dan pancingan baru.',
    'Tip: Kumpulkan semua ikan di Buku Ikan.',
    'Tip: Ganti nama gratis 1x ada di menu Profil.',
  ];
  int _tipIndex = 0;
  Timer? _tipTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _ctrl.forward();
    _tipTimer = Timer.periodic(const Duration(milliseconds: 1400), (_) {
      if (!mounted) return;
      setState(() => _tipIndex = (_tipIndex + 1) % _tips.length);
    });
    _ctrl.addStatusListener((st) {
      if (st == AnimationStatus.completed && mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 450),
            pageBuilder: (_, _, _) => HomeScreen(state: widget.state),
            transitionsBuilder: (_, anim, _, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF062B45), Color(0xFF0C7696), Color(0xFF071B2E)],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final t = _ctrl.value;
              final pct = (t * 100).round();
              return Column(
                children: [
                  const Spacer(flex: 3),
                  // logo memantul
                  Transform.translate(
                    offset: Offset(0, -6 * (1 - t)),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: kAccent.withValues(alpha: 0.35),
                            blurRadius: 40,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'assets/icon/icon.png',
                          width: 132,
                          height: 132,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'RPG MANCING',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      color: Colors.white,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text('Petualangan memancing & koleksi ikan',
                      style: TextStyle(color: Color(0xFFBFE9E0), fontSize: 12)),
                  const Spacer(flex: 3),
                  _waves(),
                  // progress bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: LinearProgressIndicator(
                            value: t,
                            minHeight: 12,
                            backgroundColor: const Color(0x550A2238),
                            color: kAccent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Memuat game…',
                                style: TextStyle(
                                    fontSize: 11, color: Color(0xFFBFE9E0))),
                            Text('$pct%',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: kAccent)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Padding(
                      key: ValueKey(_tipIndex),
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _tips[_tipIndex],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF9FD8CF)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('v0.2 • Kyzen',
                      style:
                          TextStyle(fontSize: 10, color: Color(0x77FFFFFF))),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _waves() => SizedBox(
        height: 70,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, _) => CustomPaint(
            painter: _LoadingWavePainter(_ctrl.value * 6),
          ),
        ),
      );
}

class _LoadingWavePainter extends CustomPainter {
  final double phase;
  _LoadingWavePainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    for (var k = 0; k < 3; k++) {
      final p = Paint()
        ..color = Color.lerp(
            kAccent.withValues(alpha: 0.35),
            const Color(0xFF0C7696).withValues(alpha: 0.25),
            k / 3)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 8) {
        final y = size.height / 2 +
            (10 + k * 6) *
                math.sin(x / 46 + phase * (k.isEven ? 1 : -1) + k * 1.4) +
            (k - 1) * 14;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant _LoadingWavePainter oldDelegate) =>
      oldDelegate.phase != phase;
}
