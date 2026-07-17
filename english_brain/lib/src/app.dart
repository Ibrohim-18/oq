import 'package:flutter/material.dart';

import 'data/progress_store.dart';
import 'features/app_controller.dart';
import 'features/main_shell.dart';
import 'features/onboarding_screen.dart';
import 'theme/brain_theme.dart';

class EnglishBrainApp extends StatefulWidget {
  const EnglishBrainApp({super.key, required this.store});

  final ProgressStore store;

  @override
  State<EnglishBrainApp> createState() => _EnglishBrainAppState();
}

class _EnglishBrainAppState extends State<EnglishBrainApp> {
  late final EnglishBrainController controller;
  late final Future<void> boot;

  @override
  void initState() {
    super.initState();
    controller = EnglishBrainController(store: widget.store);
    boot = controller.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'OQ',
          debugShowCheckedModeBanner: false,
          theme: buildBrainTheme(Brightness.light),
          darkTheme: buildBrainTheme(Brightness.dark),
          themeMode: controller.progress.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: FutureBuilder<void>(
            future: boot,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const BrainLoadingScreen();
              }
              return controller.progress.isOnboarded
                  ? MainShell(controller: controller)
                  : OnboardingScreen(controller: controller);
            },
          ),
        );
      },
    );
  }
}

class BrainLoadingScreen extends StatelessWidget {
  const BrainLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFEAF6FF), Color(0xFFF7F7FF)],
          ),
        ),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
