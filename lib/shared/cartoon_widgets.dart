import 'package:flutter/material.dart';

class CartoonCard extends StatelessWidget {
  const CartoonCard({
    super.key,
    required this.child,
    this.color = const Color(0xFF1F2437),
    this.borderColor = Colors.black,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = 14,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Colors.black,
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class CartoonButton extends StatelessWidget {
  const CartoonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = const Color(0xFFFFC300),
    this.textColor = Colors.black,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1.0 : 0.48,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 18,
              vertical: compact ? 8 : 12,
            ),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black,
                  offset: Offset(0, 3),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: textColor, size: compact ? 18 : 22),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                    fontSize: compact ? 13 : 16,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CurrencyBadge extends StatelessWidget {
  const CurrencyBadge({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return CartoonCard(
      color: const Color(0xFF191D2E),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      borderRadius: 12,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  height: 1.1,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white60,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BabyBearEmblem extends StatelessWidget {
  const BabyBearEmblem({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BabyBearPainter()),
    );
  }
}

class _BabyBearPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.black;

    const furColor = Color(0xFFB56E3B);
    const innerEarColor = Color(0xFFF3C69F);

    // Round bear ears
    for (final ex in [w * 0.25, w * 0.75]) {
      final earCenter = Offset(ex, h * 0.26);
      canvas.drawCircle(earCenter, w * 0.14, Paint()..color = furColor);
      canvas.drawCircle(earCenter, w * 0.14, outline);
      canvas.drawCircle(earCenter, w * 0.075, Paint()..color = innerEarColor);
    }

    // Chubby bear head
    final headRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.55),
      width: w * 0.72,
      height: h * 0.66,
    );
    canvas.drawOval(headRect, Paint()..color = furColor);
    canvas.drawOval(headRect, outline);

    // Cream muzzle
    final muzzleRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.63),
      width: w * 0.36,
      height: h * 0.26,
    );
    canvas.drawOval(muzzleRect, Paint()..color = innerEarColor);

    // Little dark nose + cute smile
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.58),
        width: w * 0.13,
        height: h * 0.09,
      ),
      Paint()..color = const Color(0xFF2B1B12),
    );
    final smile = Path()
      ..moveTo(w * 0.44, h * 0.66)
      ..quadraticBezierTo(w * 0.50, h * 0.72, w * 0.56, h * 0.66);
    canvas.drawPath(
      smile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = Colors.black,
    );

    // Shiny eyes
    for (final ex in [w * 0.37, w * 0.63]) {
      final eye = Offset(ex, h * 0.46);
      canvas.drawCircle(eye, w * 0.06, Paint()..color = Colors.black);
      canvas.drawCircle(
        eye + Offset(-w * 0.018, -w * 0.018),
        w * 0.02,
        Paint()..color = Colors.white,
      );
    }

    // Rosy cheeks
    for (final cx in [w * 0.28, w * 0.72]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, h * 0.57),
          width: w * 0.11,
          height: h * 0.07,
        ),
        Paint()..color = const Color(0xFFFF6B9D).withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
