import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class CandyParticleComponent extends PositionComponent {
  CandyParticleComponent({this.onRecycle});

  final void Function(CandyParticleComponent)? onRecycle;

  Color _color = Colors.amber;
  Vector2 _velocity = Vector2.zero();
  double _size = 10;
  double _elapsed = 0;
  double _duration = 0.65;
  double _spin = 0;
  bool _isDiamond = false;
  bool _active = false;

  final Paint _fillPaint = Paint();
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..color = Colors.black;

  void spawn({
    required Vector2 startPosition,
    required Color color,
    required Vector2 velocity,
    double size = 10,
    double spin = 4,
    bool isDiamond = false,
  }) {
    position.setFrom(startPosition);
    _color = color;
    _velocity = velocity;
    _size = size;
    _spin = spin;
    _isDiamond = isDiamond;
    _elapsed = 0;
    _duration = 0.55 + (size % 3) * 0.08;
    angle = 0;
    _active = true;
  }

  @override
  void update(double dt) {
    if (!_active) return;
    _elapsed += dt;
    if (_elapsed >= _duration) {
      _active = false;
      removeFromParent();
      onRecycle?.call(this);
      return;
    }

    position.addScaled(_velocity, dt);
    _velocity.y += 420 * dt;
    angle += _spin * dt;
  }

  @override
  void render(Canvas canvas) {
    if (!_active) return;
    final alpha = (1.0 - (_elapsed / _duration)).clamp(0.0, 1.0);
    _fillPaint.color = _color.withValues(alpha: alpha);
    _strokePaint.color = Colors.black.withValues(alpha: alpha);

    final half = _size / 2;
    if (_isDiamond) {
      final path = Path()
        ..moveTo(0, -half * 1.2)
        ..lineTo(half, 0)
        ..lineTo(0, half * 1.2)
        ..lineTo(-half, 0)
        ..close();
      canvas.drawPath(path, _fillPaint);
      canvas.drawPath(path, _strokePaint);
    } else {
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: _size,
        height: _size * 0.85,
      );
      canvas.drawRect(rect, _fillPaint);
      canvas.drawRect(rect, _strokePaint);
    }
  }
}

Vector2 randomBurstVelocity(Random random, {double speedScale = 1.0}) {
  final theta = -pi + random.nextDouble() * pi * 2;
  final speed = (90 + random.nextDouble() * 190) * speedScale;
  return Vector2(cos(theta) * speed, sin(theta) * speed - 90);
}
