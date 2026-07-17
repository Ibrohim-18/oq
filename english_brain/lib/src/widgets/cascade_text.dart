import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/brain_theme.dart';

enum CascadeDirection { up, down }

class CascadeText extends StatefulWidget {
  const CascadeText(
    this.text, {
    super.key,
    this.style,
    this.hoverColor,
    this.direction = CascadeDirection.up,
    this.stagger = const Duration(milliseconds: 22),
    this.duration = const Duration(milliseconds: 240),
    this.animateOnMount = false,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final TextStyle? style;
  final Color? hoverColor;
  final CascadeDirection direction;
  final Duration stagger;
  final Duration duration;
  final bool animateOnMount;
  final TextAlign textAlign;

  @override
  State<CascadeText> createState() => _CascadeTextState();
}

class _CascadeTextState extends State<CascadeText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hovered = false;

  List<String> get _characters => widget.text.runes
      .map((rune) => String.fromCharCode(rune))
      .toList(growable: false);

  Duration get _totalDuration {
    final delays =
        mathMax(0, _characters.length - 1) * widget.stagger.inMilliseconds;
    return Duration(milliseconds: widget.duration.inMilliseconds + delays);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _totalDuration);
    if (widget.animateOnMount) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _playEntrance());
    }
  }

  @override
  void didUpdateWidget(CascadeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.duration != widget.duration ||
        oldWidget.stagger != widget.stagger) {
      _controller.duration = _totalDuration;
      _controller.value = 0;
      if (widget.animateOnMount) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _playEntrance());
      }
    }
  }

  Future<void> _playEntrance() async {
    if (!mounted || _hovered) return;
    await _controller.forward(from: 0);
    if (!mounted || _hovered) return;
    unawaited(_controller.reverse());
  }

  void _setHovered(bool hovered) {
    _hovered = hovered;
    if (hovered) {
      unawaited(_controller.forward());
    } else {
      unawaited(_controller.reverse());
    }
  }

  void _press() {
    unawaited(_controller.forward());
  }

  void _release() {
    if (!_hovered) {
      unawaited(_controller.reverse());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = DefaultTextStyle.of(
      context,
    ).style.merge(widget.style);
    final hoverColor = widget.hoverColor ?? brainPalette(context).aqua;
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final linePainter = TextPainter(
      text: TextSpan(text: 'Hg', style: effectiveStyle),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final lineHeight = linePainter.height;
    final characters = _characters;

    return Semantics(
      label: widget.text,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _press(),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: MouseRegion(
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: Stack(
            alignment: _alignment,
            children: [
              Opacity(
                opacity: 0,
                child: Text(
                  widget.text,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  textAlign: widget.textAlign,
                  style: effectiveStyle,
                ),
              ),
              Positioned.fill(
                child: ExcludeSemantics(
                  child: FittedBox(
                    alignment: _alignment,
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var index = 0; index < characters.length; index++)
                          _CascadeGlyph(
                            character: characters[index],
                            index: index,
                            count: characters.length,
                            controller: _controller,
                            style: effectiveStyle,
                            hoverColor: hoverColor,
                            direction: widget.direction,
                            lineHeight: lineHeight,
                            textDirection: textDirection,
                            textScaler: textScaler,
                            duration: widget.duration,
                            stagger: widget.stagger,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Alignment get _alignment => switch (widget.textAlign) {
    TextAlign.center => Alignment.center,
    TextAlign.end || TextAlign.right => Alignment.centerRight,
    _ => Alignment.centerLeft,
  };
}

class _CascadeGlyph extends StatelessWidget {
  const _CascadeGlyph({
    required this.character,
    required this.index,
    required this.count,
    required this.controller,
    required this.style,
    required this.hoverColor,
    required this.direction,
    required this.lineHeight,
    required this.textDirection,
    required this.textScaler,
    required this.duration,
    required this.stagger,
  });

  final String character;
  final int index;
  final int count;
  final AnimationController controller;
  final TextStyle style;
  final Color hoverColor;
  final CascadeDirection direction;
  final double lineHeight;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final Duration duration;
  final Duration stagger;

  @override
  Widget build(BuildContext context) {
    final visibleCharacter = character == ' ' ? '\u00A0' : character;
    final widthPainter = TextPainter(
      text: TextSpan(text: visibleCharacter, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final totalMs =
        duration.inMilliseconds +
        mathMax(0, count - 1) * stagger.inMilliseconds;
    final start = totalMs == 0
        ? 0.0
        : (index * stagger.inMilliseconds / totalMs).clamp(0.0, 1.0);
    final end = totalMs == 0
        ? 1.0
        : ((index * stagger.inMilliseconds + duration.inMilliseconds) / totalMs)
              .clamp(start, 1.0);
    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeInOutCubic),
    );
    final sign = direction == CascadeDirection.up ? -1.0 : 1.0;

    return ClipRect(
      child: SizedBox(
        width: widthPainter.width,
        height: lineHeight,
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final travel = lineHeight + 4;
            final offset = animation.value * travel * sign;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  top: offset,
                  child: Text(visibleCharacter, style: style),
                ),
                Positioned(
                  left: 0,
                  top: offset - sign * travel,
                  child: Text(
                    visibleCharacter,
                    style: style.copyWith(color: hoverColor),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

int mathMax(int a, int b) => a > b ? a : b;
