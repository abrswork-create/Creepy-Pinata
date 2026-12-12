import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class FloatingDamageComponent extends PositionComponent {
  FloatingDamageComponent({this.onRecycle});

  final void Function(FloatingDamageComponent)? onRecycle;

  String _text = '';
  Color _fillColor = Colors.white;
  double _fontSize = 24;
  double _elapsed = 0;
  double _duration = 0.75;
  Vector2 _velocity = Vector2.zero();
  bool _active = false;

  void spawn({
    required Vector2 startPosition,
    required String text,
    required Color color,
    double fontSize = 24,
    Vector2? velocity,
    double duration = 0.75,
  }) {
    position.setFrom(startPosition);
    _text = text;
    _fillColor = color;
    _fontSize = fontSize;
    _velocity = velocity ?? Vector2(0, -95);
    _duration = duration;
    _elapsed = 0;
    _active = true;
    scale.setAll(1.2);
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
    _velocity.y += 40 * dt;
    final progress = (_elapsed / _duration).clamp(0.0, 1.0);
    final popScale = progress < 0.2 ? 1.25 - progress : 1.05 - progress * 0.2;
    scale.setAll(popScale);
  }

  @override
  void render(Canvas canvas) {
    if (!_active) return;
    final alpha = (1.0 - (_elapsed / _duration)).clamp(0.0, 1.0);

    final strokePainter = TextPainter(
      text: TextSpan(
        text: _text,
        style: TextStyle(
          fontSize: _fontSize,
          fontWeight: FontWeight.w900,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.5
            ..color = Colors.black.withValues(alpha: alpha),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final fillPainter = TextPainter(
      text: TextSpan(
        text: _text,
        style: TextStyle(
          fontSize: _fontSize,
          fontWeight: FontWeight.w900,
          color: _fillColor.withValues(alpha: alpha),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = Offset(-fillPainter.width / 2, -fillPainter.height / 2);
    strokePainter.paint(canvas, offset);
    fillPainter.paint(canvas, offset);
  }
}
