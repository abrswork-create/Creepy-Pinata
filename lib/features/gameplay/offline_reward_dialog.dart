import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ads/ad_service.dart';
import '../../economy/game_economy.dart';
import '../../shared/cartoon_widgets.dart';
import 'game_state.dart';

class OfflineRewardDialog extends ConsumerWidget {
  const OfflineRewardDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final adService = ref.read(adServiceProvider);

    final mins = (state.pendingOfflineSeconds / 60).floor();
    final rewardText = GameEconomy.formatNumber(state.pendingOfflineCandy);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 90, vertical: 24),
      child: CartoonCard(
        color: const Color(0xFF15192B),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'WELCOME BACK!',
              style: TextStyle(
                color: Color(0xFF00E5FF),
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Your machines worked for $mins minutes while you were away.',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              '+$rewardText CANDY',
              style: const TextStyle(
                color: Color(0xFFFFD166),
                fontWeight: FontWeight.w900,
                fontSize: 26,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CartoonButton(
                  label: 'CLAIM',
                  compact: true,
                  color: const Color(0xFF76FF03),
                  onPressed: () {
                    controller.claimOfflineReward(doubled: false);
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(width: 12),
                CartoonButton(
                  label: 'WATCH AD FOR 2X',
                  compact: true,
                  color: const Color(0xFFFFD166),
                  onPressed: () async {
                    final shown = await adService.showRewardedAd(
                      onUserEarnedReward: () {
                        controller.claimOfflineReward(doubled: true);
                      },
                    );
                    if (!shown) {
                      controller.claimOfflineReward(doubled: false);
                    }
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
