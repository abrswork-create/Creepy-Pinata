import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/achievement_data.dart';
import '../../economy/game_economy.dart';
import '../../shared/cartoon_widgets.dart';
import '../gameplay/game_state.dart';

class StatsAchievementsScreen extends ConsumerWidget {
  const StatsAchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);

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
                const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD166)),
                const SizedBox(width: 8),
                const Text(
                  'STATISTICS & ACHIEVEMENTS',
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
            const SizedBox(height: 10),
            CartoonCard(
              color: const Color(0xFF232942),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Wrap(
                spacing: 18,
                runSpacing: 4,
                children: [
                  _StatPill('Total Taps', '${state.totalTaps}'),
                  _StatPill('Targets Broken', '${state.totalTargetsDestroyed}'),
                  _StatPill(
                    'Total Damage',
                    GameEconomy.formatNumber(state.totalDamageDealt),
                  ),
                  _StatPill('Highest Stage', '${state.highestStage}'),
                  _StatPill('Rebirths', '${state.rebirthCount}'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                itemCount: AchievementCatalog.all.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final def = AchievementCatalog.all[index];
                  final unlocked = state.unlockedAchievements.contains(def.id);
                  return CartoonCard(
                    color: unlocked
                        ? const Color(0xFF243B32)
                        : const Color(0xFF1D2234),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          unlocked
                              ? Icons.check_circle_rounded
                              : Icons.lock_outline_rounded,
                          color: unlocked
                              ? const Color(0xFF76FF03)
                              : Colors.white38,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                def.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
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
                        Text(
                          '+${def.rewardHammers} Hammer',
                          style: TextStyle(
                            color: unlocked
                                ? const Color(0xFF76FF03)
                                : const Color(0xFFFFD166),
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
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

class _StatPill extends StatelessWidget {
  const _StatPill(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $value',
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 12,
      ),
    );
  }
}
