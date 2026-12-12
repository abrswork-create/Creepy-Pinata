import 'package:flutter/material.dart';

class MutationStageDefinition {
  const MutationStageDefinition({
    required this.stage,
    required this.name,
    required this.description,
    required this.requiredGameStage,
    required this.unlockCost,
    required this.hpMultiplier,
    required this.candyMultiplier,
    required this.auraColor,
    required this.skyTopColor,
    required this.skyBottomColor,
  });

  final int stage;
  final String name;
  final String description;
  final int requiredGameStage;
  final double unlockCost;
  final double hpMultiplier;
  final double candyMultiplier;
  final Color auraColor;
  final Color skyTopColor;
  final Color skyBottomColor;
}

class MutationCatalog {
  const MutationCatalog._();

  static const List<MutationStageDefinition> all = [
    MutationStageDefinition(
      stage: 1,
      name: 'Stage I: Painted Smile',
      description: 'Cheerful meadow facade with glossy paper-mache.',
      requiredGameStage: 1,
      unlockCost: 0,
      hpMultiplier: 1.0,
      candyMultiplier: 1.0,
      auraColor: Color(0xFFFF6B9D),
      skyTopColor: Color(0xFF00D2FF),
      skyBottomColor: Color(0xFFC8F7FF),
    ),
    MutationStageDefinition(
      stage: 2,
      name: 'Stage II: Loose Stitches',
      description: 'Button eyes twitch and seams glow faintly in twilight.',
      requiredGameStage: 4,
      unlockCost: 600,
      hpMultiplier: 1.25,
      candyMultiplier: 1.35,
      auraColor: Color(0xFF9B5DE5),
      skyTopColor: Color(0xFF0088CC),
      skyBottomColor: Color(0xFF7AD7F0),
    ),
    MutationStageDefinition(
      stage: 3,
      name: 'Stage III: Hollow Static',
      description: 'Porcelain cracks hum with eerie laboratory static.',
      requiredGameStage: 8,
      unlockCost: 4500,
      hpMultiplier: 1.60,
      candyMultiplier: 1.85,
      auraColor: Color(0xFF00E5FF),
      skyTopColor: Color(0xFF0D2B3E),
      skyBottomColor: Color(0xFF283548),
    ),
    MutationStageDefinition(
      stage: 4,
      name: 'Stage IV: Lab Resonance',
      description: 'Clockwork gears spin beneath neon containment arcs.',
      requiredGameStage: 12,
      unlockCost: 28000,
      hpMultiplier: 2.10,
      candyMultiplier: 2.60,
      auraColor: Color(0xFF76FF03),
      skyTopColor: Color(0xFF101829),
      skyBottomColor: Color(0xFF1B3B4B),
    ),
    MutationStageDefinition(
      stage: 5,
      name: 'Stage V: Toybox Anomaly',
      description: 'Full containment breach. Shadows swirl in electric violet.',
      requiredGameStage: 16,
      unlockCost: 140000,
      hpMultiplier: 2.80,
      candyMultiplier: 3.75,
      auraColor: Color(0xFFD500F9),
      skyTopColor: Color(0xFF160B2E),
      skyBottomColor: Color(0xFF2B124C),
    ),
  ];

  static MutationStageDefinition forStage(int stage) {
    final idx = (stage - 1).clamp(0, all.length - 1);
    return all[idx];
  }
}
