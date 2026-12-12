import 'package:flutter/material.dart';

enum HouseRoomId {
  entrance,
  livingRoom,
  kitchen,
  bedroom,
  basement,
  attic,
}

class HouseRoomDefinition {
  const HouseRoomDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.baseCost,
    required this.costGrowth,
    required this.maxLevel,
    required this.candyBonusPerLevel,
    required this.unlockStoryId,
    required this.accentColor,
  });

  final HouseRoomId id;
  final String name;
  final String description;
  final double baseCost;
  final double costGrowth;
  final int maxLevel;
  final double candyBonusPerLevel;
  final String unlockStoryId;
  final Color accentColor;
}

class HouseCatalog {
  const HouseCatalog._();

  static const List<HouseRoomDefinition> all = [
    HouseRoomDefinition(
      id: HouseRoomId.entrance,
      name: 'Boarded Entrance',
      description: 'Clear the porch planks and restore the foyer lantern.',
      baseCost: 250,
      costGrowth: 1.6,
      maxLevel: 5,
      candyBonusPerLevel: 0.08,
      unlockStoryId: 'note_entrance',
      accentColor: Color(0xFFFFB300),
    ),
    HouseRoomDefinition(
      id: HouseRoomId.livingRoom,
      name: 'Dusty Living Room',
      description: 'Moth-eaten armchairs surrounding a cracked toy chest.',
      baseCost: 1100,
      costGrowth: 1.65,
      maxLevel: 5,
      candyBonusPerLevel: 0.10,
      unlockStoryId: 'diary_living',
      accentColor: Color(0xFF00BBF9),
    ),
    HouseRoomDefinition(
      id: HouseRoomId.kitchen,
      name: 'Forgotten Kitchen',
      description: 'Sugar-stained counters where the first wrappers were made.',
      baseCost: 4200,
      costGrowth: 1.7,
      maxLevel: 5,
      candyBonusPerLevel: 0.12,
      unlockStoryId: 'note_kitchen',
      accentColor: Color(0xFF76FF03),
    ),
    HouseRoomDefinition(
      id: HouseRoomId.bedroom,
      name: 'Childhood Bedroom',
      description: 'Shelves of silent plushies watching the window.',
      baseCost: 16000,
      costGrowth: 1.75,
      maxLevel: 5,
      candyBonusPerLevel: 0.15,
      unlockStoryId: 'audio_bedroom',
      accentColor: Color(0xFFFF6B9D),
    ),
    HouseRoomDefinition(
      id: HouseRoomId.basement,
      name: 'Sub-Level Basement',
      description: 'Concrete stairs descending into humming lab generators.',
      baseCost: 60000,
      costGrowth: 1.8,
      maxLevel: 5,
      candyBonusPerLevel: 0.18,
      unlockStoryId: 'char_architect',
      accentColor: Color(0xFF00E5FF),
    ),
    HouseRoomDefinition(
      id: HouseRoomId.attic,
      name: 'Sealed Attic',
      description: 'The origin blueprint of Project: Broken Toy.',
      baseCost: 220000,
      costGrowth: 1.85,
      maxLevel: 5,
      candyBonusPerLevel: 0.22,
      unlockStoryId: 'hidden_attic',
      accentColor: Color(0xFFD500F9),
    ),
  ];

  static HouseRoomDefinition byId(HouseRoomId id) {
    return all.firstWhere((r) => r.id == id);
  }
}
