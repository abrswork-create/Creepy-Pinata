import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/audio_service.dart';
import '../../data/weapon_data.dart';
import '../../economy/game_economy.dart';
import '../../shared/cartoon_widgets.dart';
import '../gameplay/game_state.dart';

class WeaponShopSheet extends ConsumerWidget {
  const WeaponShopSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final audio = ref.read(audioServiceProvider);

    return _ShopDialogFrame(
      title: 'WEAPON ARMORY',
      subtitle: 'Candy: ${GameEconomy.formatNumber(state.candy)}',
      accentColor: const Color(0xFFFF6B9D),
      child: ListView.separated(
        itemCount: WeaponCatalog.all.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final def = WeaponCatalog.all[index];
          final isUnlocked = state.unlockedWeapons.contains(def.id);
          final isEquipped = state.equippedWeapon == def.id;
          final level = state.weaponLevel(def.id);
          final stageMet = state.highestStage >= def.unlockStage;
          final cost = GameEconomy.calculateWeaponActionCost(
            def: def,
            isUnlocked: isUnlocked,
            currentLevel: level,
          );
          final canAfford = stageMet && state.candy >= cost;
          final currentDmg = GameEconomy.calculateWeaponDamage(
            def,
            isUnlocked ? level : 1,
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
                    Icons.hardware_rounded,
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
                          if (isUnlocked)
                            Text(
                              'LV $level',
                              style: const TextStyle(
                                color: Color(0xFFFFD166),
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        stageMet
                            ? '${def.description} • DMG: ${GameEconomy.formatNumber(currentDmg)}'
                            : 'Unlocks at Stage ${def.unlockStage}',
                        style: TextStyle(
                          color: stageMet ? Colors.white70 : Colors.amberAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (isUnlocked) ...[
                  CartoonButton(
                    label: isEquipped ? 'EQUIPPED' : 'EQUIP',
                    compact: true,
                    color: isEquipped
                        ? const Color(0xFF00E5FF)
                        : const Color(0xFF90A4AE),
                    onPressed:
                        isEquipped ? null : () => controller.equipWeapon(def.id),
                  ),
                  const SizedBox(width: 8),
                ],
                CartoonButton(
                  label: !stageMet
                      ? 'LOCKED'
                      : isUnlocked
                          ? 'UPG ${GameEconomy.formatNumber(cost)}'
                          : 'BUY ${GameEconomy.formatNumber(cost)}',
                  compact: true,
                  color: canAfford
                      ? const Color(0xFF76FF03)
                      : const Color(0xFF546E7A),
                  onPressed: canAfford
                      ? () {
                          if (controller.buyOrUpgradeWeapon(def.id)) {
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
    );
  }
}

class _ShopDialogFrame extends StatelessWidget {
  const _ShopDialogFrame({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Color accentColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
                    color: accentColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const Spacer(),
                Text(
                  subtitle,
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
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
