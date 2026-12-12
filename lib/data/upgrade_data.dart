enum UpgradeId {
  playerDamage,
  attackSpeed,
  criticalChance,
  criticalDamage,
  candyMultiplier,
  machineDamage,
  machineSpeed,
  offlineIncome,
}

class UpgradeDefinition {
  const UpgradeDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.baseCost,
    required this.costGrowth,
    required this.bonusPerLevel,
    required this.unitLabel,
    this.maxLevel,
  });

  final UpgradeId id;
  final String name;
  final String description;
  final double baseCost;
  final double costGrowth;
  final double bonusPerLevel;
  final String unitLabel;
  final int? maxLevel;
}

class UpgradeCatalog {
  const UpgradeCatalog._();

  static const List<UpgradeDefinition> all = [
    UpgradeDefinition(
      id: UpgradeId.playerDamage,
      name: 'Player Damage',
      description: 'Increases base tap damage by +15% per level.',
      baseCost: 30,
      costGrowth: 1.32,
      bonusPerLevel: 0.15,
      unitLabel: '% DMG',
    ),
    UpgradeDefinition(
      id: UpgradeId.attackSpeed,
      name: 'Attack Speed',
      description: 'Reduces swing cooldown by 5% per level.',
      baseCost: 55,
      costGrowth: 1.38,
      bonusPerLevel: 0.05,
      unitLabel: '% SPD',
      maxLevel: 15,
    ),
    UpgradeDefinition(
      id: UpgradeId.criticalChance,
      name: 'Critical Chance',
      description: 'Adds +2% chance to land a critical hit.',
      baseCost: 75,
      costGrowth: 1.42,
      bonusPerLevel: 0.02,
      unitLabel: '% CRIT',
      maxLevel: 25,
    ),
    UpgradeDefinition(
      id: UpgradeId.criticalDamage,
      name: 'Critical Damage',
      description: 'Increases critical hit multiplier by +25% per level.',
      baseCost: 90,
      costGrowth: 1.36,
      bonusPerLevel: 0.25,
      unitLabel: '% CDMG',
    ),
    UpgradeDefinition(
      id: UpgradeId.candyMultiplier,
      name: 'Candy Multiplier',
      description: 'Increases all candy drops by +12% per level.',
      baseCost: 45,
      costGrowth: 1.34,
      bonusPerLevel: 0.12,
      unitLabel: '% CANDY',
    ),
    UpgradeDefinition(
      id: UpgradeId.machineDamage,
      name: 'Machine Damage',
      description: 'Boosts all autonomous machine damage by +18% per level.',
      baseCost: 120,
      costGrowth: 1.36,
      bonusPerLevel: 0.18,
      unitLabel: '% M-DMG',
    ),
    UpgradeDefinition(
      id: UpgradeId.machineSpeed,
      name: 'Machine Speed',
      description: 'Machines fire 5% faster per level.',
      baseCost: 160,
      costGrowth: 1.40,
      bonusPerLevel: 0.05,
      unitLabel: '% M-SPD',
      maxLevel: 12,
    ),
    UpgradeDefinition(
      id: UpgradeId.offlineIncome,
      name: 'Offline Income',
      description: 'Boosts offline machine efficiency by +10% per level.',
      baseCost: 200,
      costGrowth: 1.45,
      bonusPerLevel: 0.10,
      unitLabel: '% OFFLINE',
      maxLevel: 10,
    ),
  ];

  static UpgradeDefinition byId(UpgradeId id) {
    return all.firstWhere((u) => u.id == id);
  }
}
