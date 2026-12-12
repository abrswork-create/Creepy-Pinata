import 'dart:math';

import '../data/automation_data.dart';
import '../data/house_data.dart';
import '../data/mutation_data.dart';
import '../data/upgrade_data.dart';
import '../data/weapon_data.dart';

class DamageResult {
  const DamageResult({
    required this.damage,
    required this.isCritical,
    required this.comboMultiplier,
    required this.candyEarned,
  });

  final double damage;
  final bool isCritical;
  final double comboMultiplier;
  final double candyEarned;
}

class GameEconomy {
  const GameEconomy._();

  static double calculateWeaponDamage(WeaponDefinition def, int level) {
    final effectiveLevel = max(1, level);
    return def.baseDamage + (effectiveLevel - 1) * def.damagePerLevel;
  }

  static double calculateWeaponActionCost({
    required WeaponDefinition def,
    required bool isUnlocked,
    required int currentLevel,
  }) {
    if (!isUnlocked) {
      return def.basePrice;
    }
    return (def.upgradeBaseCost * pow(def.costGrowth, max(0, currentLevel - 1)))
        .roundToDouble();
  }

  static double calculateMachinePrice(MachineDefinition def, int currentLevel) {
    if (currentLevel <= 0) {
      return def.basePrice;
    }
    return (def.basePrice * 0.75 * pow(def.upgradeCostGrowth, currentLevel))
        .roundToDouble();
  }

  static double calculateMachineDamage({
    required MachineDefinition def,
    required int level,
    required int machineDamageUpgradeLevel,
    int clockworkMasteryLevel = 0,
  }) {
    if (level <= 0) return 0;
    final raw = def.baseDamage + (level - 1) * def.damagePerLevel;
    final upgradeMult = 1.0 + machineDamageUpgradeLevel * 0.18;
    final permMult = 1.0 + clockworkMasteryLevel * 0.40;
    return raw * upgradeMult * permMult;
  }

  static double calculateMachineInterval({
    required MachineDefinition def,
    required int machineSpeedUpgradeLevel,
  }) {
    final reduction = min(0.60, machineSpeedUpgradeLevel * 0.05);
    return max(0.35, def.attackIntervalSeconds * (1.0 - reduction));
  }

  static double calculateUpgradeCost(UpgradeDefinition def, int currentLevel) {
    return (def.baseCost * pow(def.costGrowth, currentLevel)).roundToDouble();
  }

  static double calculateAttackCooldown({
    required WeaponDefinition def,
    required int attackSpeedLevel,
  }) {
    final reduction = min(0.65, attackSpeedLevel * 0.05);
    return max(0.06, def.swingDuration * (1.0 - reduction));
  }

  static double calculateCritChance(int critChanceLevel) {
    return min(0.65, 0.05 + critChanceLevel * 0.02);
  }

  static double calculateCritMultiplier(int critDamageLevel) {
    return 2.0 + critDamageLevel * 0.25;
  }

  static double calculateCandyMultiplier(
    int candyMultiplierLevel, {
    int goldenCandyLevel = 0,
    int mutationStage = 1,
    int mutationResonanceLevel = 0,
    Map<HouseRoomId, int> houseLevels = const {},
    bool doubleCandyActive = false,
  }) {
    final base = 1.0 + candyMultiplierLevel * 0.12;
    final perm = 1.0 + goldenCandyLevel * 0.30;
    final mut = MutationCatalog.forStage(mutationStage).candyMultiplier *
        (1.0 + mutationResonanceLevel * 0.20);
    var houseBonus = 0.0;
    for (final def in HouseCatalog.all) {
      houseBonus += (houseLevels[def.id] ?? 0) * def.candyBonusPerLevel;
    }
    final adMult = doubleCandyActive ? 2.0 : 1.0;
    return base * perm * mut * (1.0 + houseBonus) * adMult;
  }

  static double calculateComboMultiplier(int comboCount) {
    // Smoothly scales up to 2.5x at 50+ combo hits.
    final bonus = min(1.5, comboCount * 0.03);
    return 1.0 + bonus;
  }

  static double calculateTargetMaxHp(int stage, {int mutationStage = 1}) {
    final mutHp = MutationCatalog.forStage(mutationStage).hpMultiplier;
    final double baseHp;
    if (stage <= 4) {
      // Easy welcoming early levels (Stages 1-4): 60, 110, 190, 320
      const earlyHp = [60.0, 110.0, 190.0, 320.0];
      baseHp = earlyHp[max(0, stage - 1)];
    } else {
      // Steep difficulty wall starting at Stage 5 and scaling hard each level.
      baseHp = 1200 * pow(2.45, stage - 5).toDouble();
    }
    return (baseHp * mutHp).roundToDouble();
  }

  static double calculateHouseRoomCost(HouseRoomDefinition def, int currentLvl) {
    return (def.baseCost * pow(def.costGrowth, currentLvl)).roundToDouble();
  }

  static double calculateOfflineReward({
    required double totalDps,
    required int offlineSeconds,
    required int offlineUpgradeLevel,
    required double candyMultiplier,
  }) {
    if (totalDps <= 0 || offlineSeconds < 30) return 0;
    const maxOfflineSeconds = 8 * 3600; // 8 hours cap
    final clampedSeconds = min(offlineSeconds, maxOfflineSeconds);
    final efficiency = 0.25 + offlineUpgradeLevel * 0.10;
    return max(
      0,
      (totalDps * clampedSeconds * 0.20 * efficiency * candyMultiplier)
          .roundToDouble(),
    );
  }

  static double calculateStageClearBonus(int stage, double candyMultiplier) {
    return (35 * pow(1.42, max(0, stage - 1)) * candyMultiplier)
        .roundToDouble();
  }

  static DamageResult calculateTapDamage({
    required WeaponDefinition weapon,
    required int weaponLevel,
    required Map<UpgradeId, int> upgrades,
    required int comboCount,
    required Random random,
    int eternalStrengthLevel = 0,
    int goldenCandyLevel = 0,
    int mutationStage = 1,
    int mutationResonanceLevel = 0,
    Map<HouseRoomId, int> houseLevels = const {},
    bool doubleCandyActive = false,
  }) {
    final weaponDmg = calculateWeaponDamage(weapon, weaponLevel);
    final dmgUpgradeLvl = upgrades[UpgradeId.playerDamage] ?? 0;
    final critChanceLvl = upgrades[UpgradeId.criticalChance] ?? 0;
    final critDmgLvl = upgrades[UpgradeId.criticalDamage] ?? 0;
    final candyLvl = upgrades[UpgradeId.candyMultiplier] ?? 0;

    final playerDmgMult =
        (1.0 + dmgUpgradeLvl * 0.15) * (1.0 + eternalStrengthLevel * 0.35);
    final comboMult = calculateComboMultiplier(comboCount);
    final isCrit = random.nextDouble() < calculateCritChance(critChanceLvl);
    final critMult = isCrit ? calculateCritMultiplier(critDmgLvl) : 1.0;

    final totalDamage =
        (weaponDmg * playerDmgMult * comboMult * critMult).roundToDouble();
    final candyMult = calculateCandyMultiplier(
      candyLvl,
      goldenCandyLevel: goldenCandyLevel,
      mutationStage: mutationStage,
      mutationResonanceLevel: mutationResonanceLevel,
      houseLevels: houseLevels,
      doubleCandyActive: doubleCandyActive,
    );
    final candyEarned =
        max(1.0, (totalDamage * 0.22 * candyMult).roundToDouble());

    return DamageResult(
      damage: totalDamage,
      isCritical: isCrit,
      comboMultiplier: comboMult,
      candyEarned: candyEarned,
    );
  }

  static String formatNumber(double value) {
    if (value < 1000) {
      return value.toStringAsFixed(0);
    }
    const suffixes = ['K', 'M', 'B', 'T', 'Qa', 'Qi'];
    var v = value;
    var suffixIndex = -1;
    while (v >= 1000 && suffixIndex < suffixes.length - 1) {
      v /= 1000;
      suffixIndex++;
    }
    final formatted = v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    return '$formatted${suffixes[suffixIndex]}';
  }
}
