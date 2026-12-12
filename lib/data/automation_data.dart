import 'package:flutter/material.dart';

enum MachineId {
  flyingDrone,
  laserTurret,
  mechanicalArm,
  energyTrap,
  miniRobot,
}

class MachineDefinition {
  const MachineDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.baseDamage,
    required this.attackIntervalSeconds,
    required this.upgradeCostGrowth,
    required this.damagePerLevel,
    required this.unlockStage,
    required this.accentColor,
  });

  final MachineId id;
  final String name;
  final String description;
  final double basePrice;
  final double baseDamage;
  final double attackIntervalSeconds;
  final double upgradeCostGrowth;
  final double damagePerLevel;
  final int unlockStage;
  final Color accentColor;
}

class MachineCatalog {
  const MachineCatalog._();

  static const List<MachineDefinition> all = [
    MachineDefinition(
      id: MachineId.flyingDrone,
      name: 'Flying Attack Drone',
      description: 'Hovers overhead and fires rapid kinetic darts.',
      basePrice: 150,
      baseDamage: 14,
      attackIntervalSeconds: 1.4,
      upgradeCostGrowth: 1.38,
      damagePerLevel: 8,
      unlockStage: 1,
      accentColor: Color(0xFF29B6F6),
    ),
    MachineDefinition(
      id: MachineId.laserTurret,
      name: 'Laser Turret',
      description: 'Tripod lab emitter that zaps targets with focused beams.',
      basePrice: 820,
      baseDamage: 48,
      attackIntervalSeconds: 1.8,
      upgradeCostGrowth: 1.40,
      damagePerLevel: 26,
      unlockStage: 3,
      accentColor: Color(0xFFFF1744),
    ),
    MachineDefinition(
      id: MachineId.mechanicalArm,
      name: 'Mechanical Arm',
      description: 'Hydraulic crusher claw that slams the target.',
      basePrice: 3600,
      baseDamage: 165,
      attackIntervalSeconds: 2.2,
      upgradeCostGrowth: 1.42,
      damagePerLevel: 85,
      unlockStage: 5,
      accentColor: Color(0xFFFF9100),
    ),
    MachineDefinition(
      id: MachineId.energyTrap,
      name: 'Energy Trap',
      description: 'Floor-mounted containment coil that shocks continuously.',
      basePrice: 16000,
      baseDamage: 520,
      attackIntervalSeconds: 1.6,
      upgradeCostGrowth: 1.44,
      damagePerLevel: 260,
      unlockStage: 8,
      accentColor: Color(0xFF00E676),
    ),
    MachineDefinition(
      id: MachineId.miniRobot,
      name: 'Mini Attack Robot',
      description: 'Relentless lab bot armed with twin plasma hammers.',
      basePrice: 72000,
      baseDamage: 1850,
      attackIntervalSeconds: 1.2,
      upgradeCostGrowth: 1.46,
      damagePerLevel: 900,
      unlockStage: 11,
      accentColor: Color(0xFFE040FB),
    ),
  ];

  static MachineDefinition byId(MachineId id) {
    return all.firstWhere((m) => m.id == id);
  }
}
