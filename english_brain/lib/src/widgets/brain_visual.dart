import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brain_theme.dart';

/// A living glass core that visualizes progress without exaggerating it.
class BrainProgressVisual extends StatelessWidget {
  const BrainProgressVisual({
    super.key,
    required this.percent,
    this.size = 156,
  });

  final double percent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: percent / 100),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        final target = percent / 100;
        final phase = target == 0 ? 1.0 : (progress / target).clamp(0.0, 1.0);
        return SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _BrainCorePainter(
              progress: progress,
              phase: phase,
              palette: brainPalette(context),
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: size * 0.14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _formatPercent(progress * 100),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: size * 0.245,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0,
                          color: Colors.white,
                          shadows: const [
                            Shadow(
                              color: Color(0xB21A2D6B),
                              blurRadius: 18,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: size * 0.045),
                    Text(
                      'ENGLISH VOCABULARY',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: size * 0.058,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                        color: Colors.white.withValues(alpha: 0.72),
                        shadows: const [
                          Shadow(color: Color(0x99234A8A), blurRadius: 10),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatPercent(double value) {
    if (value == 0) return '0%';
    if (value < 0.01) return '${value.toStringAsFixed(3)}%';
    if (value < 1) return '${value.toStringAsFixed(2)}%';
    if (value < 10) return '${value.toStringAsFixed(1)}%';
    return '${value.round()}%';
  }
}

class _BrainCorePainter extends CustomPainter {
  const _BrainCorePainter({
    required this.progress,
    required this.phase,
    required this.palette,
  });

  final double progress;
  final double phase;
  final BrainPalette palette;

  static const _cyan = Color(0xFF63E3FF);
  static const _blue = Color(0xFF168ED8);
  static const _violet = Color(0xFF665FEA);
  static const _deep = Color(0xFF162B68);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 7;
    final orb = Rect.fromCircle(center: center, radius: radius);
    final angle = phase * math.pi * 2;

    final halo = Paint()
      ..color = _cyan.withValues(alpha: 0.22)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.2);
    canvas.drawCircle(center, radius * 0.94, halo);

    canvas.save();
    canvas.clipPath(Path()..addOval(orb));

    final base = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.38, -0.46),
        radius: 1.18,
        colors: [
          Color(0xFF8CEBFA),
          Color(0xFF249ED7),
          Color(0xFF3658B7),
          _deep,
        ],
        stops: [0, 0.36, 0.72, 1],
      ).createShader(orb);
    canvas.drawRect(orb, base);

    final movingGlowCenter = Offset(
      center.dx + math.cos(angle) * radius * 0.28,
      center.dy + math.sin(angle * 0.7) * radius * 0.2,
    );
    final movingGlow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.2),
              _cyan.withValues(alpha: 0.08),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: movingGlowCenter, radius: radius * 0.72),
          );
    canvas.drawCircle(movingGlowCenter, radius * 0.72, movingGlow);

    _paintConnections(canvas, size, orb, angle);
    _paintTrueProgress(canvas, orb);

    final lowerShade = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, _violet.withValues(alpha: 0.42)],
      ).createShader(Rect.fromLTRB(orb.left, center.dy, orb.right, orb.bottom));
    canvas.drawRect(
      Rect.fromLTRB(orb.left, center.dy, orb.right, orb.bottom),
      lowerShade,
    );

    final glossRect = Rect.fromLTWH(
      orb.left + radius * 0.2,
      orb.top + radius * 0.12,
      radius * 1.05,
      radius * 0.72,
    );
    final gloss = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.2),
        colors: [
          Colors.white.withValues(alpha: 0.72),
          Colors.white.withValues(alpha: 0.08),
          Colors.transparent,
        ],
        stops: const [0, 0.42, 1],
      ).createShader(glossRect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawOval(glossRect, gloss);
    canvas.restore();

    final innerRim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.72);
    canvas.drawCircle(center, radius - 0.8, innerRim);

    final outerRim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..shader = SweepGradient(
        transform: GradientRotation(angle * 0.12),
        colors: [
          Colors.white.withValues(alpha: 0.82),
          _cyan.withValues(alpha: 0.26),
          _violet.withValues(alpha: 0.7),
          Colors.white.withValues(alpha: 0.82),
        ],
      ).createShader(orb);
    canvas.drawCircle(center, radius + 2.2, outerRim);
  }

  void _paintConnections(Canvas canvas, Size size, Rect orb, double angle) {
    final drift = Offset(math.cos(angle) * 2.5, math.sin(angle) * 2);
    final points = <Offset>[
      Offset(size.width * 0.27, size.height * 0.4) + drift,
      Offset(size.width * 0.4, size.height * 0.3) - drift,
      Offset(size.width * 0.68, size.height * 0.38) + drift,
      Offset(size.width * 0.72, size.height * 0.64) - drift,
      Offset(size.width * 0.46, size.height * 0.72) + drift,
      Offset(size.width * 0.25, size.height * 0.62) - drift,
    ];
    final links = <(int, int)>[
      (0, 1),
      (1, 2),
      (2, 3),
      (3, 4),
      (4, 5),
      (5, 0),
      (1, 4),
      (0, 3),
    ];
    final line = Paint()
      ..strokeWidth = 0.8
      ..color = Colors.white.withValues(alpha: 0.12);
    for (final link in links) {
      canvas.drawLine(points[link.$1], points[link.$2], line);
    }
    final node = Paint()..color = Colors.white.withValues(alpha: 0.34);
    final glow = Paint()
      ..color = _cyan.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    for (final point in points) {
      if (!orb.contains(point)) continue;
      canvas.drawCircle(point, 5, glow);
      canvas.drawCircle(point, 1.6, node);
    }
  }

  void _paintTrueProgress(Canvas canvas, Rect orb) {
    if (progress <= 0) return;
    final fillHeight = math.max(1.4, orb.height * progress);
    final fillRect = Rect.fromLTRB(
      orb.left,
      orb.bottom - fillHeight,
      orb.right,
      orb.bottom,
    );
    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_cyan, _blue, _violet],
      ).createShader(fillRect);
    canvas.drawRect(fillRect, fill);
  }

  @override
  bool shouldRepaint(covariant _BrainCorePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.phase != phase ||
        oldDelegate.palette != palette;
  }
}
