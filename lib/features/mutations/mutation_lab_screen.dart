import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/audio_service.dart';
import '../../data/mutation_data.dart';
import '../../economy/game_economy.dart';
import '../../shared/cartoon_widgets.dart';
import '../gameplay/game_state.dart';

class MutationLabScreen extends ConsumerWidget {
  const MutationLabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final audio = ref.read(audioServiceProvider);

    final nextStage = state.mutationStage < 5
        ? MutationCatalog.forStage(state.mutationStage + 1)
        : null;
    final canMutate = nextStage != null &&
        state.highestStage >= nextStage.requiredGameStage &&
        state.candy >= nextStage.unlockCost;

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
                const Icon(Icons.biotech_rounded, color: Color(0xFFD500F9)),
                const SizedBox(width: 8),
                const Text(
                  'MUTATION LABORATORY',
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
              child: ListView.separated(
                itemCount: MutationCatalog.all.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final def = MutationCatalog.all[index];
                  final isUnlocked = state.mutationStage >= def.stage;
                  final isCurrent = state.mutationStage == def.stage;
                  final isNext = state.mutationStage + 1 == def.stage;

                  return CartoonCard(
                    color: isCurrent
                        ? const Color(0xFF2E1E47)
                        : const Color(0xFF232942),
                    borderColor: isCurrent ? def.auraColor : Colors.black,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: def.auraColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 2.5),
                          ),
                          child: Center(
                            child: Text(
                              '${def.stage}',
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                def.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${def.description} • HP x${def.hpMultiplier} • Candy x${def.candyMultiplier}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (isCurrent)
                          const Text(
                            'ACTIVE',
                            style: TextStyle(
                              color: Color(0xFF76FF03),
                              fontWeight: FontWeight.w900,
                            ),
                          )
                        else if (isUnlocked)
                          const Icon(Icons.check_circle, color: Colors.white54)
                        else if (isNext)
                          CartoonButton(
                            label: state.highestStage < def.requiredGameStage
                                ? 'STAGE ${def.requiredGameStage}'
                                : 'MUTATE ${GameEconomy.formatNumber(def.unlockCost)}',
                            compact: true,
                            color: canMutate
                                ? const Color(0xFFD500F9)
                                : const Color(0xFF546E7A),
                            textColor: Colors.white,
                            onPressed: canMutate
                                ? () {
                                    if (controller.advanceMutation()) {
                                      audio.playSfx(AudioService.targetBreak);
                                    }
                                  }
                                : null,
                          )
                        else
                          Text(
                            'STAGE ${def.requiredGameStage}',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontWeight: FontWeight.w700,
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
