import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../data/target_stage_data.dart';

class PinataTargetComponent extends PositionComponent {
  PinataTargetComponent({required this.profile})
      : super(size: Vector2(160, 175), anchor: Anchor.center);

  TargetStageProfile profile;
  int creepinessLevel = 1; // 1..10
  Vector2 restPosition = Vector2.zero();

  double _idleTime = 0;
  double _hitTime = 0;
  double _offsetX = 0;
  double _velocityX = 0;

  static const double _ropeLength = 190;

  final Paint _outlinePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.5
    ..strokeJoin = StrokeJoin.round
    ..color = Colors.black;

  void setProfile(TargetStageProfile nextProfile, {int? creepiness}) {
    profile = nextProfile;
    creepinessLevel = (creepiness ?? nextProfile.level).clamp(1, 10);
  }

  void setRestPosition(Vector2 pos) {
    restPosition.setFrom(pos);
    position.setFrom(pos + Vector2(_offsetX, 0));
  }

  /// Pushes the target horizontally away from the tap side:
  /// tapping on the right (+1) pushes it left (-), and vice versa.
  void triggerHit({bool isCritical = false, double hitSide = 0}) {
    _hitTime = 0.16;
    final pushDirection = hitSide == 0 ? -1.0 : -hitSide.sign;
    final impulse = isCritical ? 460.0 : 300.0;
    _velocityX += pushDirection * impulse;
    scale.setValues(isCritical ? 1.16 : 1.09, isCritical ? 0.85 : 0.91);
  }

  void triggerDestroyPop() {
    _hitTime = 0.25;
    scale.setValues(1.26, 0.78);
  }

  @override
  void update(double dt) {
    _idleTime += dt;

    // Spring-damper horizontal pendulum so the face stays upright (angle = 0)
    // while moving left/right away from hits and swinging gently back.
    final springForce = -75.0 * _offsetX - 7.5 * _velocityX;
    _velocityX += springForce * dt;
    _offsetX = (_offsetX + _velocityX * dt).clamp(-110.0, 110.0);

    final idleSwayX = sin(_idleTime * 2.0) * 5.0;
    // Creepy idle tremble/shiver intensifies from level 7 to 10.
    final shiverAmp = creepinessLevel >= 7 ? (creepinessLevel - 6) * 0.75 : 0.0;
    final shiverX = shiverAmp > 0 ? sin(_idleTime * 37.0) * shiverAmp : 0.0;
    final totalX = _offsetX + idleSwayX + shiverX;

    // Slight arc lift as the target swings sideways on the fixed-length rope.
    final arcLiftY = _ropeLength -
        sqrt(max(0.0, _ropeLength * _ropeLength - totalX * totalX));

    position.setValues(restPosition.x + totalX, restPosition.y - arcLiftY);
    angle = 0;

    if (_hitTime > 0) {
      _hitTime = max(0, _hitTime - dt);
    }

    // Smoothly return squash-and-stretch to (1, 1).
    scale.x += (1.0 - scale.x) * min(1.0, dt * 14);
    scale.y += (1.0 - scale.y) * min(1.0, dt * 14);
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final lvl = creepinessLevel;

    // Top anchor is fixed in world space; convert to local coordinates.
    final localDeltaX = restPosition.x - position.x;
    final localDeltaY = restPosition.y - position.y;
    final fixedTop = Offset(cx + localDeltaX, 12 - _ropeLength + localDeltaY);
    final headTop = Offset(cx, 12);

    // Hanging rope pinned to the fixed top point.
    canvas.drawLine(
      fixedTop,
      headTop,
      Paint()
        ..color = const Color(0xFF6D4C41)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      fixedTop,
      headTop,
      Paint()
        ..color = Colors.black
        ..strokeWidth = 2,
    );
    canvas.drawCircle(headTop, 5.5, Paint()..color = const Color(0xFF4E342E));
    canvas.drawCircle(
      headTop,
      5.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = Colors.black,
    );

    // Pulsing eerie aura appears from Level 5+.
    if (lvl >= 5) {
      final flicker = lvl >= 8 ? (0.8 + 0.2 * sin(_idleTime * 19.0)) : 1.0;
      final pulse = (0.10 + (lvl - 4) * 0.03 + 0.06 * sin(_idleTime * 3.5)) *
          flicker;
      canvas.drawCircle(
        Offset(cx, cy + 8),
        74 + (lvl - 5) * 3.0,
        Paint()
          ..color = profile.eyeGlowColor.withValues(alpha: pulse.clamp(0.0, 0.45))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
      );
    }

    // Low-poly 2.5D toy body.
    final bodyPath = Path()
      ..moveTo(cx, 12)
      ..lineTo(cx + 58, 48)
      ..lineTo(cx + 46, 134)
      ..lineTo(cx, 162)
      ..lineTo(cx - 46, 134)
      ..lineTo(cx - 58, 48)
      ..close();

    // Ears become increasingly crooked at higher levels.
    final earSkew = lvl >= 5 ? (lvl - 4) * 1.4 : 0.0;
    final leftEar = Path()
      ..moveTo(cx - 44, 42)
      ..lineTo(cx - 66 - earSkew, 8 - earSkew * 0.6)
      ..lineTo(cx - 20, 22)
      ..close();
    final rightEar = Path()
      ..moveTo(cx + 44, 42)
      ..lineTo(cx + 66 - earSkew * 0.4, 8 + earSkew * 0.8)
      ..lineTo(cx + 20, 22)
      ..close();

    final isFlashing = _hitTime > 0.08;
    final baseColor = isFlashing ? Colors.white : profile.bodyColor;
    final stripeColor = isFlashing ? Colors.white : profile.stripeColor;

    final bodyPaint = Paint()..color = baseColor;
    canvas.drawPath(leftEar, bodyPaint);
    canvas.drawPath(leftEar, _outlinePaint);
    canvas.drawPath(rightEar, bodyPaint);
    canvas.drawPath(rightEar, _outlinePaint);

    canvas.drawPath(bodyPath, bodyPaint);

    canvas.save();
    canvas.clipPath(bodyPath);
    canvas.drawRect(
      Rect.fromLTWH(0, 82, size.x, 24),
      Paint()..color = stripeColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(cx, 0, size.x / 2, size.y),
      Paint()..color = Colors.black.withValues(alpha: lvl >= 6 ? 0.25 : 0.14),
    );

    // Level 3+: stitched patch on cheek.
    if (lvl >= 3) {
      final patch = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - 32, 96), width: 18, height: 14),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        patch,
        Paint()..color = const Color(0xFF2B2D42).withValues(alpha: 0.75),
      );
      canvas.drawRRect(
        patch,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = Colors.black,
      );
    }

    // Level 4+: progressive cracks (glowing from Level 8+).
    if (lvl >= 4) {
      final crackColor = lvl >= 8
          ? profile.eyeGlowColor.withValues(alpha: 0.85)
          : Colors.black.withValues(alpha: 0.82);
      final crackPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = lvl >= 8 ? 2.8 : 2.3
        ..strokeCap = StrokeCap.round
        ..color = crackColor;

      final crackPath = Path()
        ..moveTo(cx - 8, 16)
        ..lineTo(cx - 16, 32)
        ..lineTo(cx - 6, 42);
      if (lvl >= 6) {
        crackPath
          ..lineTo(cx - 14, 54)
          ..moveTo(cx + 34, 92)
          ..lineTo(cx + 20, 102)
          ..lineTo(cx + 28, 112);
      }
      if (lvl >= 8) {
        crackPath
          ..moveTo(cx + 12, 18)
          ..lineTo(cx + 22, 36)
          ..lineTo(cx + 10, 48)
          ..moveTo(cx - 36, 118)
          ..lineTo(cx - 22, 128);
      }
      canvas.drawPath(crackPath, crackPaint);
    }
    canvas.restore();

    canvas.drawPath(bodyPath, _outlinePaint);

    // Render one of 10 distinct faces!
    _renderFaceForLevel(canvas, cx, lvl);
  }

  void _renderFaceForLevel(Canvas canvas, double cx, int lvl) {
    final leftPos = Offset(cx - 21, 67);
    final rightPos = Offset(cx + 21, 67);
    final mouthPos = Offset(cx, 114);

    // Occasional friendly blink on Levels 2-3.
    final isBlinking = (lvl == 2 || lvl == 3) && (_idleTime % 3.6) > 3.45;

    switch (lvl) {
      case 1:
        // Level 1: Normal, kind, cheerful face.
        _drawCuteEye(canvas, leftPos, lookOffset: Offset.zero);
        _drawCuteEye(canvas, rightPos, lookOffset: Offset.zero);
        _drawCuteSmile(canvas, mouthPos, width: 17, depth: 13);
      case 2:
        // Level 2: Cheerful with friendly blink & slightly wider smile.
        _drawCuteEye(canvas, leftPos, blink: isBlinking);
        _drawCuteEye(canvas, rightPos, blink: isBlinking);
        _drawCuteSmile(canvas, mouthPos, width: 20, depth: 15);
      case 3:
        // Level 3: Uneasy darting glance + tight smile.
        final glance = Offset(sin(_idleTime * 1.8) * 3.0, 0);
        _drawCuteEye(canvas, leftPos, lookOffset: glance, blink: isBlinking, rosy: false);
        _drawCuteEye(canvas, rightPos, lookOffset: glance, blink: isBlinking, rosy: false);
        _drawCuteSmile(canvas, mouthPos, width: 22, depth: 9);
      case 4:
        // Level 4: One normal eye + one stitched brass button eye.
        _drawCuteEye(canvas, leftPos, rosy: false);
        _drawStitchedButtonEye(canvas, rightPos, stitchColor: const Color(0xFFFFD166));
        _drawCuteSmile(canvas, mouthPos, width: 24, depth: 15);
      case 5:
        // Level 5: Wide eerie stare + stitched button + stitched-across grin.
        _drawWideStareEye(canvas, leftPos);
        _drawStitchedButtonEye(canvas, rightPos, stitchColor: const Color(0xFFFF5252));
        _drawStitchedGrin(canvas, mouthPos);
      case 6:
        // Level 6: Hollow dark socket with glowing pinpoint + stitched button.
        _drawHollowTrackingEye(canvas, leftPos, twitchSpeed: 5.5);
        _drawStitchedButtonEye(canvas, rightPos, stitchColor: profile.eyeGlowColor);
        _drawStitchedGrin(canvas, mouthPos, openMouth: true);
      case 7:
        // Level 7: Hollow eye + glowing button + chattering jagged teeth.
        _drawHollowTrackingEye(canvas, leftPos, twitchSpeed: 7.5);
        _drawStitchedButtonEye(canvas, rightPos, stitchColor: profile.eyeGlowColor, glow: true);
        _drawCreepyChatteringGrin(canvas, mouthPos, chatterAmp: 2.2);
      case 8:
        // Level 8: Twin hollow glowing eyes + chattering grin.
        _drawHollowTrackingEye(canvas, leftPos, twitchSpeed: 9.0);
        _drawHollowTrackingEye(canvas, rightPos, twitchSpeed: 9.0, phase: 1.4);
        _drawCreepyChatteringGrin(canvas, mouthPos, chatterAmp: 3.2);
      case 9:
        // Level 9: Twin hollow eyes + THIRD stitched eye on forehead!
        _drawHollowTrackingEye(canvas, leftPos, twitchSpeed: 11.0);
        _drawHollowTrackingEye(canvas, rightPos, twitchSpeed: 11.0, phase: 2.1);
        _drawStitchedButtonEye(
          canvas,
          Offset(cx, 44),
          radius: 7.5,
          stitchColor: profile.eyeGlowColor,
          glow: true,
        );
        _drawCreepyChatteringGrin(canvas, mouthPos, chatterAmp: 4.0);
      default:
        // Level 10: Full abyssal nightmare — 3 glowing tracking eyes + intense chatter!
        _drawHollowTrackingEye(canvas, leftPos, twitchSpeed: 14.0);
        _drawHollowTrackingEye(canvas, rightPos, twitchSpeed: 14.0, phase: 1.7);
        _drawHollowTrackingEye(
          canvas,
          Offset(cx, 43),
          radius: 8.5,
          twitchSpeed: 16.0,
          phase: 3.1,
        );
        _drawCreepyChatteringGrin(canvas, mouthPos, chatterAmp: 5.0);
    }
  }

  void _drawCuteEye(
    Canvas canvas,
    Offset center, {
    Offset lookOffset = Offset.zero,
    bool blink = false,
    bool rosy = true,
  }) {
    if (blink) {
      canvas.drawLine(
        center + const Offset(-9, 0),
        center + const Offset(9, 0),
        Paint()
          ..color = Colors.black
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    canvas.drawCircle(center, 10, Paint()..color = const Color(0xFF1A1A2E));
    canvas.drawCircle(
      center,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..color = Colors.black,
    );
    canvas.drawCircle(
      center + const Offset(-3, -3) + lookOffset,
      3.2,
      Paint()..color = Colors.white,
    );
    if (rosy) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center + const Offset(0, 18),
          width: 14,
          height: 8,
        ),
        Paint()..color = const Color(0xFFFF4D6D).withValues(alpha: 0.45),
      );
    }
  }

  void _drawWideStareEye(Canvas canvas, Offset center) {
    canvas.drawCircle(center, 11.5, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      11.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.black,
    );
    final jitter = Offset(sin(_idleTime * 4.5) * 1.5, cos(_idleTime * 3.2) * 1.2);
    canvas.drawCircle(
      center + jitter,
      3.6,
      Paint()..color = Colors.black,
    );
  }

  void _drawHollowTrackingEye(
    Canvas canvas,
    Offset center, {
    double radius = 11.5,
    double twitchSpeed = 6.5,
    double phase = 0,
  }) {
    canvas.drawCircle(
      center,
      radius + 2.5,
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF0A0B12));
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.black,
    );

    final jitterX = sin(_idleTime * twitchSpeed + phase) * 2.4;
    final jitterY = cos(_idleTime * (twitchSpeed * 0.7) + phase) * 1.8;
    final pupilCenter = center + Offset(jitterX, jitterY);
    final glowColor = profile.eyeGlowColor;

    canvas.drawCircle(
      pupilCenter,
      5.4,
      Paint()
        ..color = glowColor.withValues(alpha: 0.48)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(pupilCenter, 3.4, Paint()..color = glowColor);
    canvas.drawCircle(pupilCenter, 1.3, Paint()..color = Colors.white);
  }

  void _drawStitchedButtonEye(
    Canvas canvas,
    Offset center, {
    double radius = 9.5,
    required Color stitchColor,
    bool glow = false,
  }) {
    if (glow) {
      canvas.drawCircle(
        center,
        radius + 5,
        Paint()
          ..color = stitchColor.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0xFF1D2233),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.black,
    );

    final r = radius * 0.48;
    final stitchPaint = Paint()
      ..color = stitchColor
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center + Offset(-r, -r), center + Offset(r, r), stitchPaint);
    canvas.drawLine(center + Offset(r, -r), center + Offset(-r, r), stitchPaint);
  }

  void _drawCuteSmile(
    Canvas canvas,
    Offset center, {
    required double width,
    required double depth,
  }) {
    final smile = Path()
      ..moveTo(center.dx - width, center.dy - 2)
      ..quadraticBezierTo(
        center.dx,
        center.dy + depth,
        center.dx + width,
        center.dy - 2,
      );
    canvas.drawPath(
      smile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = Colors.black,
    );
  }

  void _drawStitchedGrin(
    Canvas canvas,
    Offset center, {
    bool openMouth = false,
  }) {
    if (openMouth) {
      final cavity = Path()
        ..moveTo(center.dx - 26, center.dy - 2)
        ..quadraticBezierTo(center.dx, center.dy + 18, center.dx + 26, center.dy - 4)
        ..quadraticBezierTo(center.dx, center.dy + 4, center.dx - 26, center.dy - 2)
        ..close();
      canvas.drawPath(cavity, Paint()..color = const Color(0xFF0A0B12));
    }

    final smile = Path()
      ..moveTo(center.dx - 26, center.dy - 2)
      ..quadraticBezierTo(center.dx, center.dy + 18, center.dx + 26, center.dy - 4);
    canvas.drawPath(
      smile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = Colors.black,
    );
    for (var i = -18; i <= 18; i += 9) {
      canvas.drawLine(
        Offset(center.dx + i, center.dy - 1),
        Offset(center.dx + i, center.dy + 11),
        Paint()
          ..strokeWidth = 2.3
          ..color = Colors.black,
      );
    }
  }

  void _drawCreepyChatteringGrin(
    Canvas canvas,
    Offset center, {
    double chatterAmp = 3.0,
  }) {
    final chatter = sin(_idleTime * 18.0).abs() * chatterAmp;
    final mouthPath = Path()
      ..moveTo(center.dx - 31, center.dy - 4)
      ..quadraticBezierTo(
        center.dx,
        center.dy + 22 + chatter,
        center.dx + 32,
        center.dy - 8,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy + 4,
        center.dx - 31,
        center.dy - 4,
      )
      ..close();

    canvas.drawPath(mouthPath, Paint()..color = const Color(0xFF0A0B12));
    canvas.drawPath(
      mouthPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.black,
    );

    final toothPaint = Paint()..color = const Color(0xFFE8EEF2);
    for (var i = -20; i <= 20; i += 10) {
      final toothRect = Rect.fromCenter(
        center: Offset(
          center.dx + i,
          center.dy + 3 + chatter * 0.35 - (i.abs() * 0.12),
        ),
        width: 5,
        height: 7,
      );
      canvas.drawRect(toothRect, toothPaint);
      canvas.drawRect(
        toothRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = Colors.black,
      );
    }
  }
}
