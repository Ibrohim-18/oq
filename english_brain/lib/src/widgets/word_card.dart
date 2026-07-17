import 'package:flutter/material.dart';

import '../domain/models.dart';
import '../features/app_controller.dart';
import '../theme/brain_theme.dart';
import 'cascade_text.dart';
import 'glass.dart';

class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.word,
    required this.status,
    this.onKnow,
    this.onLearn,
    this.onRepeat,
    this.onFavorite,
    this.onLater,
    this.isFavorite = false,
    this.isSavedForLater = false,
    this.compact = false,
    this.progress,
  });

  final Word word;
  final WordStatus status;
  final VoidCallback? onKnow;
  final VoidCallback? onLearn;
  final VoidCallback? onRepeat;
  final VoidCallback? onFavorite;
  final VoidCallback? onLater;
  final bool isFavorite;
  final bool isSavedForLater;
  final bool compact;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final statusColor = _statusColor(palette, status);
    final card = GlassPanel(
      margin: const EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(compact ? 16 : 24),
      radius: compact ? 24 : 30,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CascadeText(
                      word.word,
                      style: compact
                          ? Theme.of(context).textTheme.titleLarge
                          : Theme.of(context).textTheme.displaySmall,
                      animateOnMount: true,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _WordMetaPill(label: word.level),
                        _WordMetaPill(label: word.topic),
                      ],
                    ),
                  ],
                ),
              ),
              StatusBadge(label: status.label, color: statusColor),
            ],
          ),
          const SizedBox(height: 20),
          CascadeText(
            word.translation,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: palette.button),
            hoverColor: palette.aqua,
          ),
          const SizedBox(height: 14),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.aqua.withValues(alpha: 0.12),
                  palette.tile,
                  palette.violet.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.panelBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    word.example,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (word.examplePronunciation.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      word.examplePronunciation,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.aqua,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    word.exampleTranslation,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 18),
            _FullActions(
              wordId: word.id,
              onKnow: onKnow,
              onLearn: onLearn,
              onRepeat: onRepeat,
              onFavorite: onFavorite,
              onLater: onLater,
              isFavorite: isFavorite,
              isSavedForLater: isSavedForLater,
            ),
          ] else if (_hasCompactActions) ...[
            const SizedBox(height: 14),
            _CompactActions(
              wordId: word.id,
              onKnow: onKnow,
              onLearn: onLearn,
              onRepeat: onRepeat,
              onFavorite: onFavorite,
              onLater: onLater,
              isFavorite: isFavorite,
              isSavedForLater: isSavedForLater,
            ),
          ],
        ],
      ),
    );
    if (progress == null) return card;
    return CustomPaint(
      foregroundPainter: _TimedCardProgressPainter(
        progress: progress!,
        palette: palette,
        radius: compact ? 24 : 30,
      ),
      child: card,
    );
  }

  bool get _hasCompactActions {
    return onKnow != null ||
        onLearn != null ||
        onRepeat != null ||
        onFavorite != null ||
        onLater != null;
  }

  Color _statusColor(BrainPalette palette, WordStatus status) {
    return switch (status) {
      WordStatus.newWord => palette.aqua,
      WordStatus.learning => palette.violet,
      WordStatus.weak => palette.violet,
      WordStatus.review => palette.aqua,
      WordStatus.strong => palette.green,
      WordStatus.mastered => palette.green,
    };
  }
}

class _TimedCardProgressPainter extends CustomPainter {
  const _TimedCardProgressPainter({
    required this.progress,
    required this.palette,
    required this.radius,
  });

  final double progress;
  final BrainPalette palette;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(1.5, 1.5, size.width - 1.5, size.height - 15.5);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = Colors.white.withValues(alpha: 0.12);
    canvas.drawPath(path, track);

    final safeProgress = progress.clamp(0.0, 1.0);
    if (safeProgress <= 0) return;
    final metric = path.computeMetrics().first;
    final segment = metric.extractPath(0, metric.length * safeProgress);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [palette.aqua, palette.button, palette.violet, palette.aqua],
      ).createShader(rect);
    canvas.drawPath(segment, line);
  }

  @override
  bool shouldRepaint(covariant _TimedCardProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.palette != palette ||
        oldDelegate.radius != radius;
  }
}

class _WordMetaPill extends StatelessWidget {
  const _WordMetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.tile,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.panelBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Text(
          label,
          style: TextStyle(
            color: palette.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

extension WordActionLabel on WordAction {
  String get label => switch (this) {
    WordAction.know => 'I Know',
    WordAction.learn => 'Learn',
    WordAction.repeatLater => 'Repeat Later',
  };
}

class _FullActions extends StatelessWidget {
  const _FullActions({
    required this.wordId,
    this.onKnow,
    this.onLearn,
    this.onRepeat,
    this.onFavorite,
    this.onLater,
    required this.isFavorite,
    required this.isSavedForLater,
  });

  final String wordId;
  final VoidCallback? onKnow;
  final VoidCallback? onLearn;
  final VoidCallback? onRepeat;
  final VoidCallback? onFavorite;
  final VoidCallback? onLater;
  final bool isFavorite;
  final bool isSavedForLater;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 390;
        final mainActions = [
          FilledButton.icon(
            key: Key('know_$wordId'),
            onPressed: onKnow,
            icon: const Icon(Icons.check_rounded),
            label: const Text('I Know'),
          ),
          OutlinedButton.icon(
            key: Key('learn_$wordId'),
            onPressed: onLearn,
            icon: const Icon(Icons.school_rounded),
            label: const Text('Learn'),
          ),
          OutlinedButton.icon(
            key: Key('repeat_$wordId'),
            onPressed: onRepeat,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Later'),
          ),
        ];
        final iconActions = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton.filledTonal(
              key: Key('favorite_$wordId'),
              tooltip: isFavorite ? 'Remove favorite' : 'Favorite',
              onPressed: onFavorite,
              color: isFavorite ? palette.violet : null,
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              key: Key('later_$wordId'),
              tooltip: isSavedForLater ? 'Remove from later' : 'Save for later',
              onPressed: onLater,
              color: isSavedForLater ? palette.aqua : null,
              icon: Icon(
                isSavedForLater
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_add_outlined,
              ),
            ),
          ],
        );

        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < mainActions.length; index++) ...[
                mainActions[index],
                if (index != mainActions.length - 1) const SizedBox(height: 8),
              ],
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerLeft, child: iconActions),
            ],
          );
        }

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [...mainActions, iconActions],
        );
      },
    );
  }
}

class _CompactActions extends StatelessWidget {
  const _CompactActions({
    required this.wordId,
    this.onKnow,
    this.onLearn,
    this.onRepeat,
    this.onFavorite,
    this.onLater,
    required this.isFavorite,
    required this.isSavedForLater,
  });

  final String wordId;
  final VoidCallback? onKnow;
  final VoidCallback? onLearn;
  final VoidCallback? onRepeat;
  final VoidCallback? onFavorite;
  final VoidCallback? onLater;
  final bool isFavorite;
  final bool isSavedForLater;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (onKnow != null)
          IconButton.filledTonal(
            key: Key('compact_know_$wordId'),
            tooltip: 'I Know',
            onPressed: onKnow,
            icon: const Icon(Icons.check_rounded),
          ),
        if (onLearn != null)
          IconButton.filledTonal(
            key: Key('compact_learn_$wordId'),
            tooltip: 'Learn',
            onPressed: onLearn,
            icon: const Icon(Icons.school_rounded),
          ),
        if (onRepeat != null)
          IconButton.filledTonal(
            key: Key('compact_repeat_$wordId'),
            tooltip: 'Repeat Later',
            onPressed: onRepeat,
            icon: const Icon(Icons.replay_rounded),
          ),
        if (onFavorite != null)
          IconButton.filledTonal(
            key: Key('compact_favorite_$wordId'),
            tooltip: isFavorite ? 'Remove favorite' : 'Favorite',
            onPressed: onFavorite,
            color: isFavorite ? palette.violet : null,
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
          ),
        if (onLater != null)
          IconButton.filledTonal(
            key: Key('compact_later_$wordId'),
            tooltip: isSavedForLater ? 'Remove from later' : 'Save for later',
            onPressed: onLater,
            color: isSavedForLater ? palette.aqua : null,
            icon: Icon(
              isSavedForLater
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_add_outlined,
            ),
          ),
      ],
    );
  }
}
