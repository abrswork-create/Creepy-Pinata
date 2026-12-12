import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/story_data.dart';
import '../../shared/cartoon_widgets.dart';
import '../gameplay/game_state.dart';

class StoryScreen extends ConsumerWidget {
  const StoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discovered = ref.watch(
      gameControllerProvider.select((s) => s.discoveredStories),
    );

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
                const Icon(Icons.menu_book_rounded, color: Color(0xFF00E5FF)),
                const SizedBox(width: 8),
                Text(
                  'STORY ARCHIVE (${discovered.length}/${StoryCatalog.all.length})',
                  style: const TextStyle(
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
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: StoryCatalog.all.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final entry = StoryCatalog.all[index];
                  final isUnlocked = discovered.contains(entry.id);

                  return CartoonCard(
                    color: isUnlocked
                        ? const Color(0xFF232942)
                        : const Color(0xFF1A1E30),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              isUnlocked ? entry.title : '??? (Locked)',
                              style: TextStyle(
                                color: isUnlocked
                                    ? const Color(0xFF00E5FF)
                                    : Colors.white54,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              entry.category.name.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFFFFD166),
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isUnlocked
                              ? entry.content
                              : 'Hint: ${entry.unlockHint}',
                          style: TextStyle(
                            color: isUnlocked ? Colors.white : Colors.white54,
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
