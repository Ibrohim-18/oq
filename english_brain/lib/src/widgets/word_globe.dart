import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/models.dart';
import '../theme/brain_theme.dart';

class WordGlobe extends StatefulWidget {
  const WordGlobe({
    super.key,
    required this.words,
    required this.activeWordId,
    required this.onWordSelected,
  });

  final List<Word> words;
  final String? activeWordId;
  final ValueChanged<Word> onWordSelected;

  @override
  State<WordGlobe> createState() => _WordGlobeState();
}

class _WordGlobeState extends State<WordGlobe>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotation;
  double _manualYaw = 0;
  double _pitch = -0.12;

  @override
  void initState() {
    super.initState();
    _rotation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
  }

  @override
  void dispose() {
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return SizedBox(
      height: 330,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = math.min(constraints.maxWidth, 330.0);
          return Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 850),
              curve: Curves.easeOutCubic,
              builder: (context, entrance, _) {
                return AnimatedBuilder(
                  animation: _rotation,
                  builder: (context, _) {
                    final yaw = _manualYaw + _rotation.value * math.pi * 2;
                    final projected = _projectWords(size, yaw);
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (_) => _rotation.stop(),
                      onPanUpdate: (details) {
                        setState(() {
                          _manualYaw += details.delta.dx * 0.012;
                          _pitch = (_pitch - details.delta.dy * 0.008).clamp(
                            -0.48,
                            0.48,
                          );
                        });
                      },
                      onPanEnd: (_) => _rotation.repeat(),
                      onPanCancel: () => _rotation.repeat(),
                      child: SizedBox.square(
                        dimension: size,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _BrainGlobePainter(
                                  palette: palette,
                                  entrance: entrance,
                                  yaw: yaw,
                                  pitch: _pitch,
                                ),
                              ),
                            ),
                            for (final item in projected)
                              _positionedWord(item, size, entrance),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  List<_ProjectedWord> _projectWords(double size, double yaw) {
    if (widget.words.isEmpty) return const [];
    final radius = size * 0.405;
    final center = Offset(size / 2, size / 2 - 2);
    final visible = widget.words.length <= 18
        ? widget.words
        : widget.words.take(18).toList(growable: false);
    final result = <_ProjectedWord>[];

    for (var index = 0; index < visible.length; index++) {
      final word = visible[index];
      final latitude = math.asin(
        -0.82 + (1.64 * (index + 0.5) / visible.length),
      );
      final longitude = index * 2.399963229728653 + yaw;
      final x = math.cos(latitude) * math.sin(longitude);
      final baseY = math.sin(latitude);
      final baseZ = math.cos(latitude) * math.cos(longitude);
      final y = baseY * math.cos(_pitch) - baseZ * math.sin(_pitch);
      final z = baseY * math.sin(_pitch) + baseZ * math.cos(_pitch);
      final perspective = 0.82 + (z + 1) * 0.14;
      result.add(
        _ProjectedWord(
          word: word,
          center: center + Offset(x, y) * radius * perspective,
          depth: z,
          active: word.id == widget.activeWordId,
        ),
      );
    }
    result.sort((a, b) => a.depth.compareTo(b.depth));
    return result;
  }

  Widget _positionedWord(_ProjectedWord item, double size, double entrance) {
    final front = ((item.depth + 1) / 2).clamp(0.0, 1.0);
    const width = 86.0;
    final scale = (0.72 + front * 0.34) * entrance;
    final targetLeft = (item.center.dx - width / 2).clamp(
      1.0,
      size - width - 1,
    );
    final targetTop = (item.center.dy - 11).clamp(4.0, size - 30);
    return Positioned(
      key: ValueKey(item.word.id),
      left: targetLeft,
      top: targetTop,
      width: width,
      height: 26,
      child: Transform.scale(
        scale: scale,
        child: GestureDetector(
          onTap: () => widget.onWordSelected(item.word),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: item.active ? 1 : 0),
            duration: const Duration(milliseconds: 520),
            curve: item.active ? Curves.easeOutBack : Curves.easeInCubic,
            builder: (context, selection, _) {
              final selected = selection.clamp(0.0, 1.0);
              final idleColor = Colors.white.withValues(
                alpha: 0.34 + front * 0.58,
              );
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerRight,
                      widthFactor: selected,
                      child: Opacity(
                        opacity: selected,
                        child: Transform.translate(
                          offset: Offset((1 - selected) * -7, 0),
                          child: Transform.rotate(
                            angle: (1 - selected) * -1.25,
                            child: Transform.scale(
                              scale: 0.62 + selected * 0.38,
                              child: const _FootballMarker(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: selected * 3),
                  Flexible(
                    child: Text(
                      item.word.word,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color.lerp(idleColor, Colors.white, selected),
                        fontSize: 10.5 + front * 1.5,
                        fontWeight: selected > 0.5
                            ? FontWeight.w800
                            : FontWeight.w600,
                        letterSpacing: 0,
                        shadows: [
                          Shadow(
                            color: const Color(0xFF37D8FF).withValues(
                              alpha: 0.22 + front * 0.5 + selected * 0.2,
                            ),
                            blurRadius: 6 + selected * 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProjectedWord {
  const _ProjectedWord({
    required this.word,
    required this.center,
    required this.depth,
    required this.active,
  });

  final Word word;
  final Offset center;
  final double depth;
  final bool active;
}

class _FootballMarker extends StatelessWidget {
  const _FootballMarker();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 20,
      child: CustomPaint(painter: _FootballPainter()),
    );
  }
}

class _FootballPainter extends CustomPainter {
  const _FootballPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * 0.39;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF53DFFF).withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.fill
        ..color = const Color(0xFF6BE7FF).withValues(alpha: 0.1),
    );

    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawCircle(center, radius, seam);

    final pentagon = Path();
    final innerPoints = <Offset>[];
    for (var index = 0; index < 5; index++) {
      final angle = -math.pi / 2 + index * math.pi * 2 / 5;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * 2.6;
      innerPoints.add(point);
      if (index == 0) {
        pentagon.moveTo(point.dx, point.dy);
      } else {
        pentagon.lineTo(point.dx, point.dy);
      }
    }
    pentagon.close();
    canvas.drawPath(pentagon, seam);

    for (var index = 0; index < innerPoints.length; index++) {
      final angle = -math.pi / 2 + index * math.pi * 2 / 5;
      final edge =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 0.7);
      canvas.drawLine(innerPoints[index], edge, seam);
    }
  }

  @override
  bool shouldRepaint(covariant _FootballPainter oldDelegate) => false;
}

class _BrainGlobePainter extends CustomPainter {
  const _BrainGlobePainter({
    required this.palette,
    required this.entrance,
    required this.yaw,
    required this.pitch,
  });

  final BrainPalette palette;
  final double entrance;
  final double yaw;
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset(0, -2));
    final radius = size.shortestSide / 2 - 9;
    final orb = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius * 0.95,
      Paint()
        ..color = palette.aqua.withValues(alpha: 0.2 * entrance)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.16),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.38),
          radius: 1.18,
          colors: [
            const Color(0xFF2CDAF5).withValues(alpha: 0.15),
            const Color(0xFF122963).withValues(alpha: 0.52),
            const Color(0xFF050D25).withValues(alpha: 0.92),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(orb),
    );

    _drawOrbitDots(canvas, center, radius);
    _drawBrain(canvas, center, radius);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.86,
      math.pi * 0.72,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [Color(0x0048DFFF), Color(0xFFFFFFFF), Color(0x0048DFFF)],
        ).createShader(orb),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.68 * entrance),
    );
  }

  void _drawOrbitDots(Canvas canvas, Offset center, double radius) {
    final dotPaint = Paint();
    for (var ring = 0; ring < 4; ring++) {
      final verticalScale = 0.2 + ring * 0.14;
      final ringRadius = radius * (0.48 + ring * 0.14);
      for (var index = 0; index < 46; index++) {
        final angle = index / 46 * math.pi * 2 + yaw + ring * 0.7;
        final point =
            center +
            Offset(
              math.cos(angle) * ringRadius,
              math.sin(angle) * ringRadius * verticalScale,
            );
        final front = (math.sin(angle) + 1) / 2;
        dotPaint.color = Colors.white.withValues(
          alpha: (0.08 + front * 0.25) * entrance,
        );
        canvas.drawCircle(point, 0.7 + front * 0.65, dotPaint);
      }
    }
  }

  void _drawBrain(Canvas canvas, Offset center, double radius) {
    final points = <_NeuralPoint>[];
    final random = math.Random(7319);
    for (var i = 0; i < 220; i++) {
      final x = random.nextDouble() * 2 - 1;
      final y = random.nextDouble() * 2 - 1;
      final z = random.nextDouble() * 2 - 1;
      final leftLobe =
          math.pow((x + 0.38) / 0.74, 2) + math.pow((y + 0.04) / 0.72, 2);
      final rightLobe =
          math.pow((x - 0.38) / 0.74, 2) + math.pow((y + 0.04) / 0.72, 2);
      final lower = math.pow(x / 0.66, 2) + math.pow((y - 0.48) / 0.38, 2);
      if (math.min(leftLobe, rightLobe) > 1 && lower > 1) continue;
      if (y > 0.68 || y < -0.72 || z.abs() > 0.86) continue;

      final rotatedX = x * math.cos(yaw) + z * math.sin(yaw);
      final rotatedZ = -x * math.sin(yaw) + z * math.cos(yaw);
      final rotatedY = y * math.cos(pitch) - rotatedZ * math.sin(pitch);
      final depth = y * math.sin(pitch) + rotatedZ * math.cos(pitch);
      points.add(
        _NeuralPoint(
          center + Offset(rotatedX, rotatedY) * radius * 0.54,
          depth,
        ),
      );
    }
    points.sort((a, b) => a.depth.compareTo(b.depth));

    _drawBrainOutline(canvas, center, radius);

    final linePaint = Paint()
      ..strokeWidth = 0.65
      ..color = const Color(0xFF63DFFF).withValues(alpha: 0.13 * entrance);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final point = points[i];
      if ((point.position - previous.position).distance < radius * 0.16) {
        canvas.drawLine(previous.position, point.position, linePaint);
      }
    }

    final dotPaint = Paint();
    for (final point in points) {
      final front = ((point.depth + 1) / 2).clamp(0.0, 1.0);
      dotPaint.color = Color.lerp(
        const Color(0xFF6877FF),
        const Color(0xFF8EF4FF),
        front,
      )!.withValues(alpha: (0.36 + front * 0.6) * entrance);
      canvas.drawCircle(point.position, 0.8 + front * 1.35, dotPaint);
    }

    final centerLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.22 * entrance);
    final split = Path()
      ..moveTo(center.dx, center.dy - radius * 0.36)
      ..cubicTo(
        center.dx - radius * 0.04,
        center.dy - radius * 0.12,
        center.dx + radius * 0.05,
        center.dy + radius * 0.1,
        center.dx,
        center.dy + radius * 0.34,
      );
    canvas.drawPath(split, centerLine);
  }

  void _drawBrainOutline(Canvas canvas, Offset center, double radius) {
    final brain = Path()
      ..moveTo(center.dx, center.dy + radius * 0.36)
      ..cubicTo(
        center.dx - radius * 0.14,
        center.dy + radius * 0.37,
        center.dx - radius * 0.4,
        center.dy + radius * 0.28,
        center.dx - radius * 0.42,
        center.dy + radius * 0.12,
      )
      ..cubicTo(
        center.dx - radius * 0.56,
        center.dy + radius * 0.04,
        center.dx - radius * 0.52,
        center.dy - radius * 0.16,
        center.dx - radius * 0.4,
        center.dy - radius * 0.22,
      )
      ..cubicTo(
        center.dx - radius * 0.43,
        center.dy - radius * 0.39,
        center.dx - radius * 0.27,
        center.dy - radius * 0.49,
        center.dx - radius * 0.14,
        center.dy - radius * 0.42,
      )
      ..cubicTo(
        center.dx - radius * 0.06,
        center.dy - radius * 0.52,
        center.dx + radius * 0.02,
        center.dy - radius * 0.48,
        center.dx,
        center.dy - radius * 0.36,
      )
      ..cubicTo(
        center.dx + radius * 0.08,
        center.dy - radius * 0.51,
        center.dx + radius * 0.2,
        center.dy - radius * 0.48,
        center.dx + radius * 0.25,
        center.dy - radius * 0.4,
      )
      ..cubicTo(
        center.dx + radius * 0.44,
        center.dy - radius * 0.4,
        center.dx + radius * 0.52,
        center.dy - radius * 0.25,
        center.dx + radius * 0.43,
        center.dy - radius * 0.14,
      )
      ..cubicTo(
        center.dx + radius * 0.56,
        center.dy - radius * 0.02,
        center.dx + radius * 0.5,
        center.dy + radius * 0.2,
        center.dx + radius * 0.36,
        center.dy + radius * 0.23,
      )
      ..cubicTo(
        center.dx + radius * 0.28,
        center.dy + radius * 0.36,
        center.dx + radius * 0.1,
        center.dy + radius * 0.39,
        center.dx,
        center.dy + radius * 0.36,
      );

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..color = palette.aqua.withValues(alpha: 0.28 * entrance)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawPath(brain, glow);
    canvas.drawPath(
      brain,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = const Color(0xFF9AF3FF).withValues(alpha: 0.52 * entrance),
    );

    final folds = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF6DE9FF).withValues(alpha: 0.34 * entrance);
    for (final side in [-1.0, 1.0]) {
      final topFold = Path()
        ..moveTo(center.dx + side * radius * 0.07, center.dy - radius * 0.3)
        ..cubicTo(
          center.dx + side * radius * 0.28,
          center.dy - radius * 0.36,
          center.dx + side * radius * 0.32,
          center.dy - radius * 0.14,
          center.dx + side * radius * 0.19,
          center.dy - radius * 0.08,
        );
      final lowerFold = Path()
        ..moveTo(center.dx + side * radius * 0.08, center.dy + radius * 0.24)
        ..cubicTo(
          center.dx + side * radius * 0.32,
          center.dy + radius * 0.28,
          center.dx + side * radius * 0.36,
          center.dy + radius * 0.05,
          center.dx + side * radius * 0.22,
          center.dy,
        );
      canvas.drawPath(topFold, folds);
      canvas.drawPath(lowerFold, folds);
    }
  }

  @override
  bool shouldRepaint(covariant _BrainGlobePainter oldDelegate) {
    return oldDelegate.palette != palette ||
        oldDelegate.entrance != entrance ||
        oldDelegate.yaw != yaw ||
        oldDelegate.pitch != pitch;
  }
}

class _NeuralPoint {
  const _NeuralPoint(this.position, this.depth);

  final Offset position;
  final double depth;
}
