import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../data/weapon_data.dart';

class WeaponSwingComponent extends PositionComponent {
  WeaponSwingComponent({required this.weapon})
      : super(size: Vector2(96, 96), anchor: Anchor.bottomLeft);

  WeaponId weapon;
  double _swingProgress = 1.0;
  double _swingDuration = 0.22;

  final Paint _outlinePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.5
    ..strokeJoin = StrokeJoin.round
    ..color = Colors.black;

  void setWeapon(WeaponId nextWeapon) {
    weapon = nextWeapon;
  }

  void triggerSwing(double duration) {
    _swingDuration = max(0.06, duration);
    _swingProgress = 0.0;
  }

  @override
  void update(double dt) {
    if (_swingProgress < 1.0) {
      _swingProgress = min(1.0, _swingProgress + dt / _swingDuration);
    }
    // Rests angled back; snaps forward to strike on tap.
    final swingCurve = _swingProgress < 1.0
        ? sin(_swingProgress * pi)
        : 0.0;
    angle = 0.45 - swingCurve * 1.45;
  }

  @override
  void render(Canvas canvas) {
    final def = WeaponCatalog.byId(weapon);
    final accent = def.accentColor;

    // Handle
    final handleRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(40, 38, 14, 54),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      handleRect,
      Paint()..color = const Color(0xFF6D4C41),
    );
    canvas.drawRRect(handleRect, _outlinePaint);

    switch (weapon) {
      case WeaponId.woodenBat:
      case WeaponId.metalBat:
        final batPath = Path()
          ..moveTo(41, 44)
          ..lineTo(35, 6)
          ..lineTo(59, 6)
          ..lineTo(53, 44)
          ..close();
        canvas.drawPath(batPath, Paint()..color = accent);
        canvas.drawPath(batPath, _outlinePaint);
      case WeaponId.heavyAxe:
        final blade = Path()
          ..moveTo(47, 12)
          ..lineTo(14, 4)
          ..lineTo(10, 38)
          ..lineTo(47, 30)
          ..close();
        canvas.drawPath(blade, Paint()..color = accent);
        canvas.drawPath(blade, _outlinePaint);
      case WeaponId.industrialHammer:
      case WeaponId.energyHammer:
        final head = RRect.fromRectAndRadius(
          const Rect.fromLTWH(16, 8, 62, 28),
          const Radius.circular(6),
        );
        canvas.drawRRect(head, Paint()..color = accent);
        canvas.drawRRect(head, _outlinePaint);
        if (weapon == WeaponId.energyHammer) {
          canvas.drawCircle(
            const Offset(47, 22),
            7,
            Paint()..color = Colors.white,
          );
        }
      case WeaponId.experimentalDisruptor:
        final core = Path()
          ..moveTo(47, 2)
          ..lineTo(74, 24)
          ..lineTo(47, 46)
          ..lineTo(20, 24)
          ..close();
        canvas.drawPath(core, Paint()..color = accent);
        canvas.drawPath(core, _outlinePaint);
        canvas.drawCircle(
          const Offset(47, 24),
          8,
          Paint()..color = const Color(0xFF00E5FF),
        );
    }
  }
}
