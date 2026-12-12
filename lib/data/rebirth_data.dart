enum PermanentUpgradeId {
  eternalStrength,
  goldenCandy,
  clockworkMastery,
  startingBoost,
  mutationResonance,
}

class PermanentUpgradeDefinition {
  const PermanentUpgradeDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.baseHammerCost,
    required this.costStep,
    required this.bonusPerLevel,
    required this.maxLevel,
  });

  final PermanentUpgradeId id;
  final String name;
  final String description;
  final int baseHammerCost;
  final int costStep;
  final double bonusPerLevel;
  final int maxLevel;
}

class RebirthCatalog {
  const RebirthCatalog._();

  static const int minStageForRebirth = 10;

  static const List<PermanentUpgradeDefinition> permanentUpgrades = [
    PermanentUpgradeDefinition(
      id: PermanentUpgradeId.eternalStrength,
      name: 'Eternal Strength',
      description: '+35% all tap & weapon damage permanently per level.',
      baseHammerCost: 1,
      costStep: 1,
      bonusPerLevel: 0.35,
      maxLevel: 20,
    ),
    PermanentUpgradeDefinition(
      id: PermanentUpgradeId.goldenCandy,
      name: 'Golden Candy',
      description: '+30% all candy drops permanently per level.',
      baseHammerCost: 1,
      costStep: 1,
      bonusPerLevel: 0.30,
      maxLevel: 20,
    ),
    PermanentUpgradeDefinition(
      id: PermanentUpgradeId.clockworkMastery,
      name: 'Clockwork Mastery',
      description: '+40% all machine damage permanently per level.',
      baseHammerCost: 2,
      costStep: 1,
      bonusPerLevel: 0.40,
      maxLevel: 15,
    ),
    PermanentUpgradeDefinition(
      id: PermanentUpgradeId.startingBoost,
      name: 'Head Start',
      description: 'Start each rebirth with +250 Candy per level.',
      baseHammerCost: 2,
      costStep: 2,
      bonusPerLevel: 250,
      maxLevel: 10,
    ),
    PermanentUpgradeDefinition(
      id: PermanentUpgradeId.mutationResonance,
      name: 'Mutation Resonance',
      description: '+20% Mutation candy bonus per level.',
      baseHammerCost: 3,
      costStep: 2,
      bonusPerLevel: 0.20,
      maxLevel: 10,
    ),
  ];

  static PermanentUpgradeDefinition byId(PermanentUpgradeId id) {
    return permanentUpgrades.firstWhere((u) => u.id == id);
  }

  static int calculateHammersEarned(int highestStage) {
    if (highestStage < minStageForRebirth) return 0;
    return 1 + ((highestStage - minStageForRebirth) ~/ 2);
  }

  static int calculateCost(PermanentUpgradeDefinition def, int currentLevel) {
    return def.baseHammerCost + currentLevel * def.costStep;
  }
}
