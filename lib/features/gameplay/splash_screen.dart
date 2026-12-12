import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ads/ad_service.dart';
import '../../shared/cartoon_widgets.dart';
import 'game_state.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final controller = ref.read(gameControllerProvider.notifier);
    final adService = ref.read(adServiceProvider);
    // Allow first frame to render so iOS UIApplicationState is active for ATT.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await controller.initializePersistence();
    await adService.initialize();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      controller.finishSplash();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF00D2FF), Color(0xFF191D2E)],
          ),
        ),
        child: Center(
          child: CartoonCard(
            color: const Color(0xFF191D2E),
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                BabyBearEmblem(size: 64),
                SizedBox(height: 12),
                Text(
                  'CREEPY PINATA',
                  style: TextStyle(
                    color: Color(0xFFFFD166),
                    fontWeight: FontWeight.w900,
                    fontSize: 24,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 10),
                SizedBox(
                  width: 180,
                  child: LinearProgressIndicator(
                    color: Color(0xFF00E5FF),
                    backgroundColor: Color(0xFF2B314A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
