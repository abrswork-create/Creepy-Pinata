import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/audio_service.dart';
import '../../data/upgrade_data.dart';
import '../../economy/game_economy.dart';
import '../../shared/cartoon_widgets.dart';
import '../gameplay/game_state.dart';

class UpgradeShopSheet extends ConsumerWidget {
  const UpgradeShopSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final audio = ref.read(audioServiceProvider);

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
                Container(
                  width: 12,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFF76FF03),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'LABORATORY UPGRADES',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const Spacer(),
                Text(
                  'Candy: ${GameEconomy.formatNumber(state.candy)}',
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
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 3.1,
                ),
                itemCount: UpgradeCatalog.all.length,
                itemBuilder: (context, index) {
                  final def = UpgradeCatalog.all[index];
                  final level = state.upgradeLevel(def.id);
                  final isMaxed = def.maxLevel != null && level >= def.maxLevel!;
                  final cost = GameEconomy.calculateUpgradeCost(def, level);
                  final canAfford = !isMaxed && state.candy >= cost;
                  final totalBonusPct = (level * def.bonusPerLevel * 100).round();

                  return CartoonCard(
                    color: const Color(0xFF232942),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${def.name} (LV $level${def.maxLevel != null ? '/${def.maxLevel}' : ''})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${def.description} (+$totalBonusPct${def.unitLabel})',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CartoonButton(
                          label: isMaxed
                              ? 'MAX'
                              : GameEconomy.formatNumber(cost),
                          compact: true,
                          color: canAfford
                              ? const Color(0xFF76FF03)
                              : const Color(0xFF546E7A),
                          onPressed: canAfford
                              ? () {
                                  if (controller.buyUpgrade(def.id)) {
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
