import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ads/ad_service.dart';
import '../../audio/audio_service.dart';
import '../../data/rebirth_data.dart';
import '../../shared/cartoon_widgets.dart';
import '../gameplay/game_state.dart';

class RebirthScreen extends ConsumerWidget {
  const RebirthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final audio = ref.read(audioServiceProvider);

    final hammersToEarn =
        RebirthCatalog.calculateHammersEarned(state.highestStage);
    final canRebirth = hammersToEarn > 0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 42, vertical: 20),
      child: CartoonCard(
        color: const Color(0xFF15192B),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.autorenew_rounded, color: Color(0xFFFFD166)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'REBIRTH & TREE (${state.rebirthCount})',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Hammers: ${state.goldenHammers}',
                  style: const TextStyle(
                    color: Color(0xFFFFD166),
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 12),
                CartoonButton(
                  label: 'CLOSE',
                  compact: true,
                  color: const Color(0xFFFF5252),
                  textColor: Colors.white,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            CartoonCard(
              color: const Color(0xFF232942),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      canRebirth
                          ? 'Reset Candy, Weapons, Machines & Stage to earn +$hammersToEarn Golden Hammers! House, Story & Permanent Upgrades are kept.'
                          : 'Reach Stage ${RebirthCatalog.minStageForRebirth} to unlock Rebirth (Current Highest: ${state.highestStage}).',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CartoonButton(
                    label: canRebirth
                        ? 'REBIRTH (+$hammersToEarn)'
                        : 'STAGE ${RebirthCatalog.minStageForRebirth} REQ',
                    compact: true,
                    color: canRebirth
                        ? const Color(0xFFFFD166)
                        : const Color(0xFF546E7A),
                    onPressed: canRebirth
                        ? () {
                            if (controller.performRebirth()) {
                              audio.playSfx(AudioService.targetBreak);
                              ref
                                  .read(adServiceProvider)
                                  .maybeShowTransitionInterstitial();
                            }
                          }
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                itemCount: RebirthCatalog.permanentUpgrades.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final def = RebirthCatalog.permanentUpgrades[index];
                  final lvl = state.permanentUpgradeLevel(def.id);
                  final isMax = lvl >= def.maxLevel;
                  final cost = RebirthCatalog.calculateCost(def, lvl);
                  final canBuy = !isMax && state.goldenHammers >= cost;

                  return CartoonCard(
                    color: const Color(0xFF232942),
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${def.name} (LV $lvl/${def.maxLevel})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                def.description,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        CartoonButton(
                          label: isMax ? 'MAX' : '$cost HAMMER',
                          compact: true,
                          color: canBuy
                              ? const Color(0xFFFFD166)
                              : const Color(0xFF546E7A),
                          onPressed: canBuy
                              ? () {
                                  if (controller.buyPermanentUpgrade(def.id)) {
                                    audio.playSfx(AudioService.upgradeBuy);
                                  }
                                }
                              : null,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
