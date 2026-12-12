import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../ads/ad_service.dart';
import '../../shared/cartoon_widgets.dart';
import '../gameplay/game_state.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 64, vertical: 14),
      child: CartoonCard(
        color: const Color(0xFF15192B),
        padding: const EdgeInsets.all(14),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            Row(
              children: [
                const Icon(Icons.settings_rounded, color: Colors.white),
                const SizedBox(width: 8),
                const Text(
                  'SETTINGS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const Spacer(),
                CartoonButton(
                  label: 'CLOSE',
                  compact: true,
                  color: const Color(0xFFFF5252),
                  textColor: Colors.white,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sound Effects',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                CartoonButton(
                  label: state.soundEnabled ? 'ON' : 'OFF',
                  compact: true,
                  color: state.soundEnabled
                      ? const Color(0xFF76FF03)
                      : const Color(0xFF546E7A),
                  onPressed: controller.toggleSound,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Save Game Now',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                CartoonButton(
                  label: 'SAVE',
                  compact: true,
                  color: const Color(0xFF00E5FF),
                  onPressed: () async {
                    await controller.saveNow();
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Privacy & Ad Consent',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                CartoonButton(
                  label: 'MANAGE',
                  compact: true,
                  color: const Color(0xFFFFD166),
                  onPressed: () =>
                      ref.read(adServiceProvider).showPrivacyOptions(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Reset All Progress',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                CartoonButton(
                  label: 'RESET',
                  compact: true,
                  color: const Color(0xFFFF5252),
                  textColor: Colors.white,
                  onPressed: () async {
                    await controller.resetAllProgress();
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            ),
            if (_bannerLoaded && _bannerAd != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: _bannerAd!.size.width.toDouble(),
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
            ],
          ],
        ),
        ),
      ),
    );
  }
}
