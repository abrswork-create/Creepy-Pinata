import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../components/floating_damage_component.dart';
import '../components/particle_burst_component.dart';

class FxPool {
  FxPool({
    int initialDamagePool = 24,
    int initialParticlePool = 80,
  }) {
    for (var i = 0; i < initialDamagePool; i++) {
      _damagePool.add(FloatingDamageComponent(onRecycle: _damagePool.add));
    }
    for (var i = 0; i < initialParticlePool; i++) {
      _particlePool.add(CandyParticleComponent(onRecycle: _particlePool.add));
    }
  }

  final List<FloatingDamageComponent> _damagePool = [];
  final List<CandyParticleComponent> _particlePool = [];
  final Random _random = Random();

  static const List<Color> _candyColors = [
    Color(0xFFFF4D6D),
    Color(0xFFFFD166),
    Color(0xFF06D6A0),
    Color(0xFF00BBF9),
    Color(0xFFF72585),
  ];

  void spawnDamageNumber({
    required Component parent,
    required Vector2 position,
    required String text,
    required bool isCritical,
  }) {
    final comp = _damagePool.isNotEmpty
        ? _damagePool.removeLast()
        : FloatingDamageComponent(onRecycle: _damagePool.add);

    final jitterX = (_random.nextDouble() - 0.5) * 44;
    comp.spawn(
      startPosition: position + Vector2(jitterX, -20),
      text: isCritical ? 'CRIT! $text' : text,
      color: isCritical ? const Color(0xFFFFEA00) : Colors.white,
      fontSize: isCritical ? 28 : 21,
      velocity: Vector2(jitterX * 0.8, isCritical ? -125 : -95),
    );
    parent.add(comp);
  }

  void spawnCandyText({
    required Component parent,
    required Vector2 position,
    required String text,
  }) {
    final comp = _damagePool.isNotEmpty
        ? _damagePool.removeLast()
        : FloatingDamageComponent(onRecycle: _damagePool.add);

    final jitterX = (_random.nextDouble() - 0.5) * 32;
    comp.spawn(
      startPosition: position + Vector2(jitterX, 16),
      text: '+$text',
      color: const Color(0xFF76FF03),
      fontSize: 16,
      velocity: Vector2(jitterX * 0.5, -70),
      duration: 0.65,
    );
    parent.add(comp);
  }

  void spawnBurst({
    required Component parent,
    required Vector2 position,
    int count = 8,
    double speedScale = 1.0,
    Color? overrideColor,
  }) {
    for (var i = 0; i < count; i++) {
      final particle = _particlePool.isNotEmpty
          ? _particlePool.removeLast()
          : CandyParticleComponent(onRecycle: _particlePool.add);

      final color =
          overrideColor ?? _candyColors[_random.nextInt(_candyColors.length)];
      particle.spawn(
        startPosition: position.clone(),
        color: color,
        velocity: randomBurstVelocity(_random, speedScale: speedScale),
        size: 7 + _random.nextDouble() * 7,
        spin: (_random.nextDouble() - 0.5) * 12,
        isDiamond: _random.nextBool(),
      );
      parent.add(particle);
    }
  }
}
