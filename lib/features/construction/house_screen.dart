import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/audio_service.dart';
import '../../data/house_data.dart';
import '../../economy/game_economy.dart';
import '../../shared/cartoon_widgets.dart';
import '../gameplay/game_state.dart';

class HouseScreen extends ConsumerWidget {
  const HouseScreen({super.key});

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
                const Icon(Icons.house_rounded, color: Color(0xFFFFB300)),
                const SizedBox(width: 8),
                const Text(
                  'ABANDONED HOUSE RESTORATION',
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
                  childAspectRatio: 2.8,
                ),
                itemCount: HouseCatalog.all.length,
                itemBuilder: (context, index) {
                  final def = HouseCatalog.all[index];
                  final lvl = state.houseLevel(def.id);
                  final isMax = lvl >= def.maxLevel;
                  final cost = GameEconomy.calculateHouseRoomCost(def, lvl);
                  final canBuy = !isMax && state.candy >= cost;

                  return CartoonCard(
                    color: lvl > 0
                        ? const Color(0xFF25304A)
                        : const Color(0xFF1E2235),
                    borderColor: lvl > 0 ? def.accentColor : Colors.black,
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: lvl > 0
                                ? def.accentColor
                                : const Color(0xFF39425E),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: Icon(
                            lvl > 0 ? Icons.meeting_room : Icons.lock_outline,
                            color: Colors.black,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${def.name} (LV $lvl/${def.maxLevel})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${def.description} (+${(def.candyBonusPerLevel * 100).round()}% Candy/lv)',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CartoonButton(
                          label: isMax
                              ? 'DONE'
                              : GameEconomy.formatNumber(cost),
                          compact: true,
                          color: canBuy
                              ? const Color(0xFFFFB300)
                              : const Color(0xFF546E7A),
                          onPressed: canBuy
                              ? () {
                                  if (controller.upgradeHouseRoom(def.id)) {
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
