enum StoryCategory {
  note,
  diary,
  audioLog,
  characterInfo,
  hiddenDiscovery,
}

class StoryEntryDefinition {
  const StoryEntryDefinition({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.unlockHint,
  });

  final String id;
  final String title;
  final StoryCategory category;
  final String content;
  final String unlockHint;
}

class StoryCatalog {
  const StoryCatalog._();

  static const List<StoryEntryDefinition> all = [
    StoryEntryDefinition(
      id: 'note_entrance',
      title: 'Torn Delivery Slip',
      category: StoryCategory.note,
      content:
          'Crate #09 delivered to the meadow house. Do not leave the painted toys unattended near lab power lines.',
      unlockHint: 'Build the Boarded Entrance (LV 1).',
    ),
    StoryEntryDefinition(
      id: 'diary_living',
      title: 'Caretaker Diary — Day 4',
      category: StoryCategory.diary,
      content:
          'The piñata was supposed to hold confetti. When it cracked open today, it only spilled humming copper wire.',
      unlockHint: 'Restore the Dusty Living Room (LV 1).',
    ),
    StoryEntryDefinition(
      id: 'note_kitchen',
      title: 'Sugar Formula #12',
      category: StoryCategory.note,
      content:
          'Candy production doubles when the containment shell vibrates at 440 Hz. Keep the mixers running.',
      unlockHint: 'Restore the Forgotten Kitchen (LV 1).',
    ),
    StoryEntryDefinition(
      id: 'audio_bedroom',
      title: 'Audio Log — Tape 03',
      category: StoryCategory.audioLog,
      content:
          '[STATIC] "...if you hear button eyes clicking in the dark, switch on the hall lantern immediately..."',
      unlockHint: 'Restore the Childhood Bedroom (LV 1).',
    ),
    StoryEntryDefinition(
      id: 'char_architect',
      title: 'Dossier: Dr. Vance',
      category: StoryCategory.characterInfo,
      content:
          'Lead Toymaker & Containment Architect. Believed cheerful exteriors could pacify unstable kinetic anomalies.',
      unlockHint: 'Restore the Sub-Level Basement (LV 1).',
    ),
    StoryEntryDefinition(
      id: 'hidden_attic',
      title: 'Blueprint: Broken Toy',
      category: StoryCategory.hiddenDiscovery,
      content:
          'Every rebirth recycles the shell, yet the Golden Hammers remember every fracture.',
      unlockHint: 'Restore the Sealed Attic (LV 1).',
    ),
    StoryEntryDefinition(
      id: 'hidden_mutation_5',
      title: 'Classified: Anomaly V',
      category: StoryCategory.hiddenDiscovery,
      content:
          'At Mutation Stage V, the meadow sky gives way to the true laboratory horizon.',
      unlockHint: 'Reach Mutation Stage V in the Mutation Lab.',
    ),
    StoryEntryDefinition(
      id: 'hidden_rebirth_1',
      title: 'The Golden Hammer Protocol',
      category: StoryCategory.hiddenDiscovery,
      content:
          'First Rebirth completed. Permanent schematics are now etched into the workshop.',
      unlockHint: 'Perform your first Rebirth.',
    ),
  ];

  static StoryEntryDefinition? byId(String id) {
    for (final entry in all) {
      if (entry.id == id) return entry;
    }
    return null;
  }
}
