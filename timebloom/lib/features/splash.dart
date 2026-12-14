import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Branded launch experience. The dashboard is mounted only after the intro.
class BloomSplash extends StatefulWidget {
  const BloomSplash({super.key, required this.child});
  final Widget child;

  @override
  State<BloomSplash> createState() => _BloomSplashState();
}

class _BloomSplashState extends State<BloomSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  bool _finished = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 2400));
    _intro.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _finished = true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _finished = true;
    } else {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero : const Duration(milliseconds: 450),
      child: _finished ? KeyedSubtree(key: const ValueKey('world'), child: widget.child)
          : Scaffold(
              key: const ValueKey('intro'),
              backgroundColor: ink,
              body: SafeArea(
                child: AnimatedBuilder(
                  animation: _intro,
                  builder: (context, _) {
                    final t = _intro.value;
                    final reveal = Curves.easeOutCubic.transform((t * 3).clamp(0.0, 1.0).toDouble());
                    return Stack(fit: StackFit.expand, children: [
                      CustomPaint(painter: _BloomAtmosphere(t)),
                      Center(child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Opacity(opacity: reveal, child: Transform.translate(
                          offset: Offset(0, 18 * (1 - reveal)),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const Text('T I M E   I S   L I F E', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 2)),
                            const SizedBox(height: 28),
                            SizedBox(width: 230, height: 230, child: CustomPaint(painter: _BloomEmblem(t))),
                            const SizedBox(height: 24),
                            const Text.rich(TextSpan(children: [TextSpan(text: 'Time', style: TextStyle(color: Color(0xffeef4ed))), TextSpan(text: 'Bloom', style: TextStyle(color: mint))]), style: TextStyle(fontSize: 46, fontWeight: FontWeight.w700, letterSpacing: -2.5, height: 1.1)),
                            const SizedBox(height: 12),
                            const Text('Invest your time. Grow your world.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 14, letterSpacing: .2)),
                            const SizedBox(height: 38),
                            SizedBox(width: 100, child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: t, minHeight: 2, backgroundColor: const Color(0xff253a39), color: mint))),
                            const SizedBox(height: 12),
                            const Text('A WORLD IN THE MAKING', style: TextStyle(color: muted, fontSize: 9, letterSpacing: 2)),
                          ]),
                        )),
                      )),
                      const Positioned(bottom: 22, left: 0, right: 0, child: Text('EDEN EDITION', textAlign: TextAlign.center, style: TextStyle(color: Color(0xff6f8b87), fontSize: 10, letterSpacing: 4))),
                    ]);
                  },
                ),
              ),
            ),
    );
  }
}

class _BloomAtmosphere extends CustomPainter {
  const _BloomAtmosphere(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const RadialGradient(center: Alignment(0, -.18), radius: .85, colors: [Color(0xff203e39), Color(0xff101e25), ink]).createShader(rect));
    final random = math.Random(21);
    final p = Paint();
    for (var i = 0; i < 65; i++) {
      final x = random.nextDouble() * size.width;
      final y = (random.nextDouble() * size.height - t * (8 + i % 12) + size.height) % size.height;
      final a = (.08 + .16 * (1 + math.sin(i + t * 5)) / 2);
      canvas.drawCircle(Offset(x, y), .45 + random.nextDouble(), p..color = mint.withValues(alpha: a));
    }
  }
  @override
  bool shouldRepaint(covariant _BloomAtmosphere oldDelegate) => oldDelegate.t != t;
}

class _BloomEmblem extends CustomPainter {
  const _BloomEmblem(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final p = Paint()..isAntiAlias = true;
    canvas.save();
    canvas.translate(center.dx, center.dy + math.sin(t * math.pi * 2) * 3);
    canvas.drawCircle(Offset.zero, r, p..shader = RadialGradient(colors: [mint.withValues(alpha: .16), Colors.transparent]).createShader(Rect.fromCircle(center: Offset.zero, radius: r)));
    p.shader = null;
    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.rotate(-.55 + i * .72);
      final orbit = Rect.fromCenter(center: Offset.zero, width: r * 1.78, height: r * (.72 + i * .17));
      canvas.drawOval(orbit, p..style = PaintingStyle.stroke..strokeWidth = .8..color = mint.withValues(alpha: .22));
      final a = t * math.pi * 2 + i * 2.1;
      final q = Offset(math.cos(a) * orbit.width / 2, math.sin(a) * orbit.height / 2);
      canvas.drawCircle(q, 7, p..style = PaintingStyle.fill..shader = RadialGradient(colors: [mint.withValues(alpha: .55), Colors.transparent]).createShader(Rect.fromCircle(center: q, radius: 7)));
      p.shader = null;
      canvas.drawCircle(q, 2, p..color = mint);
      canvas.restore();
    }
    final sphere = Rect.fromCircle(center: Offset.zero, radius: r * .52);
    canvas.drawCircle(Offset.zero, r * .52, p..style = PaintingStyle.fill..shader = const RadialGradient(center: Alignment(-.5, -.65), colors: [Color(0xff6a9d76), Color(0xff28594e), Color(0xff102b30)]).createShader(sphere));
    p.shader = null;
    canvas.drawCircle(Offset.zero, r * .52, p..style = PaintingStyle.stroke..strokeWidth = 1..color = mint.withValues(alpha: .65));
    p.style = PaintingStyle.fill;
    // A growing sprout, the TimeBloom symbol.
    final growth = Curves.easeOutCubic.transform((t * 1.8).clamp(0.0, 1.0).toDouble());
    canvas.save();
    canvas.scale(.65 + .35 * growth);
    final stem = Path()..moveTo(0, 33)..quadraticBezierTo(-7, 5, 5, -26);
    canvas.drawPath(stem, p..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 3.2..color = const Color(0xffd8f3c6));
    final left = Path()..moveTo(0, 12)..cubicTo(-35, 9, -39, -18, -37, -27)..cubicTo(-13, -26, 0, -11, 0, 12)..close();
    final right = Path()..moveTo(1, -2)..cubicTo(4, -34, 28, -42, 39, -38)..cubicTo(38, -14, 18, -1, 1, -2)..close();
    final leafRect = Rect.fromLTRB(-40, -43, 40, 33);
    canvas.drawPath(left, p..style = PaintingStyle.fill..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xffe2f6bf), Color(0xff71b78d)]).createShader(leafRect));
    canvas.drawPath(right, p);
    p.shader = null;
    canvas.restore();
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _BloomEmblem oldDelegate) => oldDelegate.t != t;
}
