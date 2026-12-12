import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/gameplay/game_state.dart';
import '../features/gameplay/gameplay_screen.dart';
import '../features/gameplay/main_menu_screen.dart';
import '../features/gameplay/splash_screen.dart';

class BrokenToyApp extends ConsumerWidget {
  const BrokenToyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screen = ref.watch(
      gameControllerProvider.select((state) => state.screen),
    );

    return MaterialApp(
      title: 'Creepy Pinata',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'SF Pro Rounded',
      ),
      home: switch (screen) {
        AppScreen.splash => const SplashScreen(),
        AppScreen.mainMenu => const MainMenuScreen(),
        AppScreen.gameplay => const GameplayScreen(),
      },
    );
  }
}
