import 'package:flutter/material.dart';

import '../domain/models.dart';
import '../theme/brain_theme.dart';
import '../widgets/brain_visual.dart';
import '../widgets/cascade_text.dart';
import '../widgets/glass.dart';
import 'app_controller.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller});

  final EnglishBrainController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String nativeLanguage = 'Russian';
  String level = 'A1';
  String goal = 'Daily conversation';
  LearningMode mode = LearningMode.standard;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return BrainScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(label: 'OQ', color: palette.aqua),
            const SizedBox(height: 14),
            CascadeText(
              'English Brain',
              style: Theme.of(context).textTheme.displaySmall,
              animateOnMount: true,
            ),
            const SizedBox(height: 8),
            Text(
              'Build your English system with a calm daily plan.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 26),
            GlassPanel(
              padding: const EdgeInsets.all(26),
              radius: 32,
              child: Column(
                children: [
                  const BrainProgressVisual(percent: 0, size: 170),
                  const SizedBox(height: 22),
                  _ChoiceGroup(
                    title: 'Native language',
                    options: const ['Russian', 'Uzbek', 'Spanish'],
                    value: nativeLanguage,
                    onChanged: (value) =>
                        setState(() => nativeLanguage = value),
                  ),
                  _ChoiceGroup(
                    title: 'Current level',
                    options: const ['A1', 'A2', 'B1', 'B2'],
                    value: level,
                    onChanged: (value) => setState(() => level = value),
                  ),
                  _ChoiceGroup(
                    title: 'Goal',
                    options: const [
                      'Daily conversation',
                      'Work',
                      'Travel',
                      'Exam',
                    ],
                    value: goal,
                    onChanged: (value) => setState(() => goal = value),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CascadeText(
                      'Daily words',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: LearningMode.values.map((learningMode) {
                      final selected = mode == learningMode;
                      return ChoiceChip(
                        key: Key('mode_${learningMode.id}'),
                        label: Text(
                          '${learningMode.label} ${learningMode.wordsPerDay}',
                        ),
                        selected: selected,
                        onSelected: (_) => setState(() => mode = learningMode),
                        selectedColor: palette.button.withValues(alpha: 0.18),
                        labelStyle: TextStyle(
                          color: palette.primaryText,
                          fontWeight: FontWeight.w800,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: palette.panelBorder),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('start_onboarding'),
                    onPressed: () => widget.controller.completeOnboarding(
                      nativeLanguage: nativeLanguage,
                      level: level,
                      goal: goal,
                      mode: mode,
                    ),
                    child: const Text('Start Today'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceGroup extends StatelessWidget {
  const _ChoiceGroup({
    required this.title,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = brainPalette(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CascadeText(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: options.map((option) {
              final selected = option == value;
              return ChoiceChip(
                label: Text(option),
                selected: selected,
                selectedColor: palette.button.withValues(alpha: 0.18),
                onSelected: (_) => onChanged(option),
                labelStyle: TextStyle(
                  color: palette.primaryText,
                  fontWeight: FontWeight.w800,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: palette.panelBorder),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
