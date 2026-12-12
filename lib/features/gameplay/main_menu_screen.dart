import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../ads/ad_service.dart';
import '../../shared/cartoon_widgets.dart';
import 'game_state.dart';

class MainMenuScreen extends ConsumerStatefulWidget {
  const MainMenuScreen({super.key});

  @override
  ConsumerState<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends ConsumerState<MainMenuScreen> {
  BannerAd? _bannerAd;
  bool _bannerLoaded = false;

  @override
  void initState() {
    super.initState();
    _bannerAd = ref.read(adServiceProvider).createMenuBannerAd(
      onLoaded: () {
        if (mounted) setState(() => _bannerLoaded = true);
      },
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _promptBonusCandyAd() async {
    final adService = ref.read(adServiceProvider);
    final controller = ref.read(gameControllerProvider.notifier);

    final shown = await adService.showRewardedAd(
      onUserEarnedReward: controller.grantAdBonusCurrency,
    );
    if (!shown && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rewarded ad is still loading. Please try again shortly.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/main_menu_bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                const Color(0xFF0A0E1C).withValues(alpha: 0.72),
                const Color(0xFF0A0E1C).withValues(alpha: 0.28),
              ],
            ),
          ),
          child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF191D2E),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.black,
                                  width: 2.5,
                                ),
                              ),
                              child: const Text(
                                'IDLE DESTRUCTION SIMULATOR',
                                style: TextStyle(
                                  color: Color(0xFF00E5FF),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Stack(
                              children: [
                                Text(
                                  'CREEPY\nPINATA',
                                  style: TextStyle(
                                    fontSize: 38,
                                    fontWeight: FontWeight.w900,
                                    height: 1.02,
                                    foreground: Paint()
                                      ..style = PaintingStyle.stroke
                                      ..strokeWidth = 7
                                      ..color = Colors.black,
                                  ),
                                ),
                                const Text(
                                  'CREEPY\nPINATA',
                                  style: TextStyle(
                                    fontSize: 38,
                                    fontWeight: FontWeight.w900,
                                    height: 1.02,
                                    color: Color(0xFFFFD166),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Smash cheerful toys in a bright meadow...\nuntil the lab seams start to tear.',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                shadows: [
                                  Shadow(
                                    color: Colors.black,
                                    blurRadius: 6,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                CartoonButton(
                                  label: state.totalTaps > 0 ? 'RESUME' : 'PLAY',
                                  icon: Icons.play_arrow_rounded,
                                  color: const Color(0xFF76FF03),
                                  onPressed: () {
                                    controller.enterGameplay();
                                    ref
                                        .read(adServiceProvider)
                                        .maybeShowButtonInterstitial();
                                  },
                                ),
                                CartoonButton(
                                  label: state.soundEnabled
                                      ? 'SFX ON'
                                      : 'SFX OFF',
                                  icon: state.soundEnabled
                                      ? Icons.volume_up_rounded
                                      : Icons.volume_off_rounded,
                                  color: const Color(0xFFFFD166),
                                  onPressed: () {
                                    controller.toggleSound();
                                    ref
                                        .read(adServiceProvider)
                                        .maybeShowButtonInterstitial();
                                  },
                                ),
                                CartoonButton(
                                  label: 'FREE CANDY (AD)',
                                  icon: Icons.card_giftcard_rounded,
                                  color: const Color(0xFFFF6B9D),
                                  onPressed: _promptBonusCandyAd,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      CartoonCard(
                        color: const Color(0xFF191D2E),
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                color: const Color(0xFF00BBF9),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 4,
                                ),
                              ),
                              child: const Center(
                                child: BabyBearEmblem(size: 68),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'STAGE ${state.currentStage}',
                              style: const TextStyle(
                                color: Color(0xFF00E5FF),
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Targets Broken: ${state.totalTargetsDestroyed}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_bannerLoaded && _bannerAd != null)
                SizedBox(
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
