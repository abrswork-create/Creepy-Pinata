import 'package:flutter/material.dart';

class TargetStageProfile {
  const TargetStageProfile({
    required this.level,
    required this.name,
    required this.subtitle,
    required this.bodyColor,
    required this.stripeColor,
    required this.eyeGlowColor,
    required this.isCreepyLab,
  });

  final int level;
  final String name;
  final String subtitle;
  final Color bodyColor;
  final Color stripeColor;
  final Color eyeGlowColor;
  final bool isCreepyLab;
}

class TargetStageCatalog {
  const TargetStageCatalog._();

  static const List<TargetStageProfile> _profiles = [
    TargetStageProfile(
      level: 1,
      name: 'Sunny Piñata',
      subtitle: 'A cheerful, kind paper toy in a bright meadow.',
      bodyColor: Color(0xFFFF6B9D),
      stripeColor: Color(0xFFFFD166),
      eyeGlowColor: Color(0xFF1A1A2E),
      isCreepyLab: false,
    ),
    TargetStageProfile(
      level: 2,
      name: 'Breezy Buddy',
      subtitle: 'Still friendly, though its smile lingers a second too long.',
      bodyColor: Color(0xFFFF85A1),
      stripeColor: Color(0xFF06D6A0),
      eyeGlowColor: Color(0xFF1A1A2E),
      isCreepyLab: false,
    ),
    TargetStageProfile(
      level: 3,
      name: 'Patched Plush',
      subtitle: 'Clouds gather as a stitched patch appears.',
      bodyColor: Color(0xFFB388EB),
      stripeColor: Color(0xFF8093F1),
      eyeGlowColor: Color(0xFFFFD166),
      isCreepyLab: false,
    ),
    TargetStageProfile(
      level: 4,
      name: 'Button-Eye Doll',
      subtitle: 'One eye is now a cold brass button.',
      bodyColor: Color(0xFF9B5DE5),
      stripeColor: Color(0xFF00BBF9),
      eyeGlowColor: Color(0xFFFF5252),
      isCreepyLab: false,
    ),
    TargetStageProfile(
      level: 5,
      name: 'Dusk Jester',
      subtitle: 'The meadow darkens. Its grin stretches wider.',
      bodyColor: Color(0xFFE0E6ED),
      stripeColor: Color(0xFFEF476F),
      eyeGlowColor: Color(0xFFFF1744),
      isCreepyLab: true,
    ),
    TargetStageProfile(
      level: 6,
      name: 'Hollow Toy',
      subtitle: 'Something tiny glows inside the empty socket.',
      bodyColor: Color(0xFF7B8CDE),
      stripeColor: Color(0xFF3A0CA3),
      eyeGlowColor: Color(0xFF00E5FF),
      isCreepyLab: true,
    ),
    TargetStageProfile(
      level: 7,
      name: 'Midnight Marionette',
      subtitle: 'Jagged teeth chatter softly in the fog.',
      bodyColor: Color(0xFF5E548E),
      stripeColor: Color(0xFFE0B1CB),
      eyeGlowColor: Color(0xFFFFEA00),
      isCreepyLab: true,
    ),
    TargetStageProfile(
      level: 8,
      name: 'Storm Specimen',
      subtitle: 'Lightning reveals the fractures beneath the paint.',
      bodyColor: Color(0xFF4A4E69),
      stripeColor: Color(0xFF9A8C98),
      eyeGlowColor: Color(0xFF76FF03),
      isCreepyLab: true,
    ),
    TargetStageProfile(
      level: 9,
      name: 'Breach Anomaly',
      subtitle: 'A third stitched eye opens across its forehead.',
      bodyColor: Color(0xFF3C096C),
      stripeColor: Color(0xFFF72585),
      eyeGlowColor: Color(0xFF00F5D4),
      isCreepyLab: true,
    ),
    TargetStageProfile(
      level: 10,
      name: 'Abyssal Broken Toy',
      subtitle: 'Pure nightmare. The toybox has taken over.',
      bodyColor: Color(0xFF1A0B2E),
      stripeColor: Color(0xFFFF0054),
      eyeGlowColor: Color(0xFFFF0054),
      isCreepyLab: true,
    ),
  ];

  static TargetStageProfile forStage(int stage) {
    final index = (stage - 1).clamp(0, _profiles.length - 1);
    return _profiles[index];
  }
}
