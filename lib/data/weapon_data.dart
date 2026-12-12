import 'package:flutter/material.dart';

enum WeaponId {
  woodenBat,
  metalBat,
  heavyAxe,
  industrialHammer,
  energyHammer,
  experimentalDisruptor,
}

class WeaponDefinition {
  const WeaponDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.baseDamage,
    required this.upgradeBaseCost,
    required this.costGrowth,
    required this.damagePerLevel,
    required this.unlockStage,
    required this.accentColor,
    required this.swingDuration,
  });

  final WeaponId id;
  final String name;
  final String description;
  final double basePrice;
  final double baseDamage;
  final double upgradeBaseCost;
  final double costGrowth;
  final double damagePerLevel;
  final int unlockStage;
  final Color accentColor;
  final double swingDuration;
}

class WeaponCatalog {
  const WeaponCatalog._();

  static const List<WeaponDefinition> all = [
    WeaponDefinition(
      id: WeaponId.woodenBat,
      name: 'Wooden Bat',
      description: 'Splintered backyard slugger. Reliable for first cracks.',
      basePrice: 0,
      baseDamage: 12,
      upgradeBaseCost: 25,
      costGrowth: 1.35,
      damagePerLevel: 5,
      unlockStage: 1,
      accentColor: Color(0xFFD9822B),
      swingDuration: 0.22,
    ),
    WeaponDefinition(
      id: WeaponId.metalBat,
      name: 'Metal Bat',
      description: 'Hollow aluminum clang that rattles stitched seams.',
      basePrice: 180,
      baseDamage: 38,
      upgradeBaseCost: 95,
      costGrowth: 1.38,
      damagePerLevel: 14,
      unlockStage: 2,
      accentColor: Color(0xFF90A4AE),
      swingDuration: 0.20,
    ),
    WeaponDefinition(
      id: WeaponId.heavyAxe,
      name: 'Heavy Axe',
      description: 'Broad-bladed cleaver built to split thick stuffing.',
      basePrice: 950,
      baseDamage: 115,
      upgradeBaseCost: 420,
      costGrowth: 1.40,
      damagePerLevel: 40,
      unlockStage: 4,
      accentColor: Color(0xFFE53935),
      swingDuration: 0.26,
    ),
    WeaponDefinition(
      id: WeaponId.industrialHammer,
      name: 'Industrial Hammer',
      description: 'Steel demolition maul with seismic shockwaves.',
      basePrice: 4800,
      baseDamage: 340,
      upgradeBaseCost: 1900,
      costGrowth: 1.42,
      damagePerLevel: 115,
      unlockStage: 7,
      accentColor: Color(0xFFFFB300),
      swingDuration: 0.28,
    ),
    WeaponDefinition(
      id: WeaponId.energyHammer,
      name: 'Energy Hammer',
      description: 'Arc-charged mallet pulsing with cyan lab plasma.',
      basePrice: 24000,
      baseDamage: 1050,
      upgradeBaseCost: 8500,
      costGrowth: 1.45,
      damagePerLevel: 350,
      unlockStage: 10,
      accentColor: Color(0xFF00E5FF),
      swingDuration: 0.22,
    ),
    WeaponDefinition(
      id: WeaponId.experimentalDisruptor,
      name: 'Experimental Disruptor',
      description: 'Unstable prototype that fractures reality around toys.',
      basePrice: 135000,
      baseDamage: 3400,
      upgradeBaseCost: 45000,
      costGrowth: 1.48,
      damagePerLevel: 1100,
      unlockStage: 14,
      accentColor: Color(0xFFD500F9),
      swingDuration: 0.18,
    ),
  ];

  static WeaponDefinition byId(WeaponId id) {
    return all.firstWhere((w) => w.id == id);
  }
}
