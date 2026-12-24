import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data.dart';
import '../main.dart';
import '../models.dart';
import '../state.dart';

enum _Phase { idle, waiting, bite, reel, done }

class FishingScreen extends StatefulWidget {
  final GameState state;
  final FishingLocation location;
  const FishingScreen({super.key, required this.state, required this.location});

  @override
  State<FishingScreen> createState() => _FishingScreenState();
}

class _FishingScreenState extends State<FishingScreen> {
  final Random _rng = Random();

  _Phase _phase = _Phase.idle;
  String? _baitId;
  FishSpecies? _fish;

  int _hits = 0;
  int _misses = 0;
  int _hitsNeeded = 2;
  double _pointer = 0;
  double _dir = 1;
  double _zoneStart = 0.4;
  double _zoneWidth = 0.25;

  Timer? _timer;
  Timer? _biteTimer;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    for (final b in kBaits) {
      if (widget.state.baitCount(b.id) > 0) {
        _baitId = b.id;
        break;
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _biteTimer?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  void _cast() {
    final state = widget.state;
    if (_phase != _Phase.idle) return;
    if (_baitId != null && state.baitCount(_baitId!) <= 0) {
      _baitId = null;
    }
    if (_baitId != null) state.consumeBait(_baitId!);
    final bait = _baitId == null ? kBaits.first : baitById(_baitId!);
    _fish = state.pickFish(widget.location.id, bait);
    setState(() {
      _phase = _Phase.waiting;
      _hits = 0;
      _misses = 0;
    });
    final waitMs = (1200 + _rng.nextDouble() * 2200) / state.rod.speed;
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: waitMs.round()), () {
      if (!mounted) return;
      setState(() => _phase = _Phase.bite);
      _biteTimer?.cancel();
      _biteTimer = Timer(const Duration(milliseconds: 2600), () {
        if (!mounted || _phase != _Phase.bite) return;
        setState(() => _phase = _Phase.idle);
        _snack('Ikan kabur! Coba lempar lagi 🎣');
      });
    });
  }

  void _hook() {
    if (_phase != _Phase.bite) return;
    _biteTimer?.cancel();
    final fish = _fish!;
    final rod = widget.state.rod;
    _hitsNeeded = 2 + min(fish.rarity.index, 3);
    _zoneWidth = (0.30 - fish.rarity.index * 0.035) *
        (1 + (rod.speed - 1) * 0.10);
    _zoneWidth = _zoneWidth.clamp(0.10, 0.32);
    _zoneStart = 0.05 + _rng.nextDouble() * (0.90 - _zoneWidth);
    _pointer = _rng.nextDouble();
    _dir = _rng.nextBool() ? 1 : -1;
    setState(() {
      _phase = _Phase.reel;
      _hits = 0;
      _misses = 0;
    });
    final step = 0.022 *
        (0.85 + fish.rarity.index * 0.06) *
        (0.9 + rod.speed * 0.12);
    _tick?.cancel();
    // Interval tick mengikuti target FPS (60/90/120)
    final tickMs = max(6, 1000 ~/ widget.state.fpsTarget);
    _tick = Timer.periodic(Duration(milliseconds: tickMs), (_) {
      if (!mounted || _phase != _Phase.reel) return;
      setState(() {
        _pointer += _dir * step;
        if (_pointer >= 1) {
          _pointer = 1;
          _dir = -1;
        } else if (_pointer <= 0) {
          _pointer = 0;
          _dir = 1;
        }
      });
    });
  }

  void _tapReel() {
    if (_phase != _Phase.reel) return;
    final inside = _pointer >= _zoneStart && _pointer <= _zoneStart + _zoneWidth;
    setState(() {
      if (inside) {
        _hits++;
      } else {
        _misses++;
      }
    });
    if (_hits >= _hitsNeeded) {
      _finishCatch();
    } else if (_misses >= 3) {
      _tick?.cancel();
      setState(() => _phase = _Phase.idle);
      _snack('Tali lepas… ikan berhasil lolos! 😤');
    }
  }

  void _finishCatch() {
    _tick?.cancel();
    final fish = _fish!;
    final state = widget.state;
    final w = state.rollWeight(fish);
    final (price, xp, leveled) = state.registerCatch(fish, w);
    setState(() => _phase = _Phase.done);
    _showResult(fish, w, price, xp, leveled);
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showResult(
      FishSpecies fish, double weight, int price, int xp, int leveled) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: kPanel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(fish.rarity == Rarity.common
                  ? 'TANGKAPAN!'
                  : fish.rarity == Rarity.rare
                      ? 'TANGKAPAN BAGUS!'
                      : fish.rarity == Rarity.epic
                          ? 'TANGKAPAN HEBAT!'
                          : 'TANGKAPAN LEGENDARIS!'),
              const SizedBox(height: 4),
              Text('★' * fish.rarity.stars,
                  style: TextStyle(fontSize: 18, color: fish.rarity.color)),
              const SizedBox(height: 10),
              Text(fish.emoji, style: const TextStyle(fontSize: 64)),
              const SizedBox(height: 6),
              Text(fish.name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              Text('${fish.rarity.label} • ${weight.toStringAsFixed(2)} kg',
                  style: TextStyle(fontSize: 12, color: fish.rarity.color)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _reward('🪙', '+$price'),
                  const SizedBox(width: 18),
                  _reward('⭐', '+$xp XP'),
                ],
              ),
              if (leveled > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: const Color(0x3335D0BA),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text('🎉 NAIK KE LEVEL ${widget.state.level}!',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: kAccent)),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: kAccent,
                    foregroundColor: const Color(0xFF062018),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    if (mounted) setState(() => _phase = _Phase.idle);
                  },
                  child: const Text('Lanjut Mancing',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reward(String emoji, String text) => Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 2),
          Text(text,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final loc = widget.location;
    return Scaffold(
      appBar: AppBar(
        title: Text('${loc.emoji} ${loc.name}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              loc.gradient[0].withValues(alpha: 0.35),
              kBg,
              kBg,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _statusRow(state),
              Expanded(child: _stage(loc)),
              _baitBar(state),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                child: _actionArea(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusRow(GameState state) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
        child: Row(
          children: [
            _pill('🎣 ${state.rod.name}'),
            const SizedBox(width: 8),
            _pill('🪙 ${state.coins}'),
            const SizedBox(width: 8),
            _pill('Lv ${state.level}'),
          ],
        ),
      );

  Widget _pill(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF0E2A44),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF1D4566)),
        ),
        child: Text(t, style: const TextStyle(fontSize: 11)),
      );

  Widget _stage(FishingLocation loc) {
    final fish = _fish;
    final idleHint = _baitId == null
        ? 'Umpan habis — mancing tanpa umpan (peluang ikan langka lebih kecil)'
        : 'Umpan: ${baitById(_baitId!).emoji} ${baitById(_baitId!).name} (${widget.state.baitCount(_baitId!)}x)';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: double.infinity,
            height: 230,
            decoration: BoxDecoration(
              color: const Color(0x33102B44),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF1D4566)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: CustomPaint(
                        painter: _WaterPainter(widget.state.quality)),
                  ),
                ),
                if (_phase == _Phase.idle)
                  const Text('🪝', style: TextStyle(fontSize: 46)),
                if (_phase == _Phase.waiting) ...[
                  const SizedBox(
                    width: 34,
                    height: 34,
                    child: CircularProgressIndicator(
                        strokeWidth: 3, color: kAccent),
                  ),
                  const SizedBox(height: 14),
                  const Text('Menunggu ikan menggigit…',
                      style: TextStyle(color: Colors.white70)),
                ],
                if (_phase == _Phase.bite) ...[
                  const Text('❗', style: TextStyle(fontSize: 48)),
                  const Text('Ada yang menggigit!',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ],
                if (_phase == _Phase.reel && fish != null) ...[
                  Text(fish.emoji, style: const TextStyle(fontSize: 48)),
                  const SizedBox(height: 6),
                  const Text('Tarik!',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${'❤️' * (3 - _misses)}${'🖤' * _misses}',
                      style: const TextStyle(fontSize: 13)),
                ],
                if (_phase == _Phase.done) ...[
                  Text(fish?.emoji ?? '🐟',
                      style: const TextStyle(fontSize: 54)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _phase == _Phase.idle ? idleHint : '',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF7FA9C6)),
          ),
          if (_phase == _Phase.reel) ...[
            const SizedBox(height: 6),
            _zoneBar(),
            const SizedBox(height: 6),
            Text('Kena $_hits/$_hitsNeeded kali',
                style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ],
      ),
    );
  }

  Widget _zoneBar() => LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        const pointerSize = 16.0;
        return SizedBox(
          height: 34,
          width: w,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 16,
                width: w,
                decoration: BoxDecoration(
                  color: const Color(0xFF102B44),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF1D4566)),
                ),
              ),
              Positioned(
                left: _zoneStart * (w - pointerSize),
                child: Container(
                  height: 26,
                  width: _zoneWidth * (w - pointerSize),
                  decoration: BoxDecoration(
                    color: kAccent.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: kAccent),
                  ),
                ),
              ),
              Positioned(
                left: _pointer * (w - pointerSize),
                child: Container(
                  width: pointerSize,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(color: Colors.black45, blurRadius: 4)
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      });

  Widget _baitBar(GameState state) {
    final total = kBaits.fold<int>(0, (a, b) => a + state.baitCount(b.id));
    return SizedBox(
      height: 62,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          for (final b in kBaits)
            if (state.baitCount(b.id) > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: _baitId == b.id,
                  onSelected: _phase == _Phase.idle
                      ? (_) => setState(() => _baitId = b.id)
                      : null,
                  label: Text(
                      '${b.emoji} ${b.name} ×${state.baitCount(b.id)}',
                      style: const TextStyle(fontSize: 12)),
                ),
              ),
          if (total == 0)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: ChoiceChip(
                selected: true,
                label: Text('🪝 Tanpa umpan', style: TextStyle(fontSize: 12)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _actionArea() {
    if (_phase == _Phase.idle) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: kAccent,
            foregroundColor: const Color(0xFF062018),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: _cast,
          icon: const Icon(Icons.phishing),
          label: const Text('LEMPAR KAIL',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        ),
      );
    }
    if (_phase == _Phase.bite) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFF5252),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: _hook,
          icon: const Icon(Icons.flash_on),
          label: const Text('TARIK!',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  letterSpacing: 1)),
        ),
      );
    }
    if (_phase == _Phase.reel) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: kGold,
            foregroundColor: const Color(0xFF2A1A00),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: _tapReel,
          icon: const Icon(Icons.bolt),
          label: const Text('TAP DI ZONA HIJAU!',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        ),
      );
    }
    return const SizedBox(
      width: double.infinity,
      height: 52,
      child: Center(child: Text('…', style: TextStyle(fontSize: 20))),
    );
  }
}

class _WaterPainter extends CustomPainter {
  final int quality; // 0 rendah, 1 sedang, 2 tinggi
  _WaterPainter(this.quality);

  @override
  void paint(Canvas canvas, Size size) {
    final lines = quality == 0 ? 2 : (quality == 1 ? 4 : 6);
    for (var i = 0; i < lines; i++) {
      final p = Paint()
        ..color = const Color(0x2217BFA8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = quality == 0 ? 1.2 : 1.5;
      final y = size.height * (0.22 + i * (0.62 / lines));
      final path = Path()..moveTo(0, y);
      final amp = quality == 0 ? 4.0 : 8.0;
      for (var x = 0.0; x <= size.width; x += 18) {
        path.quadraticBezierTo(
            x + 9, y + (i.isEven ? amp : -amp), x + 18, y);
      }
      canvas.drawPath(path, p);
    }
    // efek gelembung hanya di kualitas tinggi
    if (quality == 2) {
      final b = Paint()..color = const Color(0x33BFF7EF);
      for (var i = 0; i < 10; i++) {
        final bx = (i * 97.0) % size.width;
        final by = size.height * 0.25 + ((i * 53.0) % (size.height * 0.5));
        canvas.drawCircle(Offset(bx, by), 2.0 + (i % 3), b);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WaterPainter oldDelegate) =>
      oldDelegate.quality != quality;
}
