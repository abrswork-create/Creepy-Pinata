import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/audio_service.dart';
import '../../data/automation_data.dart';
import '../../data/upgrade_data.dart';
import '../../economy/game_economy.dart';
import '../../shared/cartoon_widgets.dart';
import '../gameplay/game_state.dart';

class AutomationShopSheet extends ConsumerWidget {
  const AutomationShopSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final audio = ref.read(audioServiceProvider);

    final machineDmgLvl = state.upgradeLevel(UpgradeId.machineDamage);
    final machineSpdLvl = state.upgradeLevel(UpgradeId.machineSpeed);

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
                    color: const Color(0xFF00E5FF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'AUTOMATION MACHINES',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const Spacer(),
                Text(
                  'DPS: ${GameEconomy.formatNumber(state.totalDps)}/s  •  Candy: ${GameEconomy.formatNumber(state.candy)}',
                  style: const TextStyle(
                    color: Color(0xFF00E5FF),
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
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
              child: ListView.separated(
                itemCount: MachineCatalog.all.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final def = MachineCatalog.all[index];
                  final level = state.machineLevel(def.id);
                  final stageMet = state.highestStage >= def.unlockStage;
                  final cost = GameEconomy.calculateMachinePrice(def, level);
                  final canAfford = stageMet && state.candy >= cost;

                  final dmg = GameEconomy.calculateMachineDamage(
                    def: def,
                    level: level == 0 ? 1 : level,
                    machineDamageUpgradeLevel: machineDmgLvl,
                  );
                  final interval = GameEconomy.calculateMachineInterval(
                    def: def,
                    machineSpeedUpgradeLevel: machineSpdLvl,
                  );

                  return CartoonCard(
                    color: const Color(0xFF232942),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: def.accentColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.black, width: 2.5),
                          ),
                          child: const Icon(
                            Icons.precision_manufacturing_rounded,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    def.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (level > 0)
                                    Text(
                                      'LV $level',
                                      style: const TextStyle(
                                        color: Color(0xFF00E5FF),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                stageMet
                                    ? '${def.description} • ${GameEconomy.formatNumber(dmg)} DMG / ${interval.toStringAsFixed(1)}s'
                                    : 'Unlocks at Stage ${def.unlockStage}',
                                style: TextStyle(
                                  color: stageMet
                                      ? Colors.white70
                                      : Colors.amberAccent,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        CartoonButton(
                          label: !stageMet
                              ? 'LOCKED'
                              : level == 0
                                  ? 'BUILD ${GameEconomy.formatNumber(cost)}'
                                  : 'UPG ${GameEconomy.formatNumber(cost)}',
                          compact: true,
                          color: canAfford
                              ? const Color(0xFF00E5FF)
                              : const Color(0xFF546E7A),
                          onPressed: canAfford
                              ? () {
                                  if (controller.buyOrUpgradeMachine(def.id)) {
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
