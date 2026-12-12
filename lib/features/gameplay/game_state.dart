import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/achievement_data.dart';
import '../../data/automation_data.dart';
import '../../data/house_data.dart';
import '../../data/mutation_data.dart';
import '../../data/rebirth_data.dart';
import '../../data/save_service.dart';
import '../../data/upgrade_data.dart';
import '../../data/weapon_data.dart';
import '../../economy/game_economy.dart';

enum AppScreen {
  splash,
  mainMenu,
  gameplay,
}

final saveServiceProvider = Provider<SaveService>((ref) {
  return SaveService();
});

class GameState {
  const GameState({
    required this.screen,
    required this.candy,
    required this.goldenHammers,
    required this.currentStage,
    required this.highestStage,
    required this.targetHp,
    required this.targetMaxHp,
    required this.equippedWeapon,
    required this.unlockedWeapons,
    required this.weaponLevels,
    required this.machineLevels,
    required this.upgradeLevels,
    required this.mutationStage,
    required this.rebirthCount,
    required this.permanentUpgrades,
    required this.houseLevels,
    required this.discoveredStories,
    required this.unlockedAchievements,
    required this.comboCount,
    required this.comboTimerSeconds,
    required this.doubleCandySeconds,
    required this.pendingOfflineCandy,
    required this.pendingOfflineSeconds,
    required this.soundEnabled,
    required this.totalTaps,
    required this.totalTargetsDestroyed,
    required this.totalDamageDealt,
  });

  factory GameState.initial({AppScreen screen = AppScreen.mainMenu}) {
    final firstHp = GameEconomy.calculateTargetMaxHp(1);
    return GameState(
      screen: screen,
      candy: 0,
      goldenHammers: 0,
      currentStage: 1,
      highestStage: 1,
      targetHp: firstHp,
      targetMaxHp: firstHp,
      equippedWeapon: WeaponId.woodenBat,
      unlockedWeapons: {WeaponId.woodenBat},
      weaponLevels: {WeaponId.woodenBat: 1},
      machineLevels: const {},
      upgradeLevels: const {},
      mutationStage: 1,
      rebirthCount: 0,
      permanentUpgrades: const {},
      houseLevels: const {},
      discoveredStories: const {},
      unlockedAchievements: const {},
      comboCount: 0,
      comboTimerSeconds: 0,
      doubleCandySeconds: 0,
      pendingOfflineCandy: 0,
      pendingOfflineSeconds: 0,
      soundEnabled: true,
      totalTaps: 0,
      totalTargetsDestroyed: 0,
      totalDamageDealt: 0,
    );
  }

  final AppScreen screen;
  final double candy;
  final int goldenHammers;
  final int currentStage;
  final int highestStage;
  final double targetHp;
  final double targetMaxHp;
  final WeaponId equippedWeapon;
  final Set<WeaponId> unlockedWeapons;
  final Map<WeaponId, int> weaponLevels;
  final Map<MachineId, int> machineLevels;
  final Map<UpgradeId, int> upgradeLevels;
  final int mutationStage;
  final int rebirthCount;
  final Map<PermanentUpgradeId, int> permanentUpgrades;
  final Map<HouseRoomId, int> houseLevels;
  final Set<String> discoveredStories;
  final Set<String> unlockedAchievements;
  final int comboCount;
  final double comboTimerSeconds;
  final double doubleCandySeconds;
  final double pendingOfflineCandy;
  final int pendingOfflineSeconds;
  final bool soundEnabled;
  final int totalTaps;
  final int totalTargetsDestroyed;
  final double totalDamageDealt;

  int weaponLevel(WeaponId id) => weaponLevels[id] ?? 0;
  int machineLevel(MachineId id) => machineLevels[id] ?? 0;
  int upgradeLevel(UpgradeId id) => upgradeLevels[id] ?? 0;
  int permanentUpgradeLevel(PermanentUpgradeId id) =>
      permanentUpgrades[id] ?? 0;
  int houseLevel(HouseRoomId id) => houseLevels[id] ?? 0;
  bool get isDoubleCandyActive => doubleCandySeconds > 0;

  double get currentTapBaseDamage {
    final def = WeaponCatalog.byId(equippedWeapon);
    final lvl = max(1, weaponLevel(equippedWeapon));
    final raw = GameEconomy.calculateWeaponDamage(def, lvl);
    final permMult =
        1.0 + permanentUpgradeLevel(PermanentUpgradeId.eternalStrength) * 0.35;
    return raw * (1.0 + upgradeLevel(UpgradeId.playerDamage) * 0.15) * permMult;
  }

  double get totalCandyMultiplier {
    return GameEconomy.calculateCandyMultiplier(
      upgradeLevel(UpgradeId.candyMultiplier),
      goldenCandyLevel: permanentUpgradeLevel(PermanentUpgradeId.goldenCandy),
      mutationStage: mutationStage,
      mutationResonanceLevel:
          permanentUpgradeLevel(PermanentUpgradeId.mutationResonance),
      houseLevels: houseLevels,
      doubleCandyActive: isDoubleCandyActive,
    );
  }

  double get totalDps {
    var dps = 0.0;
    final dmgLvl = upgradeLevel(UpgradeId.machineDamage);
    final spdLvl = upgradeLevel(UpgradeId.machineSpeed);
    final permLvl =
        permanentUpgradeLevel(PermanentUpgradeId.clockworkMastery);
    for (final def in MachineCatalog.all) {
      final lvl = machineLevel(def.id);
      if (lvl <= 0) continue;
      final dmg = GameEconomy.calculateMachineDamage(
        def: def,
        level: lvl,
        machineDamageUpgradeLevel: dmgLvl,
        clockworkMasteryLevel: permLvl,
      );
      final interval = GameEconomy.calculateMachineInterval(
        def: def,
        machineSpeedUpgradeLevel: spdLvl,
      );
      dps += dmg / interval;
    }
    return dps;
  }

  Map<String, dynamic> toSaveMap() {
    return {
      'candy': candy,
      'goldenHammers': goldenHammers,
      'currentStage': currentStage,
      'highestStage': highestStage,
      'targetHp': targetHp,
      'targetMaxHp': targetMaxHp,
      'equippedWeapon': equippedWeapon.name,
      'unlockedWeapons': unlockedWeapons.map((w) => w.name).toList(),
      'weaponLevels': {
        for (final e in weaponLevels.entries) e.key.name: e.value,
      },
      'machineLevels': {
        for (final e in machineLevels.entries) e.key.name: e.value,
      },
      'upgradeLevels': {
        for (final e in upgradeLevels.entries) e.key.name: e.value,
      },
      'mutationStage': mutationStage,
      'rebirthCount': rebirthCount,
      'permanentUpgrades': {
        for (final e in permanentUpgrades.entries) e.key.name: e.value,
      },
      'houseLevels': {
        for (final e in houseLevels.entries) e.key.name: e.value,
      },
      'discoveredStories': discoveredStories.toList(),
      'unlockedAchievements': unlockedAchievements.toList(),
      'soundEnabled': soundEnabled,
      'totalTaps': totalTaps,
      'totalTargetsDestroyed': totalTargetsDestroyed,
      'totalDamageDealt': totalDamageDealt,
    };
  }

  static GameState fromSaveMap(
    Map<String, dynamic> map, {
    AppScreen screen = AppScreen.mainMenu,
  }) {
    final stage = (map['currentStage'] as num?)?.toInt() ?? 1;
    final mutStage = (map['mutationStage'] as num?)?.toInt() ?? 1;
    final maxHp = (map['targetMaxHp'] as num?)?.toDouble() ??
        GameEconomy.calculateTargetMaxHp(stage, mutationStage: mutStage);
    final hp = (map['targetHp'] as num?)?.toDouble() ?? maxHp;

    final equippedName = map['equippedWeapon'] as String?;
    final equipped = WeaponId.values.firstWhere(
      (w) => w.name == equippedName,
      orElse: () => WeaponId.woodenBat,
    );

    final unlocked = <WeaponId>{WeaponId.woodenBat};
    final rawUnlocked = map['unlockedWeapons'];
    if (rawUnlocked is List) {
      for (final item in rawUnlocked) {
        for (final w in WeaponId.values) {
          if (w.name == item) unlocked.add(w);
        }
      }
    }

    final weaponLvls = <WeaponId, int>{WeaponId.woodenBat: 1};
    final rawWeaponLvls = map['weaponLevels'];
    if (rawWeaponLvls is Map) {
      for (final e in rawWeaponLvls.entries) {
        for (final w in WeaponId.values) {
          if (w.name == e.key) {
            weaponLvls[w] = (e.value as num).toInt();
          }
        }
      }
    }

    final machineLvls = <MachineId, int>{};
    final rawMachineLvls = map['machineLevels'];
    if (rawMachineLvls is Map) {
      for (final e in rawMachineLvls.entries) {
        for (final m in MachineId.values) {
          if (m.name == e.key) {
            machineLvls[m] = (e.value as num).toInt();
          }
        }
      }
    }

    final upgradeLvls = <UpgradeId, int>{};
    final rawUpgradeLvls = map['upgradeLevels'];
    if (rawUpgradeLvls is Map) {
      for (final e in rawUpgradeLvls.entries) {
        for (final u in UpgradeId.values) {
          if (u.name == e.key) {
            upgradeLvls[u] = (e.value as num).toInt();
          }
        }
      }
    }

    final permUpgrades = <PermanentUpgradeId, int>{};
    final rawPerm = map['permanentUpgrades'];
    if (rawPerm is Map) {
      for (final e in rawPerm.entries) {
        for (final p in PermanentUpgradeId.values) {
          if (p.name == e.key) {
            permUpgrades[p] = (e.value as num).toInt();
          }
        }
      }
    }

    final houseLvls = <HouseRoomId, int>{};
    final rawHouse = map['houseLevels'];
    if (rawHouse is Map) {
      for (final e in rawHouse.entries) {
        for (final h in HouseRoomId.values) {
          if (h.name == e.key) {
            houseLvls[h] = (e.value as num).toInt();
          }
        }
      }
    }

    final stories = <String>{};
    if (map['discoveredStories'] is List) {
      stories.addAll((map['discoveredStories'] as List).map((e) => '$e'));
    }

    final achievements = <String>{};
    if (map['unlockedAchievements'] is List) {
      achievements
          .addAll((map['unlockedAchievements'] as List).map((e) => '$e'));
    }

    return GameState(
      screen: screen,
      candy: (map['candy'] as num?)?.toDouble() ?? 0,
      goldenHammers: (map['goldenHammers'] as num?)?.toInt() ?? 0,
      currentStage: stage,
      highestStage: max(stage, (map['highestStage'] as num?)?.toInt() ?? 1),
      targetHp: hp.clamp(1, maxHp),
      targetMaxHp: maxHp,
      equippedWeapon: equipped,
      unlockedWeapons: unlocked,
      weaponLevels: weaponLvls,
      machineLevels: machineLvls,
      upgradeLevels: upgradeLvls,
      mutationStage: mutStage.clamp(1, 5),
      rebirthCount: (map['rebirthCount'] as num?)?.toInt() ?? 0,
      permanentUpgrades: permUpgrades,
      houseLevels: houseLvls,
      discoveredStories: stories,
      unlockedAchievements: achievements,
      comboCount: 0,
      comboTimerSeconds: 0,
      doubleCandySeconds: 0,
      pendingOfflineCandy: 0,
      pendingOfflineSeconds: 0,
      soundEnabled: (map['soundEnabled'] as bool?) ?? true,
      totalTaps: (map['totalTaps'] as num?)?.toInt() ?? 0,
      totalTargetsDestroyed:
          (map['totalTargetsDestroyed'] as num?)?.toInt() ?? 0,
      totalDamageDealt: (map['totalDamageDealt'] as num?)?.toDouble() ?? 0,
    );
  }

  GameState copyWith({
    AppScreen? screen,
    double? candy,
    int? goldenHammers,
    int? currentStage,
    int? highestStage,
    double? targetHp,
    double? targetMaxHp,
    WeaponId? equippedWeapon,
    Set<WeaponId>? unlockedWeapons,
    Map<WeaponId, int>? weaponLevels,
    Map<MachineId, int>? machineLevels,
    Map<UpgradeId, int>? upgradeLevels,
    int? mutationStage,
    int? rebirthCount,
    Map<PermanentUpgradeId, int>? permanentUpgrades,
    Map<HouseRoomId, int>? houseLevels,
    Set<String>? discoveredStories,
    Set<String>? unlockedAchievements,
    int? comboCount,
    double? comboTimerSeconds,
    double? doubleCandySeconds,
    double? pendingOfflineCandy,
    int? pendingOfflineSeconds,
    bool? soundEnabled,
    int? totalTaps,
    int? totalTargetsDestroyed,
    double? totalDamageDealt,
  }) {
    return GameState(
      screen: screen ?? this.screen,
      candy: candy ?? this.candy,
      goldenHammers: goldenHammers ?? this.goldenHammers,
      currentStage: currentStage ?? this.currentStage,
      highestStage: highestStage ?? this.highestStage,
      targetHp: targetHp ?? this.targetHp,
      targetMaxHp: targetMaxHp ?? this.targetMaxHp,
      equippedWeapon: equippedWeapon ?? this.equippedWeapon,
      unlockedWeapons: unlockedWeapons ?? this.unlockedWeapons,
      weaponLevels: weaponLevels ?? this.weaponLevels,
      machineLevels: machineLevels ?? this.machineLevels,
      upgradeLevels: upgradeLevels ?? this.upgradeLevels,
      mutationStage: mutationStage ?? this.mutationStage,
      rebirthCount: rebirthCount ?? this.rebirthCount,
      permanentUpgrades: permanentUpgrades ?? this.permanentUpgrades,
      houseLevels: houseLevels ?? this.houseLevels,
      discoveredStories: discoveredStories ?? this.discoveredStories,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      comboCount: comboCount ?? this.comboCount,
      comboTimerSeconds: comboTimerSeconds ?? this.comboTimerSeconds,
      doubleCandySeconds: doubleCandySeconds ?? this.doubleCandySeconds,
      pendingOfflineCandy: pendingOfflineCandy ?? this.pendingOfflineCandy,
      pendingOfflineSeconds:
          pendingOfflineSeconds ?? this.pendingOfflineSeconds,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      totalTaps: totalTaps ?? this.totalTaps,
      totalTargetsDestroyed:
          totalTargetsDestroyed ?? this.totalTargetsDestroyed,
      totalDamageDealt: totalDamageDealt ?? this.totalDamageDealt,
    );
  }
}

class HitOutcome {
  const HitOutcome({
    required this.damage,
    required this.isCritical,
    required this.candyEarned,
    required this.targetDestroyed,
    required this.stageClearedBonus,
  });

  final double damage;
  final bool isCritical;
  final double candyEarned;
  final bool targetDestroyed;
  final double stageClearedBonus;
}

class GameController extends Notifier<GameState> {
  final Random _random = Random();

  @override
  GameState build() => GameState.initial(screen: AppScreen.splash);

  Future<void> initializePersistence() async {
    final saveService = ref.read(saveServiceProvider);
    await saveService.init();
    final loadedMap = saveService.loadRawState();
    if (loadedMap != null) {
      var loaded = GameState.fromSaveMap(loadedMap, screen: AppScreen.splash);
      final lastMs = (loadedMap['lastSavedMs'] as num?)?.toInt();
      if (lastMs != null) {
        final elapsedSec =
            ((DateTime.now().millisecondsSinceEpoch - lastMs) ~/ 1000)
                .clamp(0, 8 * 3600);
        final offlineCandy = GameEconomy.calculateOfflineReward(
          totalDps: loaded.totalDps,
          offlineSeconds: elapsedSec,
          offlineUpgradeLevel: loaded.upgradeLevel(UpgradeId.offlineIncome),
          candyMultiplier: loaded.totalCandyMultiplier,
        );
        if (offlineCandy > 0) {
          loaded = loaded.copyWith(
            pendingOfflineCandy: offlineCandy,
            pendingOfflineSeconds: elapsedSec,
          );
        }
      }
      state = loaded;
    }
  }

  Future<void> saveNow() async {
    await ref.read(saveServiceProvider).saveRawState(state.toSaveMap());
  }

  void finishSplash() {
    state = state.copyWith(screen: AppScreen.mainMenu);
  }

  void enterGameplay() {
    state = state.copyWith(screen: AppScreen.gameplay);
  }

  void returnToMainMenu() {
    saveNow();
    state = state.copyWith(screen: AppScreen.mainMenu);
  }

  void toggleSound() {
    state = state.copyWith(soundEnabled: !state.soundEnabled);
    saveNow();
  }

  void tickTimers(double dt) {
    var nextCombo = state.comboCount;
    var nextComboTimer = state.comboTimerSeconds;
    var nextDouble = state.doubleCandySeconds;
    var changed = false;

    if (nextComboTimer > 0) {
      nextComboTimer = max(0, nextComboTimer - dt);
      if (nextComboTimer == 0) nextCombo = 0;
      changed = true;
    }
    if (nextDouble > 0) {
      nextDouble = max(0, nextDouble - dt);
      changed = true;
    }

    if (changed) {
      state = state.copyWith(
        comboCount: nextCombo,
        comboTimerSeconds: nextComboTimer,
        doubleCandySeconds: nextDouble,
      );
    }
  }

  HitOutcome applyTapHit() {
    final nextCombo = state.comboCount + 1;
    final weaponDef = WeaponCatalog.byId(state.equippedWeapon);
    final weaponLvl = max(1, state.weaponLevel(state.equippedWeapon));

    final result = GameEconomy.calculateTapDamage(
      weapon: weaponDef,
      weaponLevel: weaponLvl,
      upgrades: state.upgradeLevels,
      comboCount: nextCombo,
      random: _random,
      eternalStrengthLevel:
          state.permanentUpgradeLevel(PermanentUpgradeId.eternalStrength),
      goldenCandyLevel:
          state.permanentUpgradeLevel(PermanentUpgradeId.goldenCandy),
      mutationStage: state.mutationStage,
      mutationResonanceLevel:
          state.permanentUpgradeLevel(PermanentUpgradeId.mutationResonance),
      houseLevels: state.houseLevels,
      doubleCandyActive: state.isDoubleCandyActive,
    );

    return _applyDamage(
      damage: result.damage,
      isCritical: result.isCritical,
      candyEarned: result.candyEarned,
      isPlayerTap: true,
      nextCombo: nextCombo,
    );
  }

  HitOutcome applyMachineHit(MachineId machineId) {
    final lvl = state.machineLevel(machineId);
    if (lvl <= 0) {
      return const HitOutcome(
        damage: 0,
        isCritical: false,
        candyEarned: 0,
        targetDestroyed: false,
        stageClearedBonus: 0,
      );
    }
    final def = MachineCatalog.byId(machineId);
    final dmg = GameEconomy.calculateMachineDamage(
      def: def,
      level: lvl,
      machineDamageUpgradeLevel: state.upgradeLevel(UpgradeId.machineDamage),
      clockworkMasteryLevel:
          state.permanentUpgradeLevel(PermanentUpgradeId.clockworkMastery),
    ).roundToDouble();
    final candyEarned =
        max(1.0, (dmg * 0.20 * state.totalCandyMultiplier).roundToDouble());

    return _applyDamage(
      damage: dmg,
      isCritical: false,
      candyEarned: candyEarned,
      isPlayerTap: false,
      nextCombo: state.comboCount,
    );
  }

  HitOutcome _applyDamage({
    required double damage,
    required bool isCritical,
    required double candyEarned,
    required bool isPlayerTap,
    required int nextCombo,
  }) {
    var nextHp = state.targetHp - damage;
    var nextStage = state.currentStage;
    var nextHighest = state.highestStage;
    var nextMaxHp = state.targetMaxHp;
    var bonus = 0.0;
    var destroyed = false;

    if (nextHp <= 0) {
      destroyed = true;
      bonus = GameEconomy.calculateStageClearBonus(
        state.currentStage,
        state.totalCandyMultiplier,
      );
      nextStage = state.currentStage + 1;
      nextHighest = max(state.highestStage, nextStage);
      nextMaxHp = GameEconomy.calculateTargetMaxHp(
        nextStage,
        mutationStage: state.mutationStage,
      );
      nextHp = nextMaxHp;
    }

    state = state.copyWith(
      candy: state.candy + candyEarned + bonus,
      currentStage: nextStage,
      highestStage: nextHighest,
      targetHp: nextHp,
      targetMaxHp: nextMaxHp,
      comboCount: nextCombo,
      comboTimerSeconds: isPlayerTap ? 2.2 : state.comboTimerSeconds,
      totalTaps: state.totalTaps + (isPlayerTap ? 1 : 0),
      totalTargetsDestroyed:
          state.totalTargetsDestroyed + (destroyed ? 1 : 0),
      totalDamageDealt: state.totalDamageDealt + damage,
    );

    _evaluateAchievements();
    if (destroyed) saveNow();

    return HitOutcome(
      damage: damage,
      isCritical: isCritical,
      candyEarned: candyEarned,
      targetDestroyed: destroyed,
      stageClearedBonus: bonus,
    );
  }

  bool buyOrUpgradeWeapon(WeaponId id) {
    final def = WeaponCatalog.byId(id);
    if (state.highestStage < def.unlockStage) return false;

    final isUnlocked = state.unlockedWeapons.contains(id);
    final currentLvl = state.weaponLevel(id);
    final cost = GameEconomy.calculateWeaponActionCost(
      def: def,
      isUnlocked: isUnlocked,
      currentLevel: currentLvl,
    );

    if (state.candy < cost) return false;

    final nextUnlocked = Set<WeaponId>.from(state.unlockedWeapons)..add(id);
    final nextLevels = Map<WeaponId, int>.from(state.weaponLevels);
    nextLevels[id] = isUnlocked ? currentLvl + 1 : 1;

    state = state.copyWith(
      candy: state.candy - cost,
      unlockedWeapons: nextUnlocked,
      weaponLevels: nextLevels,
      equippedWeapon: isUnlocked ? state.equippedWeapon : id,
    );
    saveNow();
    return true;
  }

  void equipWeapon(WeaponId id) {
    if (!state.unlockedWeapons.contains(id)) return;
    state = state.copyWith(equippedWeapon: id);
    saveNow();
  }

  bool buyOrUpgradeMachine(MachineId id) {
    final def = MachineCatalog.byId(id);
    if (state.highestStage < def.unlockStage) return false;

    final currentLvl = state.machineLevel(id);
    final cost = GameEconomy.calculateMachinePrice(def, currentLvl);
    if (state.candy < cost) return false;

    final nextLevels = Map<MachineId, int>.from(state.machineLevels);
    nextLevels[id] = currentLvl + 1;

    state = state.copyWith(
      candy: state.candy - cost,
      machineLevels: nextLevels,
    );
    _evaluateAchievements();
    saveNow();
    return true;
  }

  bool buyUpgrade(UpgradeId id) {
    final def = UpgradeCatalog.byId(id);
    final currentLvl = state.upgradeLevel(id);
    if (def.maxLevel != null && currentLvl >= def.maxLevel!) return false;

    final cost = GameEconomy.calculateUpgradeCost(def, currentLvl);
    if (state.candy < cost) return false;

    final nextLevels = Map<UpgradeId, int>.from(state.upgradeLevels);
    nextLevels[id] = currentLvl + 1;

    state = state.copyWith(
      candy: state.candy - cost,
      upgradeLevels: nextLevels,
    );
    saveNow();
    return true;
  }

  bool advanceMutation() {
    if (state.mutationStage >= 5) return false;
    final nextDef = MutationCatalog.forStage(state.mutationStage + 1);
    if (state.highestStage < nextDef.requiredGameStage) return false;
    if (state.candy < nextDef.unlockCost) return false;

    final nextMaxHp = GameEconomy.calculateTargetMaxHp(
      state.currentStage,
      mutationStage: nextDef.stage,
    );
    final stories = Set<String>.from(state.discoveredStories);
    if (nextDef.stage == 5) {
      stories.add('hidden_mutation_5');
    }

    state = state.copyWith(
      candy: state.candy - nextDef.unlockCost,
      mutationStage: nextDef.stage,
      targetMaxHp: nextMaxHp,
      targetHp: min(state.targetHp, nextMaxHp),
      discoveredStories: stories,
    );
    _evaluateAchievements();
    saveNow();
    return true;
  }

  bool performRebirth() {
    final earned = RebirthCatalog.calculateHammersEarned(state.highestStage);
    if (earned <= 0) return false;

    final startCandy =
        state.permanentUpgradeLevel(PermanentUpgradeId.startingBoost) * 250.0;
    final firstHp = GameEconomy.calculateTargetMaxHp(1, mutationStage: 1);
    final stories = Set<String>.from(state.discoveredStories)
      ..add('hidden_rebirth_1');

    state = state.copyWith(
      candy: startCandy,
      goldenHammers: state.goldenHammers + earned,
      currentStage: 1,
      highestStage: 1,
      targetHp: firstHp,
      targetMaxHp: firstHp,
      equippedWeapon: WeaponId.woodenBat,
      unlockedWeapons: {WeaponId.woodenBat},
      weaponLevels: {WeaponId.woodenBat: 1},
      machineLevels: const {},
      upgradeLevels: const {},
      mutationStage: 1,
      rebirthCount: state.rebirthCount + 1,
      discoveredStories: stories,
      comboCount: 0,
      comboTimerSeconds: 0,
    );
    _evaluateAchievements();
    saveNow();
    return true;
  }

  bool buyPermanentUpgrade(PermanentUpgradeId id) {
    final def = RebirthCatalog.byId(id);
    final lvl = state.permanentUpgradeLevel(id);
    if (lvl >= def.maxLevel) return false;
    final cost = RebirthCatalog.calculateCost(def, lvl);
    if (state.goldenHammers < cost) return false;

    final next = Map<PermanentUpgradeId, int>.from(state.permanentUpgrades);
    next[id] = lvl + 1;
    state = state.copyWith(
      goldenHammers: state.goldenHammers - cost,
      permanentUpgrades: next,
    );
    saveNow();
    return true;
  }

  bool upgradeHouseRoom(HouseRoomId id) {
    final def = HouseCatalog.byId(id);
    final lvl = state.houseLevel(id);
    if (lvl >= def.maxLevel) return false;
    final cost = GameEconomy.calculateHouseRoomCost(def, lvl);
    if (state.candy < cost) return false;

    final nextHouse = Map<HouseRoomId, int>.from(state.houseLevels);
    nextHouse[id] = lvl + 1;
    final nextStories = Set<String>.from(state.discoveredStories)
      ..add(def.unlockStoryId);

    state = state.copyWith(
      candy: state.candy - cost,
      houseLevels: nextHouse,
      discoveredStories: nextStories,
    );
    _evaluateAchievements();
    saveNow();
    return true;
  }

  void activateDoubleCandyBoost() {
    state = state.copyWith(doubleCandySeconds: 120);
  }

  void grantAdBonusCurrency() {
    final bonus =
        max(150.0, GameEconomy.calculateStageClearBonus(state.currentStage, 1) * 3);
    state = state.copyWith(candy: state.candy + bonus);
    saveNow();
  }

  void claimOfflineReward({required bool doubled}) {
    if (state.pendingOfflineCandy <= 0) return;
    final reward =
        doubled ? state.pendingOfflineCandy * 2 : state.pendingOfflineCandy;
    state = state.copyWith(
      candy: state.candy + reward,
      pendingOfflineCandy: 0,
      pendingOfflineSeconds: 0,
    );
    saveNow();
  }

  Future<void> resetAllProgress() async {
    await ref.read(saveServiceProvider).clearSave();
    state = GameState.initial(screen: AppScreen.mainMenu);
  }

  void _evaluateAchievements() {
    final unlocked = Set<String>.from(state.unlockedAchievements);
    var bonusHammers = 0;

    void check(String id, bool condition) {
      if (condition && !unlocked.contains(id)) {
        unlocked.add(id);
        final def = AchievementCatalog.all.firstWhere((a) => a.id == id);
        bonusHammers += def.rewardHammers;
      }
    }

    check('first_crack', state.totalTargetsDestroyed >= 1);
    check('hundred_taps', state.totalTaps >= 100);
    check('stage_5', state.highestStage >= 5);
    check('stage_10', state.highestStage >= 10);
    check(
      'automation_crew',
      state.machineLevels.values.where((v) => v > 0).length >= 3,
    );
    check('first_rebirth', state.rebirthCount >= 1);
    check(
      'house_restorer',
      state.houseLevels.values.where((v) => v > 0).length >= 3,
    );
    check('story_collector', state.discoveredStories.length >= 4);

    if (bonusHammers > 0 || unlocked.length != state.unlockedAchievements.length) {
      state = state.copyWith(
        unlockedAchievements: unlocked,
        goldenHammers: state.goldenHammers + bonusHammers,
      );
    }
  }
}

final gameControllerProvider =
    NotifierProvider<GameController, GameState>(GameController.new);
