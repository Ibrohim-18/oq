import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../data/dictionary_api.dart';
import '../domain/models.dart';
import '../theme/brain_theme.dart';
import '../widgets/brain_visual.dart';
import '../widgets/cascade_text.dart';
import '../widgets/glass.dart';
import '../widgets/word_card.dart';
import '../widgets/word_globe.dart';
import 'app_controller.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.controller});

  final EnglishBrainController controller;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int selectedIndex = 0;
  late final Timer _dayRefreshTimer;

  late final navItems = <_NavItem>[
    _NavItem('Home', Icons.home_rounded, 0),
    _NavItem('Words', Icons.style_rounded, 2),
    _NavItem('Dictionary', Icons.search_rounded, 5),
    _NavItem('More', Icons.grid_view_rounded, null),
  ];

  late final moreItems = <_NavItem>[
    _NavItem('Brain', Icons.psychology_alt_rounded, 1),
    _NavItem('Packs', Icons.lock_open_rounded, 3),
    _NavItem('Review', Icons.replay_rounded, 4),
    _NavItem('Saved', Icons.bookmarks_rounded, 6),
    _NavItem('Profile', Icons.person_rounded, 7),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _dayRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      unawaited(widget.controller.refreshForCurrentDay());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.controller.refreshForCurrentDay());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dayRefreshTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        controller: widget.controller,
        openTab: (index) => setState(() => selectedIndex = index),
      ),
      BrainScreen(controller: widget.controller),
      TodayWordsScreen(controller: widget.controller),
      PacksScreen(controller: widget.controller),
      ReviewScreen(controller: widget.controller),
      DictionaryScreen(controller: widget.controller),
      SavedWordsScreen(controller: widget.controller),
      ProfileScreen(controller: widget.controller),
    ];

    return BrainScaffold(
      bottomNavigationBar: _GlassDock(
        items: navItems,
        selectedIndex: selectedIndex,
        onSelected: (item) {
          if (item.targetIndex == null) {
            _showMoreMenu(context);
            return;
          }
          setState(() => selectedIndex = item.targetIndex!);
        },
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey(selectedIndex),
          child: screens[selectedIndex],
        ),
      ),
    );
  }

  Future<void> _showMoreMenu(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.22),
      builder: (context) {
        final palette = brainPalette(context);
        return SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: GlassPanel(
            radius: 28,
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in moreItems)
                  ListTile(
                    key: Key('nav_${item.label}'),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    leading: Icon(
                      item.icon,
                      color: selectedIndex == item.targetIndex
                          ? palette.button
                          : palette.secondaryText,
                    ),
                    title: CascadeText(
                      item.label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    trailing: selectedIndex == item.targetIndex
                        ? Icon(Icons.check_rounded, color: palette.button)
                        : null,
                    onTap: () {
                      Navigator.of(context).pop();
                      setState(() => selectedIndex = item.targetIndex!);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.openTab,
  });

  final EnglishBrainController controller;
  final ValueChanged<int> openTab;

  @override
  Widget build(BuildContext context) {
    final plan = controller.todayPlan;
    final palette = brainPalette(context);
    return _ScreenScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AppHeader(
            title: 'English Brain',
            subtitle: 'Good morning, ${controller.progress.name}',
          ),
          GlassPanel(
            radius: 24,
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final summary = Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CascadeText(
                      'Today\'s growth',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(fontSize: 21),
                      animateOnMount: true,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Your English system grows with every lesson.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 9),
                    StatusBadge(
                      label: '${controller.progress.streak} day streak',
                      icon: Icons.local_fire_department_rounded,
                      color: palette.violet,
                    ),
                  ],
                );
                if (constraints.maxWidth < 270) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: BrainProgressVisual(
                          percent: controller.brainPercent,
                          size: 118,
                        ),
                      ),
                      const SizedBox(height: 12),
                      summary,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    BrainProgressVisual(
                      percent: controller.brainPercent,
                      size: 118,
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: summary),
                  ],
                );
              },
            ),
          ),
          const SectionHeader(title: "Today's Plan", compact: true),
          GlassPanel(
            radius: 24,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _ContinueLearning(
                  controller: controller,
                  onOpenWords: () => openTab(2),
                ),
                const SizedBox(height: 14),
                _StatWrap(
                  compact: true,
                  children: [
                    StatTile(
                      value: '${plan.newWords.length}',
                      label: 'new words',
                      compact: true,
                    ),
                    StatTile(
                      value: '${plan.reviewWords.length}',
                      label: 'review words',
                      color: palette.violet,
                      compact: true,
                    ),
                    StatTile(
                      value: '${plan.quickTests}',
                      label: 'quick test',
                      color: palette.green,
                      compact: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Your Week', compact: true),
          _MomentumPanel(
            controller: controller,
            onOpenReview: () => openTab(4),
          ),
          const SectionHeader(title: 'Open Next', compact: true),
          _PackPreview(controller: controller),
        ],
      ),
    );
  }
}

class _ContinueLearning extends StatelessWidget {
  const _ContinueLearning({
    required this.controller,
    required this.onOpenWords,
  });

  final EnglishBrainController controller;
  final VoidCallback onOpenWords;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final plan = controller.todayPlan;
    final pack = _focusPack();
    final studied = pack.wordIds
        .where((id) => controller.statusFor(id) != WordStatus.newWord)
        .length;
    final remaining = math.max(0, pack.wordIds.length - studied);
    final progress = pack.wordIds.isEmpty ? 0.0 : studied / pack.wordIds.length;
    final packState = controller.stateForPack(pack);
    final minutes = math.max(2, math.min(8, remaining * 2));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 360),
          switchInCurve: Curves.easeOutCubic,
          child: plan.isComplete
              ? Row(
                  key: const ValueKey('done_today'),
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.green.withValues(alpha: 0.16),
                      ),
                      child: Icon(Icons.check_rounded, color: palette.green),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CascadeText(
                            'Done for today',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                            animateOnMount: true,
                          ),
                          SizedBox(height: 3),
                          _NextWordsCountdown(),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  key: const ValueKey('continue_learning'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.aqua.withValues(alpha: 0.14),
                          ),
                          child: Icon(
                            packState == PackState.inProgress
                                ? Icons.play_arrow_rounded
                                : Icons.auto_awesome_rounded,
                            color: palette.aqua,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CascadeText(
                                packState == PackState.inProgress
                                    ? 'Continue ${pack.title}'
                                    : 'Start ${pack.title}',
                                style: Theme.of(context).textTheme.titleMedium,
                                animateOnMount: true,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$minutes min lesson',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '$studied/${pack.wordIds.length}',
                          style: TextStyle(
                            color: palette.aqua,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: palette.ringBase,
                        valueColor: AlwaysStoppedAnimation(palette.aqua),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('start_today'),
            onPressed: onOpenWords,
            icon: Icon(
              plan.isComplete
                  ? Icons.visibility_rounded
                  : Icons.play_arrow_rounded,
            ),
            label: Text(plan.isComplete ? 'View Words' : 'Continue Learning'),
          ),
        ),
        const SizedBox(height: 14),
        Divider(height: 1, color: palette.panelBorder),
      ],
    );
  }

  WordPack _focusPack() {
    for (final state in [PackState.inProgress, PackState.available]) {
      for (final pack in packs) {
        if (controller.stateForPack(pack) == state) return pack;
      }
    }
    return packs.last;
  }
}

class _NextWordsCountdown extends StatefulWidget {
  const _NextWordsCountdown();

  @override
  State<_NextWordsCountdown> createState() => _NextWordsCountdownState();
}

class _NextWordsCountdownState extends State<_NextWordsCountdown> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final left = tomorrow.difference(now);
    return Text(
      'Next words in ${_compactCountdown(left)}',
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}

class _MomentumPanel extends StatelessWidget {
  const _MomentumPanel({required this.controller, required this.onOpenReview});

  final EnglishBrainController controller;
  final VoidCallback onOpenReview;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final plan = controller.todayPlan;
    final assigned =
        controller.progress.dailyWordIdsByDate[controller.todayKey] ?? const [];
    final target = assigned.length;
    final completed = math.max(0, target - plan.newWords.length);
    final questProgress = plan.isComplete
        ? 1.0
        : target == 0
        ? 0.0
        : completed / target;

    return GlassPanel(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WeeklyActivity(controller: controller),
          const SizedBox(height: 14),
          Divider(height: 1, color: palette.panelBorder),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.flag_rounded, color: palette.violet, size: 21),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Quest',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan.isComplete
                          ? 'Daily lesson complete'
                          : target == 0
                          ? 'Open your next pack'
                          : 'Learn $target words · $completed/$target',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 54,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: questProgress,
                    minHeight: 7,
                    backgroundColor: palette.ringBase,
                    valueColor: AlwaysStoppedAnimation(palette.violet),
                  ),
                ),
              ),
            ],
          ),
          if (controller.reviewCount > 0) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: palette.panelBorder),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.psychology_rounded, color: palette.aqua, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Smart Review',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${controller.reviewCount} words need reinforcement',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Start review',
                  onPressed: onOpenReview,
                  icon: const Icon(Icons.replay_rounded),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WeeklyActivity extends StatelessWidget {
  const _WeeklyActivity({required this.controller});

  final EnglishBrainController controller;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final today = controller.now;
    final start = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: today.weekday - 1));
    return Row(
      children: [
        for (var index = 0; index < 7; index++)
          Expanded(
            child: Builder(
              builder: (context) {
                final date = start.add(Duration(days: index));
                final complete = controller.progress.completedLessonDates
                    .contains(_compactDateKey(date));
                final isToday = _sameDay(date, today);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      labels[index],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isToday
                            ? palette.primaryText
                            : palette.secondaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      width: isToday ? 22 : 18,
                      height: isToday ? 22 : 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: complete
                            ? palette.green
                            : Colors.white.withValues(alpha: 0.08),
                        border: Border.all(
                          color: isToday ? palette.aqua : palette.panelBorder,
                          width: isToday ? 2 : 1,
                        ),
                        boxShadow: complete
                            ? [
                                BoxShadow(
                                  color: palette.green.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                      child: complete
                          ? const Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }
}

String _compactCountdown(Duration duration) {
  final safe = duration.isNegative ? Duration.zero : duration;
  final hours = safe.inHours.toString().padLeft(2, '0');
  final minutes = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

String _compactDateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

bool _sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

class BrainScreen extends StatelessWidget {
  const BrainScreen({super.key, required this.controller});

  final EnglishBrainController controller;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return _ScreenScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AppHeader(title: 'English Brain', subtitle: 'Progress center'),
          GlassPanel(
            child: Column(
              children: [
                BrainProgressVisual(
                  percent: controller.brainPercent,
                  size: 210,
                ),
                const SizedBox(height: 14),
                Text(
                  '${controller.learnedCount} of 350,000 words studied',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Estimated modern English vocabulary',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),
                _StatWrap(
                  children: [
                    StatTile(
                      value: '${controller.learnedCount}',
                      label: 'Words studied',
                    ),
                    StatTile(
                      value: '${controller.strongCount}',
                      label: 'Strong words',
                      color: palette.green,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _StatWrap(
                  children: [
                    StatTile(
                      value: '${controller.weakCount}',
                      label: 'Weak words',
                      color: palette.violet,
                    ),
                    StatTile(
                      value: '${controller.reviewCount}',
                      label: 'Need review',
                      color: palette.aqua,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Growth Path'),
          GlassPanel(
            child: Column(
              children: ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'].map((level) {
                final active = level == controller.progress.level;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    active
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: active ? palette.aqua : palette.secondaryText,
                  ),
                  title: Text(level),
                  subtitle: Text(active ? 'Current level' : 'Locked path'),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class TodayWordsScreen extends StatelessWidget {
  const TodayWordsScreen({super.key, required this.controller});

  final EnglishBrainController controller;

  @override
  Widget build(BuildContext context) {
    final plan = controller.todayPlan;
    return _ScreenScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AppHeader(
            title: "Today's Words",
            subtitle:
                '${plan.newWords.length} / ${controller.progress.learningMode.wordsPerDay} unlocked',
          ),
          if (plan.isComplete)
            const GlassPanel(
              margin: EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: BrainColors.green),
                  SizedBox(width: 10),
                  Expanded(child: Text('Today lesson is complete.')),
                ],
              ),
            ),
          if (plan.newWords.isEmpty)
            const _NextDailyWordsPanel()
          else
            ...plan.newWords.map(
              (word) => WordCard(
                word: word,
                status: controller.statusFor(word.id),
                onKnow: () => controller.markWord(word.id, WordAction.know),
                onLearn: () => controller.markWord(word.id, WordAction.learn),
                onRepeat: () =>
                    controller.markWord(word.id, WordAction.repeatLater),
                onFavorite: () => controller.toggleFavorite(word.id),
                onLater: () => controller.saveForLater(word.id),
                isFavorite: controller.progress.favoriteWordIds.contains(
                  word.id,
                ),
                isSavedForLater: controller.progress.savedForLaterWordIds
                    .contains(word.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _NextDailyWordsPanel extends StatefulWidget {
  const _NextDailyWordsPanel();

  @override
  State<_NextDailyWordsPanel> createState() => _NextDailyWordsPanelState();
}

class _NextDailyWordsPanelState extends State<_NextDailyWordsPanel> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final timeLeft = tomorrow.difference(now);
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timer_rounded, color: palette.aqua),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Next words',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusBadge(
                label: 'in ${_formatDailyCountdown(timeLeft)}',
                color: palette.aqua,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Tomorrow your daily words refresh. Open Packs to see future unlocks.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  String _formatDailyCountdown(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final hours = safe.inHours.toString().padLeft(2, '0');
    final minutes = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}

class PacksScreen extends StatefulWidget {
  const PacksScreen({super.key, required this.controller});

  final EnglishBrainController controller;

  @override
  State<PacksScreen> createState() => _PacksScreenState();
}

class _PacksScreenState extends State<PacksScreen> {
  late final Timer _countdownTimer;
  late String _visibleDateKey;

  @override
  void initState() {
    super.initState();
    _visibleDateKey = _dateKey(DateTime.now());
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        final currentDateKey = _dateKey(DateTime.now());
        if (currentDateKey != _visibleDateKey) {
          _visibleDateKey = currentDateKey;
          unawaited(widget.controller.refreshForCurrentDay());
        }
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final now = DateTime.now();
    return _ScreenScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AppHeader(
            title: 'Word Packs',
            subtitle: 'Open, continue, or unlock',
          ),
          ...packs.map((pack) {
            final state = widget.controller.stateForPack(pack);
            final locked = state == PackState.locked;
            final unlockInfo = locked
                ? _unlockInfo(pack: pack, now: now)
                : null;
            final label = switch (state) {
              PackState.completed => 'Completed',
              PackState.inProgress => 'Continue',
              PackState.available => 'Open now',
              PackState.locked => unlockInfo!.badgeLabel,
            };
            final icon = switch (state) {
              PackState.completed => Icons.check_circle_rounded,
              PackState.inProgress => Icons.play_arrow_rounded,
              PackState.available => Icons.lock_open_rounded,
              PackState.locked =>
                unlockInfo!.canUnlockToday
                    ? Icons.flag_rounded
                    : Icons.timer_rounded,
            };
            final color = switch (state) {
              PackState.completed => palette.green,
              PackState.inProgress => palette.aqua,
              PackState.available => palette.green,
              PackState.locked =>
                unlockInfo!.canUnlockToday ? palette.button : palette.aqua,
            };
            return GlassPanel(
              key: Key('pack_${pack.id}'),
              margin: const EdgeInsets.only(bottom: 14),
              onTap: locked ? null : () => _openPack(pack),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final details = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CascadeText(
                        pack.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        locked
                            ? unlockInfo!.detail
                            : state == PackState.inProgress
                            ? '${pack.wordIds.where((id) => widget.controller.statusFor(id) == WordStatus.newWord).length} of ${pack.wordIds.length} words left'
                            : '${pack.wordIds.length} words ready in ${pack.topic}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  );
                  if (constraints.maxWidth < 430) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(icon, color: color),
                            const SizedBox(width: 12),
                            Expanded(child: details),
                            if (!locked)
                              Icon(
                                Icons.chevron_right_rounded,
                                color: palette.secondaryText,
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        StatusBadge(label: label, color: color),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Icon(icon, color: color),
                      const SizedBox(width: 14),
                      Expanded(child: details),
                      StatusBadge(label: label, color: color),
                      if (!locked) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: palette.secondaryText,
                        ),
                      ],
                    ],
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _openPack(WordPack pack) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.38),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.86,
          minChildSize: 0.56,
          maxChildSize: 0.94,
          builder: (context, scrollController) {
            final palette = brainPalette(context);
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    border: Border(top: BorderSide(color: palette.panelBorder)),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [
                              Color(0xF21A2348),
                              Color(0xF20C4556),
                              Color(0xF239245D),
                            ]
                          : const [
                              Color(0xFAFFFFFF),
                              Color(0xFAE8F7FF),
                              Color(0xFAF3EBFF),
                            ],
                      stops: const [0, 0.56, 1],
                    ),
                  ),
                  child: AnimatedBuilder(
                    animation: widget.controller,
                    builder: (context, _) {
                      final packWords = pack.wordIds
                          .map((id) => widget.controller.wordById[id])
                          .whereType<Word>()
                          .toList(growable: false);
                      final studied = packWords
                          .where(
                            (word) =>
                                widget.controller.statusFor(word.id) !=
                                WordStatus.newWord,
                          )
                          .length;
                      final progress = packWords.isEmpty
                          ? 0.0
                          : studied / packWords.length;
                      return Column(
                        children: [
                          const SizedBox(height: 9),
                          Container(
                            width: 38,
                            height: 4,
                            decoration: BoxDecoration(
                              color: palette.secondaryText.withValues(
                                alpha: 0.34,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CascadeText(
                                        pack.title,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineMedium,
                                        animateOnMount: true,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$studied of ${packWords.length} words studied',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Close',
                                  onPressed: () =>
                                      Navigator.of(sheetContext).pop(),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                backgroundColor: palette.ringBase,
                                valueColor: AlwaysStoppedAnimation(
                                  palette.aqua,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: ListView.builder(
                              controller: scrollController,
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                              itemCount: packWords.length,
                              itemBuilder: (context, index) {
                                final word = packWords[index];
                                return WordCard(
                                  word: word,
                                  status: widget.controller.statusFor(word.id),
                                  compact: true,
                                  onKnow: () => widget.controller.markWord(
                                    word.id,
                                    WordAction.know,
                                  ),
                                  onLearn: () => widget.controller.markWord(
                                    word.id,
                                    WordAction.learn,
                                  ),
                                  onRepeat: () => widget.controller.markWord(
                                    word.id,
                                    WordAction.repeatLater,
                                  ),
                                  onFavorite: () =>
                                      widget.controller.toggleFavorite(word.id),
                                  onLater: () =>
                                      widget.controller.saveForLater(word.id),
                                  isFavorite: widget
                                      .controller
                                      .progress
                                      .favoriteWordIds
                                      .contains(word.id),
                                  isSavedForLater: widget
                                      .controller
                                      .progress
                                      .savedForLaterWordIds
                                      .contains(word.id),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  _PackUnlockInfo _unlockInfo({required WordPack pack, required DateTime now}) {
    final completedLessons = widget.controller.completedLessons;
    final remainingLessons = pack.unlockAfterLessons - completedLessons;
    final todayComplete = widget.controller.progress.completedLessonDates
        .contains(_dateKey(now));

    if (remainingLessons <= 1 && !todayComplete) {
      return const _PackUnlockInfo(
        canUnlockToday: true,
        badgeLabel: 'Finish today',
        detail: "Complete today's lesson to unlock.",
      );
    }

    if (remainingLessons > 1) {
      final lessonLabel = remainingLessons == 1 ? 'lesson' : 'lessons';
      return _PackUnlockInfo(
        canUnlockToday: false,
        badgeLabel: '$remainingLessons $lessonLabel left',
        detail: 'Complete daily lessons to unlock.',
      );
    }

    final target = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
    final timeLeft = target.difference(now);
    return _PackUnlockInfo(
      canUnlockToday: false,
      badgeLabel: 'Next opens in ${_formatCountdown(timeLeft)}',
      detail: '${_formatUnlockDate(target, now)} - opens automatically.',
    );
  }

  String _formatCountdown(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final days = safe.inDays;
    final hours = safe.inHours.remainder(24).toString().padLeft(2, '0');
    final minutes = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (days > 0) {
      return '${days}d $hours:$minutes:$seconds';
    }
    return '$hours:$minutes:$seconds';
  }

  String _formatUnlockDate(DateTime target, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(target.year, target.month, target.day);
    final dayDelta = targetDay.difference(today).inDays;
    if (dayDelta == 1) {
      return 'Tomorrow';
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return 'Opens ${months[target.month - 1]} ${target.day}';
  }

  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _PackUnlockInfo {
  const _PackUnlockInfo({
    required this.canUnlockToday,
    required this.badgeLabel,
    required this.detail,
  });

  final bool canUnlockToday;
  final String badgeLabel;
  final String detail;
}

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.controller});

  final EnglishBrainController controller;

  @override
  Widget build(BuildContext context) {
    final reviewWords = controller.todayPlan.reviewWords;
    final first = reviewWords.isEmpty ? null : reviewWords.first;
    final palette = brainPalette(context);
    return _ScreenScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AppHeader(
            title: 'Review Today',
            subtitle: 'Strengthen memory',
          ),
          GlassPanel(
            child: Column(
              children: [
                _StatWrap(
                  children: [
                    StatTile(
                      value: '${controller.reviewCount}',
                      label: 'need review',
                    ),
                    StatTile(
                      value: '${controller.weakCount}',
                      label: 'weak words',
                      color: palette.violet,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: first == null
                      ? null
                      : () => controller.markWord(first.id, WordAction.know),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Start Review'),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Quick Test'),
          if (first == null)
            const GlassPanel(child: Text('Repeat Later words appear here.'))
          else
            _QuickTest(word: first, controller: controller),
          const SectionHeader(title: 'Review Queue'),
          ...reviewWords.map(
            (word) => WordCard(
              word: word,
              status: controller.statusFor(word.id),
              compact: true,
              onKnow: () => controller.markWord(word.id, WordAction.know),
              onLearn: () => controller.markWord(word.id, WordAction.learn),
              onRepeat: () =>
                  controller.markWord(word.id, WordAction.repeatLater),
              isFavorite: controller.progress.favoriteWordIds.contains(word.id),
              isSavedForLater: controller.progress.savedForLaterWordIds
                  .contains(word.id),
            ),
          ),
        ],
      ),
    );
  }
}

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key, required this.controller});

  final EnglishBrainController controller;

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen>
    with SingleTickerProviderStateMixin {
  String query = '';
  final DictionaryApi _api = DictionaryApi();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  Timer? _wordRotationTimer;
  late final AnimationController _cardProgress;
  List<String> _suggestions = const [];
  bool _isLoading = false;
  String? _error;
  int _requestId = 0;
  int _activeWordIndex = 0;

  @override
  void initState() {
    super.initState();
    _cardProgress = AnimationController(
      vsync: this,
      duration: const Duration(minutes: 1),
    )..repeat();
    _wordRotationTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      final learnedWords = widget.controller.learnedWords;
      if (!mounted || learnedWords.length < 2 || query.trim().isNotEmpty) {
        return;
      }
      setState(() {
        _activeWordIndex = (_activeWordIndex + 1) % learnedWords.length;
      });
      _restartCardProgress();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _wordRotationTimer?.cancel();
    _cardProgress.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final cleanValue = value.trim();
    if (cleanValue.isEmpty) {
      _restartCardProgress();
    } else {
      _cardProgress.stop();
    }
    setState(() {
      query = value;
      _error = null;
      if (cleanValue.length < 2) {
        _suggestions = const [];
        _isLoading = false;
      }
    });
    if (cleanValue.length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _searchOnline(value);
    });
  }

  Future<void> _searchOnline(String value) async {
    final clean = value.trim();
    if (clean.length < 2) return;
    final requestId = ++_requestId;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final responses = await Future.wait<Object?>([
        _api.suggestions(clean),
        _api.lookup(clean),
      ]);
      if (!mounted || requestId != _requestId) return;
      final word = responses[1] as Word?;
      if (word != null) {
        await widget.controller.cacheDictionaryWord(word);
      }
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _suggestions = responses[0] as List<String>;
        _isLoading = false;
        _error = word == null
            ? 'Choose a suggestion or enter a full word.'
            : null;
      });
    } on DictionaryApiException {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _error = 'Online dictionary is unavailable. Check your connection.';
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _error = 'Could not load this word.';
      });
    }
  }

  void _selectSuggestion(String value) {
    _debounce?.cancel();
    _cardProgress.stop();
    _searchController.text = value;
    _searchController.selection = TextSelection.collapsed(offset: value.length);
    setState(() => query = value);
    _searchOnline(value);
  }

  void _selectLearnedWord(Word word) {
    final index = widget.controller.learnedWords.indexWhere(
      (candidate) => candidate.id == word.id,
    );
    if (index < 0) return;
    setState(() => _activeWordIndex = index);
    _restartCardProgress();
  }

  void _restartCardProgress() {
    _cardProgress
      ..stop()
      ..value = 0
      ..repeat();
  }

  @override
  Widget build(BuildContext context) {
    final learnedWords = widget.controller.learnedWords;
    final cleanQuery = query.trim();
    final searchResults = cleanQuery.isEmpty
        ? const <Word>[]
        : widget.controller.searchDictionary(cleanQuery);
    final featuredWord = cleanQuery.isEmpty
        ? learnedWords.isEmpty
              ? null
              : learnedWords[_activeWordIndex % learnedWords.length]
        : searchResults.firstOrNull;
    return _ScreenScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AppHeader(
            title: 'Brain Globe',
            subtitle: '${learnedWords.length} learned words',
          ),
          WordGlobe(
            words: learnedWords,
            activeWordId: featuredWord?.id,
            onWordSelected: _selectLearnedWord,
          ),
          const SizedBox(height: 12),
          GlassPanel(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: TextField(
              key: const Key('dictionary_search'),
              controller: _searchController,
              onChanged: _onQueryChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: _searchOnline,
              decoration: InputDecoration(
                icon: const Icon(Icons.search_rounded),
                hintText: 'Search word, topic, or translation',
                border: InputBorder.none,
                suffixIcon: _isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
            ),
          ),
          if (_suggestions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _suggestions
                  .map(
                    (suggestion) => ActionChip(
                      avatar: const Icon(Icons.north_west_rounded, size: 16),
                      label: Text(suggestion),
                      onPressed: () => _selectSuggestion(suggestion),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: Theme.of(context).textTheme.bodyMedium),
          ],
          if (cleanQuery.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Word discovery by Datamuse. Definitions from Wiktionary.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 18),
          if (featuredWord == null)
            GlassPanel(
              child: Text(
                cleanQuery.isEmpty
                    ? 'Learn your first words to fill the globe.'
                    : 'No matching word found.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          else
            AnimatedBuilder(
              animation: _cardProgress,
              builder: (context, _) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.06, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: WordCard(
                  key: ValueKey(featuredWord.id),
                  word: featuredWord,
                  status: widget.controller.statusFor(featuredWord.id),
                  compact: true,
                  progress: cleanQuery.isEmpty ? _cardProgress.value : null,
                  onFavorite: () =>
                      widget.controller.toggleFavorite(featuredWord.id),
                  onLater: () =>
                      widget.controller.saveForLater(featuredWord.id),
                  isFavorite: widget.controller.progress.favoriteWordIds
                      .contains(featuredWord.id),
                  isSavedForLater: widget
                      .controller
                      .progress
                      .savedForLaterWordIds
                      .contains(featuredWord.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SavedWordsScreen extends StatelessWidget {
  const SavedWordsScreen({super.key, required this.controller});

  final EnglishBrainController controller;

  @override
  Widget build(BuildContext context) {
    final savedWords = controller.savedForLaterWords;
    final palette = brainPalette(context);
    final savedSubtitle = savedWords.length == 1
        ? '1 word saved for later'
        : '${savedWords.length} words saved for later';
    return _ScreenScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AppHeader(
            title: 'Saved',
            subtitle: savedWords.isEmpty
                ? 'Words you save for later appear here'
                : savedSubtitle,
          ),
          if (savedWords.isEmpty)
            GlassPanel(
              child: Row(
                children: [
                  Icon(
                    Icons.bookmark_add_outlined,
                    color: palette.aqua,
                    size: 30,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Tap the bookmark on any word to keep it here.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            )
          else
            ...savedWords.map(
              (word) => WordCard(
                word: word,
                status: controller.statusFor(word.id),
                compact: true,
                onFavorite: () => controller.toggleFavorite(word.id),
                onLater: () => controller.saveForLater(word.id),
                isFavorite: controller.progress.favoriteWordIds.contains(
                  word.id,
                ),
                isSavedForLater: controller.progress.savedForLaterWordIds
                    .contains(word.id),
              ),
            ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.controller});

  final EnglishBrainController controller;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return _ScreenScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AppHeader(
            title: 'Profile',
            subtitle: 'Your learning settings',
          ),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CascadeText(
                  controller.progress.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                  animateOnMount: true,
                ),
                const SizedBox(height: 16),
                _ProfileRow('Level', controller.progress.level),
                _ProfileRow('Goal', controller.progress.goal),
                _ProfileRow(
                  'Daily mode',
                  controller.progress.learningMode.label,
                ),
                _ProfileRow('Streak', '${controller.progress.streak} days'),
                _ProfileRow('Points', '${controller.progress.points}'),
                _ProfileRow('Premium', 'Free MVP'),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  key: const Key('dark_mode_switch'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Color Glass',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    'Vivid midnight palette',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  value: controller.progress.isDarkMode,
                  onChanged: controller.setDarkMode,
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Achievements'),
          GlassPanel(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                StatusBadge(
                  label: controller.learnedCount >= 10
                      ? 'First 10 Words'
                      : 'First Lesson',
                  icon: Icons.emoji_events_rounded,
                  color: palette.violet,
                ),
                StatusBadge(
                  label: '${controller.progress.streak} Day Streak',
                  icon: Icons.local_fire_department_rounded,
                ),
                StatusBadge(
                  label: '${controller.brainPercentLabel} Brain',
                  icon: Icons.psychology_rounded,
                  color: palette.green,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTest extends StatefulWidget {
  const _QuickTest({required this.word, required this.controller});

  final Word word;
  final EnglishBrainController controller;

  @override
  State<_QuickTest> createState() => _QuickTestState();
}

class _QuickTestState extends State<_QuickTest> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final options = <String>{
      widget.word.translation,
      ...words
          .where((word) => word.id != widget.word.id)
          .map((word) => word.translation),
    }.take(4).toList();
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose the correct meaning:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          CascadeText(
            widget.word.word,
            style: Theme.of(context).textTheme.titleLarge,
            animateOnMount: true,
          ),
          const SizedBox(height: 14),
          ...options.map(
            (option) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: () {
                  setState(() => selected = option);
                  widget.controller.markWord(
                    widget.word.id,
                    option == widget.word.translation
                        ? WordAction.know
                        : WordAction.repeatLater,
                  );
                },
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(option),
                ),
              ),
            ),
          ),
          if (selected != null)
            Text(
              selected == widget.word.translation ? 'Correct' : 'Try again',
              style: TextStyle(
                color: selected == widget.word.translation
                    ? palette.green
                    : palette.violet,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }
}

class _PackPreview extends StatelessWidget {
  const _PackPreview({required this.controller});

  final EnglishBrainController controller;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final next = packs.firstWhere(
      (pack) => controller.stateForPack(pack) == PackState.locked,
      orElse: () => packs.last,
    );
    final locked = controller.stateForPack(next) == PackState.locked;
    return GlassPanel(
      radius: 30,
      child: Row(
        children: [
          Icon(
            locked ? Icons.lock_rounded : Icons.lock_open_rounded,
            color: locked ? palette.secondaryText : palette.green,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CascadeText(
                  next.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  locked
                      ? "Finish today's lesson to unlock this pack."
                      : 'Ready for learning.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AppHeader extends StatelessWidget {
  const _AppHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CascadeText(
            title,
            style: Theme.of(context).textTheme.displaySmall,
            animateOnMount: true,
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _StatWrap extends StatelessWidget {
  const _StatWrap({required this.children, this.compact = false});

  final List<Widget> children;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < (compact ? 250 : 380)) {
          return Column(
            children: [
              for (var index = 0; index < children.length; index++) ...[
                SizedBox(width: double.infinity, child: children[index]),
                if (index != children.length - 1)
                  SizedBox(height: compact ? 8 : 10),
              ],
            ],
          );
        }
        return Row(
          children: [
            for (var index = 0; index < children.length; index++) ...[
              Expanded(child: children[index]),
              if (index != children.length - 1)
                SizedBox(width: compact ? 8 : 10),
            ],
          ],
        );
      },
    );
  }
}

class _ScreenScroll extends StatelessWidget {
  const _ScreenScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 156),
      child: child,
    );
  }
}

class _GlassDock extends StatelessWidget {
  const _GlassDock({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<_NavItem> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const telegramBlue = Color(0xFF2AABEE);
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: isDark
                      ? const Color(0xD91B2440)
                      : Colors.white.withValues(alpha: 0.76),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.14)
                        : Colors.white.withValues(alpha: 0.86),
                    width: 1,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: isDark ? 0.14 : 0.82),
                      telegramBlue.withValues(alpha: isDark ? 0.12 : 0.1),
                      palette.violet.withValues(alpha: isDark ? 0.08 : 0.04),
                    ],
                    stops: const [0.0, 0.62, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: telegramBlue.withValues(
                        alpha: isDark ? 0.2 : 0.16,
                      ),
                      blurRadius: 28,
                      spreadRadius: -12,
                      offset: const Offset(0, 14),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.28 : 0.08,
                      ),
                      blurRadius: 18,
                      spreadRadius: -14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: _DockWaterPainter(isDark: isDark),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Row(
                      children: [
                        for (var index = 0; index < items.length; index++)
                          Expanded(
                            child: _DockButton(
                              item: items[index],
                              selected: items[index].isSelected(
                                selectedIndex,
                                items,
                              ),
                              onTap: () => onSelected(items[index]),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const telegramBlue = Color(0xFF2AABEE);
    return LayoutBuilder(
      builder: (context, constraints) {
        final showLabel = selected && constraints.maxWidth >= 78;
        final foregroundColor = selected
            ? Colors.white
            : isDark
            ? const Color(0xFFC8D3E7)
            : const Color(0xFF557086);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: Key('nav_${item.label}'),
              borderRadius: BorderRadius.circular(999),
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 210),
                curve: Curves.easeOutCubic,
                height: 48,
                padding: EdgeInsets.symmetric(horizontal: showLabel ? 12 : 0),
                decoration: BoxDecoration(
                  color: selected
                      ? null
                      : Colors.white.withValues(alpha: isDark ? 0.03 : 0.0),
                  borderRadius: BorderRadius.circular(999),
                  gradient: selected
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF5BC8FF),
                            telegramBlue,
                            const Color(0xFF1889D8),
                          ],
                          stops: const [0.0, 0.55, 1.0],
                        )
                      : null,
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: telegramBlue.withValues(alpha: 0.32),
                            blurRadius: 18,
                            spreadRadius: -7,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  children: [
                    if (selected)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.3),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                              stops: const [0.0, 0.54],
                            ),
                          ),
                        ),
                      ),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(item.icon, color: foregroundColor, size: 22),
                          if (showLabel) ...[
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                item.label,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: TextStyle(
                                  color: palette.buttonText,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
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
}

class _DockWaterPainter extends CustomPainter {
  const _DockWaterPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final topSheen = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: isDark ? 0.18 : 0.5),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.46));

    final wave = Path()
      ..moveTo(size.width * 0.07, size.height * 0.2)
      ..cubicTo(
        size.width * 0.24,
        size.height * 0.02,
        size.width * 0.42,
        size.height * 0.34,
        size.width * 0.58,
        size.height * 0.18,
      )
      ..cubicTo(
        size.width * 0.72,
        size.height * 0.05,
        size.width * 0.86,
        size.height * 0.14,
        size.width * 0.94,
        size.height * 0.08,
      );

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), topSheen);
    canvas.drawPath(
      wave,
      Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.16 : 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant _DockWaterPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.targetIndex);

  final String label;
  final IconData icon;
  final int? targetIndex;

  bool isSelected(int selectedIndex, List<_NavItem> primaryItems) {
    if (targetIndex != null) {
      return targetIndex == selectedIndex;
    }
    return primaryItems.every((item) => item.targetIndex != selectedIndex);
  }
}
