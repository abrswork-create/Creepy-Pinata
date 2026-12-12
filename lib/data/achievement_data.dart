class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardHammers,
  });

  final String id;
  final String title;
  final String description;
  final int rewardHammers;
}

class AchievementCatalog {
  const AchievementCatalog._();

  static const List<AchievementDefinition> all = [
    AchievementDefinition(
      id: 'first_crack',
      title: 'First Crack',
      description: 'Destroy your first target.',
      rewardHammers: 1,
    ),
    AchievementDefinition(
      id: 'hundred_taps',
      title: 'Relentless Swinger',
      description: 'Land 100 taps.',
      rewardHammers: 1,
    ),
    AchievementDefinition(
      id: 'stage_5',
      title: 'Meadow Wanderer',
      description: 'Reach Stage 5.',
      rewardHammers: 1,
    ),
    AchievementDefinition(
      id: 'stage_10',
      title: 'Lab Intruder',
      description: 'Reach Stage 10.',
      rewardHammers: 2,
    ),
    AchievementDefinition(
      id: 'automation_crew',
      title: 'Automated Mayhem',
      description: 'Own at least 3 different machines.',
      rewardHammers: 2,
    ),
    AchievementDefinition(
      id: 'first_rebirth',
      title: 'Broken & Reborn',
      description: 'Complete your first Rebirth.',
      rewardHammers: 2,
    ),
    AchievementDefinition(
      id: 'house_restorer',
      title: 'House Restorer',
      description: 'Unlock 3 rooms in the Abandoned House.',
      rewardHammers: 2,
    ),
    AchievementDefinition(
      id: 'story_collector',
      title: 'Archivist',
      description: 'Discover 4 story entries.',
      rewardHammers: 2,
    ),
  ];
}
