import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../audio/audio_service.dart';
import '../../data/automation_data.dart';
import '../../data/target_stage_data.dart';
import '../../data/upgrade_data.dart';
import '../../data/weapon_data.dart';
import '../../economy/game_economy.dart';
import '../../features/gameplay/game_state.dart';
import '../components/automation_machines_component.dart';
import '../components/pinata_target_component.dart';
import '../components/weapon_swing_component.dart';
import '../systems/fx_pool.dart';

class BrokenToyGame extends FlameGame with TapCallbacks {
  BrokenToyGame({
    required this.controller,
    required this.audioService,
    required GameState initialState,
  }) : _currentState = initialState;

  final GameController controller;
  final AudioService audioService;

  GameState _currentState;
  final FxPool _fxPool = FxPool();

  late PinataTargetComponent _target;
  late WeaponSwingComponent _weaponSwing;
  late AutomationMachinesComponent _machines;

  double _tapCooldownRemaining = 0;
  double _animTime = 0;
  double _shakeTime = 0;
  double _shakeIntensity = 0;
  ui.Image? _bgImage;
  final Random _random = Random();

  int get _creepinessLevel => max(
        _currentState.currentStage,
        _currentState.mutationStage * 2 - 1,
      ).clamp(1, 10);

  Vector2 get _targetCenter => Vector2(size.x * 0.5, size.y * 0.49);

  @override
  Future<void> onLoad() async {
    await audioService.init();
    try {
      _bgImage = await images.load('gameplay_bg.jpg');
    } catch (_) {
      // Fallback to gradient backdrop in headless test environments.
    }
    final profile = TargetStageCatalog.forStage(_currentState.currentStage);

    _target = PinataTargetComponent(profile: profile)
      ..creepinessLevel = _creepinessLevel
      ..setRestPosition(_targetCenter);
    _weaponSwing = WeaponSwingComponent(weapon: _currentState.equippedWeapon)
      ..position = _targetCenter + Vector2(68, 42);
    _machines = AutomationMachinesComponent(
      targetOffset: _targetCenter,
      onMachineAttack: _handleMachineAttack,
    );

    add(_machines);
    add(_target);
    add(_weaponSwing);
    syncGameState(_currentState);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (!isLoaded) return;
    _target.setRestPosition(_targetCenter);
    _weaponSwing.position = _targetCenter + Vector2(68, 42);
    _machines.targetOffset = _targetCenter;
  }

  void syncGameState(GameState state) {
    _currentState = state;
    audioService.enabled = state.soundEnabled;
    if (!isLoaded) return;
    _target.setProfile(
      TargetStageCatalog.forStage(state.currentStage),
      creepiness: _creepinessLevel,
    );
    _weaponSwing.setWeapon(state.equippedWeapon);
    _machines.syncState(
      machineLevels: state.machineLevels,
      machineSpeedLevel: state.upgradeLevel(UpgradeId.machineSpeed),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
    if (_tapCooldownRemaining > 0) {
      _tapCooldownRemaining = max(0, _tapCooldownRemaining - dt);
    }
    if (_shakeTime > 0) {
      _shakeTime = max(0, _shakeTime - dt);
    }
    if (_currentState.comboTimerSeconds > 0 ||
        _currentState.doubleCandySeconds > 0) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        controller.tickTimers(dt);
      });
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_tapCooldownRemaining > 0) return;

    final weaponDef = WeaponCatalog.byId(_currentState.equippedWeapon);
    _tapCooldownRemaining = GameEconomy.calculateAttackCooldown(
      def: weaponDef,
      attackSpeedLevel: _currentState.upgradeLevel(UpgradeId.attackSpeed),
    );

    _weaponSwing.triggerSwing(_tapCooldownRemaining);
    final outcome = controller.applyTapHit();
    final hitSide = event.canvasPosition.x - _target.position.x;
    _target.triggerHit(isCritical: outcome.isCritical, hitSide: hitSide);

    final hitPos = event.canvasPosition.distanceTo(_targetCenter) < 110
        ? event.canvasPosition
        : _targetCenter;

    _fxPool.spawnDamageNumber(
      parent: this,
      position: hitPos,
      text: GameEconomy.formatNumber(outcome.damage),
      isCritical: outcome.isCritical,
    );
    _fxPool.spawnCandyText(
      parent: this,
      position: hitPos,
      text: GameEconomy.formatNumber(outcome.candyEarned),
    );
    _fxPool.spawnBurst(
      parent: this,
      position: hitPos,
      count: outcome.isCritical ? 14 : 7,
      speedScale: outcome.isCritical ? 1.3 : 1.0,
    );

    if (outcome.isCritical) {
      _shakeTime = 0.14;
      _shakeIntensity = 6;
      audioService.playSfx(AudioService.critHit, volume: 0.75);
    } else {
      audioService.playSfx(AudioService.tapHit, volume: 0.6);
    }

    if (outcome.targetDestroyed) {
      _handleTargetDestroyed(outcome.stageClearedBonus);
    }
  }

  void _handleMachineAttack(MachineId id, Vector2 origin) {
    final outcome = controller.applyMachineHit(id);
    if (outcome.damage <= 0) return;

    _target.triggerHit(isCritical: false);
    final def = MachineCatalog.byId(id);
    _fxPool.spawnDamageNumber(
      parent: this,
      position: _targetCenter + Vector2(0, -34),
      text: GameEconomy.formatNumber(outcome.damage),
      isCritical: false,
    );
    _fxPool.spawnBurst(
      parent: this,
      position: _targetCenter,
      count: 4,
      speedScale: 0.75,
      overrideColor: def.accentColor,
    );
    audioService.playSfx(AudioService.machineZap, volume: 0.28);

    if (outcome.targetDestroyed) {
      _handleTargetDestroyed(outcome.stageClearedBonus);
    }
  }

  void _handleTargetDestroyed(double bonus) {
    _target.triggerDestroyPop();
    _shakeTime = 0.22;
    _shakeIntensity = 9;
    _fxPool.spawnBurst(
      parent: this,
      position: _targetCenter,
      count: 24,
      speedScale: 1.5,
    );
    _fxPool.spawnCandyText(
      parent: this,
      position: _targetCenter + Vector2(0, -48),
      text: '${GameEconomy.formatNumber(bonus)} CLEAR!',
    );
    audioService.playSfx(AudioService.targetBreak, volume: 0.85);
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    if (_shakeTime > 0) {
      final dx = (_random.nextDouble() - 0.5) * _shakeIntensity * 2;
      final dy = (_random.nextDouble() - 0.5) * _shakeIntensity * 2;
      canvas.translate(dx, dy);
    }

    _renderStylizedBackdrop(canvas);
    super.render(canvas);
    canvas.restore();
  }

  void _renderStylizedBackdrop(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final lvl = _creepinessLevel; // 1..10

    // 10 distinct color tints applied to the grayscale lab/manor background:
    // Bright cheerful daylight/pastel at Level 1 -> progressively eerie & dark by Level 10.
    const levelTints = <Color>[
      Color(0xFF9BF6FF), // 1: Bright cheerful cyan daylight
      Color(0xFFA8F9D8), // 2: Fresh mint afternoon
      Color(0xFFFFE5A3), // 3: Warm amber dusk
      Color(0xFFD5B8FF), // 4: Soft lavender twilight
      Color(0xFF56B4D3), // 5: Cool eerie teal
      Color(0xFF4568DC), // 6: Deep midnight blue
      Color(0xFF38D39F), // 7: Toxic neon lab green
      Color(0xFF9D4EDD), // 8: Stormy lab violet
      Color(0xFFE63946), // 9: Crimson containment breach
      Color(0xFF8E1645), // 10: Abyssal dark crimson-purple
    ];

    final tint = levelTints[(lvl - 1).clamp(0, 9)];
    final img = _bgImage;

    if (img != null) {
      final imgW = img.width.toDouble();
      final imgH = img.height.toDouble();
      final scale = max(w / imgW, h / imgH);
      final drawW = imgW * scale;
      final drawH = imgH * scale;
      final dst = Rect.fromLTWH(
        (w - drawW) / 2,
        (h - drawH) / 2,
        drawW,
        drawH,
      );
      final src = Rect.fromLTWH(0, 0, imgW, imgH);
      canvas.drawImageRect(
        img,
        src,
        dst,
        Paint()
          ..colorFilter = ColorFilter.mode(tint, BlendMode.modulate)
          ..filterQuality = FilterQuality.medium,
      );
    } else {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = tint,
      );
    }

    // Level 8+: occasional animated lightning flash!
    if (lvl >= 8) {
      final cycle = _animTime % 5.5;
      if (cycle > 5.25 && cycle < 5.38) {
        canvas.drawRect(
          Rect.fromLTWH(0, 0, w, h),
          Paint()..color = Colors.white.withValues(alpha: 0.24),
        );
      }
    }

    // Level 5+: animated creeping ground fog
    if (lvl >= 5) {
      final fogAlpha = (0.22 + (lvl - 5) * 0.06).clamp(0.0, 0.55);
      final fogShift = sin(_animTime * 1.1) * 18;
      canvas.drawRect(
        Rect.fromLTWH(0, h * 0.67 + fogShift * 0.2, w, h * 0.35),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              const Color(0xFF060E14).withValues(alpha: fogAlpha),
            ],
          ).createShader(Rect.fromLTWH(0, h * 0.67, w, h * 0.35)),
      );
    }

    // Level 7+: floating eerie embers / shadow motes
    if (lvl >= 7) {
      final moteColor =
          lvl >= 9 ? const Color(0xFFFF0054) : const Color(0xFF00E5FF);
      for (var i = 0; i < 8; i++) {
        final px = ((i * 137.0 + _animTime * (12 + i * 2)) % w);
        final py = h - ((_animTime * (22 + i * 5) + i * 60) % (h * 0.75));
        canvas.drawCircle(
          Offset(px, py),
          2.6,
          Paint()..color = moteColor.withValues(alpha: 0.50),
        );
      }
    }

    // Ground shadow directly beneath the hanging target.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(_targetCenter.x, _targetCenter.y + 115),
        width: 148,
        height: 28,
      ),
      Paint()..color = Colors.black.withValues(alpha: lvl >= 5 ? 0.44 : 0.24),
    );

    // Level 6+: progressive dark edge vignette
    if (lvl >= 6) {
      final vigAlpha = (0.18 + (lvl - 6) * 0.08).clamp(0.0, 0.52);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()
          ..shader = RadialGradient(
            radius: 0.95,
            colors: [
              Colors.transparent,
              Colors.black.withValues(alpha: vigAlpha),
            ],
          ).createShader(Rect.fromLTWH(0, 0, w, h)),
      );
    }
  }
}
