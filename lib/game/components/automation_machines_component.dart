import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../data/automation_data.dart';
import '../../economy/game_economy.dart';

class AutomationMachinesComponent extends PositionComponent {
  AutomationMachinesComponent({
    required this.onMachineAttack,
    required this.targetOffset,
  });

  final void Function(MachineId id, Vector2 worldOrigin) onMachineAttack;
  Vector2 targetOffset;

  Map<MachineId, int> _machineLevels = const {};
  int _machineSpeedLevel = 0;

  final Map<MachineId, double> _timers = {
    for (final id in MachineId.values) id: 0,
  };
  final Map<MachineId, double> _attackFlash = {
    for (final id in MachineId.values) id: 0,
  };
  double _animTime = 0;

  final Paint _outlinePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = StrokeJoin.round
    ..color = Colors.black;

  void syncState({
    required Map<MachineId, int> machineLevels,
    required int machineSpeedLevel,
  }) {
    _machineLevels = machineLevels;
    _machineSpeedLevel = machineSpeedLevel;
  }

  @override
  void update(double dt) {
    _animTime += dt;

    for (final def in MachineCatalog.all) {
      final lvl = _machineLevels[def.id] ?? 0;
      if (lvl <= 0) continue;

      if ((_attackFlash[def.id] ?? 0) > 0) {
        _attackFlash[def.id] = max(0, _attackFlash[def.id]! - dt);
      }

      final interval = GameEconomy.calculateMachineInterval(
        def: def,
        machineSpeedUpgradeLevel: _machineSpeedLevel,
      );
      _timers[def.id] = (_timers[def.id] ?? 0) + dt;
      if (_timers[def.id]! >= interval) {
        _timers[def.id] = _timers[def.id]! - interval;
        _attackFlash[def.id] = 0.16;
        onMachineAttack(def.id, _machinePosition(def.id));
      }
    }
  }

  Vector2 _machinePosition(MachineId id) {
    return switch (id) {
      MachineId.flyingDrone =>
        targetOffset + Vector2(-175, -105 + sin(_animTime * 3.4) * 10),
      MachineId.laserTurret => targetOffset + Vector2(-210, 62),
      MachineId.mechanicalArm => targetOffset + Vector2(165, -20),
      MachineId.energyTrap => targetOffset + Vector2(0, 108),
      MachineId.miniRobot =>
        targetOffset + Vector2(205, 58 + sin(_animTime * 5.0).abs() * -6),
    };
  }

  @override
  void render(Canvas canvas) {
    for (final def in MachineCatalog.all) {
      final lvl = _machineLevels[def.id] ?? 0;
      if (lvl <= 0) continue;

      final pos = _machinePosition(def.id);
      final isFiring = (_attackFlash[def.id] ?? 0) > 0;

      // Draw attack beam/arc to target when firing.
      if (isFiring) {
        canvas.drawLine(
          pos.toOffset(),
          targetOffset.toOffset(),
          Paint()
            ..color = def.accentColor
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round,
        );
      }

      _drawMachine(canvas, def, pos, isFiring);
    }
  }

  void _drawMachine(
    Canvas canvas,
    MachineDefinition def,
    Vector2 pos,
    bool isFiring,
  ) {
    final c = pos.toOffset();
    final fill = Paint()
      ..color = isFiring ? Colors.white : def.accentColor;

    switch (def.id) {
      case MachineId.flyingDrone:
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 42, height: 22),
          fill,
        );
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 42, height: 22),
          _outlinePaint,
        );
        canvas.drawCircle(c, 6, Paint()..color = Colors.black);
      case MachineId.laserTurret:
        final base = Rect.fromCenter(center: c, width: 38, height: 28);
        canvas.drawRect(base, fill);
        canvas.drawRect(base, _outlinePaint);
        canvas.drawLine(
          c,
          c + const Offset(24, -10),
          Paint()
            ..color = Colors.black
            ..strokeWidth = 6
            ..strokeCap = StrokeCap.round,
        );
      case MachineId.mechanicalArm:
        final elbow = c + Offset(isFiring ? -26 : 6, -24);
        canvas.drawLine(
          c + const Offset(18, 52),
          elbow,
          Paint()
            ..color = def.accentColor
            ..strokeWidth = 10
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(elbow, 11, fill);
        canvas.drawCircle(elbow, 11, _outlinePaint);
      case MachineId.energyTrap:
        final pad = RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: 96, height: 18),
          const Radius.circular(6),
        );
        canvas.drawRRect(pad, fill);
        canvas.drawRRect(pad, _outlinePaint);
      case MachineId.miniRobot:
        final body = RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: 34, height: 38),
          const Radius.circular(8),
        );
        canvas.drawRRect(body, fill);
        canvas.drawRRect(body, _outlinePaint);
        canvas.drawCircle(
          c + const Offset(-7, -6),
          4,
          Paint()..color = Colors.yellowAccent,
        );
        canvas.drawCircle(
          c + const Offset(7, -6),
          4,
          Paint()..color = Colors.yellowAccent,
        );
    }
  }
}
