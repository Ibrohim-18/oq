import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/brain_theme.dart';
import 'cascade_text.dart';

class BrainScaffold extends StatelessWidget {
  const BrainScaffold({
    super.key,
    required this.child,
    this.bottomNavigationBar,
  });

  final Widget child;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: LiquidBackground()),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: child,
              ),
            ),
          ),
          if (bottomNavigationBar != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: bottomNavigationBar!,
            ),
        ],
      ),
    );
  }
}

/// Soft, airy backdrop: vertical gradient + two blurred colour "blooms"
/// (aqua + violet) that give the frosted glass something to refract.
class LiquidBackground extends StatelessWidget {
  const LiquidBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return CustomPaint(
      painter: _BloomPainter(palette),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              palette.backgroundTop,
              palette.backgroundMid,
              palette.backgroundBottom,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
      ),
    );
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.radius = 28,
    this.onTap,
    this.frosted = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;
  final double radius;
  final VoidCallback? onTap;

  /// Extra-translucent variant for "locked" / disabled cards.
  final bool frosted;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheen = isDark ? 0.2 : 0.38;
    final panel = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: frosted
                ? palette.panel.withValues(alpha: 0.55)
                : palette.panel,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: palette.panelBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: palette.glow,
                blurRadius: 38,
                spreadRadius: -14,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          // Top-left sheen that fakes the inset light highlight.
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: sheen),
                  palette.aqua.withValues(alpha: isDark ? 0.14 : 0.08),
                  palette.violet.withValues(alpha: isDark ? 0.12 : 0.04),
                ],
                stops: const [0.0, 0.56, 1.0],
              ),
            ),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: SizedBox(
        width: double.infinity,
        child: onTap == null
            ? panel
            : InkWell(
                borderRadius: BorderRadius.circular(radius),
                onTap: onTap,
                child: panel,
              ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.compact = false,
  });

  final String title;
  final Widget? trailing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(6, compact ? 18 : 24, 6, compact ? 9 : 12),
      child: Row(
        children: [
          Expanded(
            child: CascadeText(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: palette.secondaryText,
              ),
              animateOnMount: true,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.color,
    this.compact = false,
  });

  final String value;
  final String label;
  final Color? color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final accent = color ?? palette.aqua;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.17),
            palette.tile,
            palette.violet.withValues(alpha: 0.06),
          ],
          stops: const [0.0, 0.58, 1.0],
        ),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: palette.panelBorder),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 16,
          vertical: compact ? 11 : 15,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CascadeText(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: accent,
                fontSize: compact ? 21 : null,
              ),
              hoverColor: accent,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: compact ? 12 : null,
                height: compact ? 1.2 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.icon, this.color});

  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final accent = color ?? palette.aqua;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two big blurred colour circles behind the glass.
class _BloomPainter extends CustomPainter {
  _BloomPainter(this.palette);

  final BrainPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final aquaCenter = Offset(size.width * 0.86, size.height * 0.1);
    final aquaRadius = size.width * 0.5;
    final aqua = Paint()
      ..shader = RadialGradient(
        colors: [
          palette.aqua.withValues(alpha: 0.42),
          palette.aqua.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: aquaCenter, radius: aquaRadius))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);
    canvas.drawCircle(aquaCenter, aquaRadius * 0.8, aqua);

    final warmCenter = Offset(size.width * 0.78, size.height * 0.48);
    final warmRadius = size.width * 0.58;
    final warm = Paint()
      ..shader = RadialGradient(
        colors: [
          palette.button.withValues(alpha: 0.28),
          palette.green.withValues(alpha: 0.08),
          palette.button.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: warmCenter, radius: warmRadius))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);
    canvas.drawCircle(warmCenter, warmRadius * 0.72, warm);

    final violetCenter = Offset(size.width * 0.08, size.height * 0.66);
    final violetRadius = size.width * 0.62;
    final violet = Paint()
      ..shader =
          RadialGradient(
            colors: [
              palette.violet.withValues(alpha: 0.34),
              palette.violet.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(center: violetCenter, radius: violetRadius),
          )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70);
    canvas.drawCircle(violetCenter, violetRadius * 0.8, violet);
  }

  @override
  bool shouldRepaint(covariant _BloomPainter oldDelegate) {
    return oldDelegate.palette != palette;
  }
}
