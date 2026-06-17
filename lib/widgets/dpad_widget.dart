import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';

class DPadWidget extends StatefulWidget {
  const DPadWidget({
    super.key,
    required this.onUp,
    required this.onDown,
    required this.onLeft,
    required this.onRight,
    required this.onOk,
    this.size = 220,
  });

  final VoidCallback onUp;
  final VoidCallback onDown;
  final VoidCallback onLeft;
  final VoidCallback onRight;
  final VoidCallback onOk;
  final double size;

  @override
  State<DPadWidget> createState() => _DPadWidgetState();
}

class _DPadWidgetState extends State<DPadWidget> {
  _PressedZone? _pressed;

  _PressedZone? _detectZone(Offset local) {
    final c = Offset(widget.size / 2, widget.size / 2);
    final delta = local - c;
    final dist = delta.distance;
    final innerR = widget.size * 0.18;
    final outerR = widget.size * 0.46;

    if (dist < innerR) return _PressedZone.center;
    if (dist > outerR) return null;

    final angle = delta.direction * 180 / 3.14159;
    if (angle >= -45 && angle < 45) return _PressedZone.right;
    if (angle >= 45 && angle < 135) return _PressedZone.down;
    if (angle >= -135 && angle < -45) return _PressedZone.up;
    return _PressedZone.left;
  }

  void _onPanStart(DragStartDetails d) {
    final zone = _detectZone(d.localPosition);
    setState(() => _pressed = zone);
  }

  void _onPanEnd(DragEndDetails _) => setState(() => _pressed = null);

  void _onTap(TapDownDetails d) {
    final zone = _detectZone(d.localPosition);
    HapticFeedback.lightImpact();
    switch (zone) {
      case _PressedZone.up:
        widget.onUp();
      case _PressedZone.down:
        widget.onDown();
      case _PressedZone.left:
        widget.onLeft();
      case _PressedZone.right:
        widget.onRight();
      case _PressedZone.center:
        widget.onOk();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTap,
      onPanStart: _onPanStart,
      onPanEnd: _onPanEnd,
      child: CustomPaint(
        size: Size(widget.size, widget.size),
        painter: _DPadPainter(pressed: _pressed),
      ),
    );
  }
}

enum _PressedZone { up, down, left, right, center }

class _DPadPainter extends CustomPainter {
  const _DPadPainter({this.pressed});
  final _PressedZone? pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.46;
    final innerR = size.width * 0.18;
    final arrowOffset = size.width * 0.30;
    final arrowSize = size.width * 0.08;

    // Outer ring shadow / glow
    final shadowPaint = Paint()
      ..color = AppColors.accentBlue.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(center, outerR, shadowPaint);

    // D-pad quadrants
    const zones = [
      (_PressedZone.up, -1.5708, 0.0),    // top
      (_PressedZone.right, 0.0, 1.5708),   // right
      (_PressedZone.down, 1.5708, 3.1416), // bottom
      (_PressedZone.left, 3.1416, 4.7124), // left
    ];

    for (final (zone, startAngle, _) in zones) {
      final isPressed = pressed == zone;
      final paint = Paint()
        ..color = isPressed
            ? AppColors.accentBlue.withValues(alpha: 0.35)
            : AppColors.surfaceLight.withValues(alpha: 0.9)
        ..style = PaintingStyle.fill;

      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(
          Rect.fromCircle(center: center, radius: outerR),
          startAngle - 0.785,
          1.5708,
          false,
        )
        ..close();
      canvas.drawPath(path, paint);

      // Border for each quadrant
      final borderPaint = Paint()
        ..color = AppColors.glassBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5;
      canvas.drawPath(path, borderPaint);
    }

    // Center circle
    final centerPaint = Paint()
      ..color = pressed == _PressedZone.center
          ? AppColors.accentBlue.withValues(alpha: 0.5)
          : AppColors.surface;
    canvas.drawCircle(center, innerR, centerPaint);

    final centerBorder = Paint()
      ..color = AppColors.accentBlue.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, innerR, centerBorder);

    // OK label
    final okStyle = TextStyle(
      color: pressed == _PressedZone.center
          ? AppColors.textPrimary
          : AppColors.textSecondary,
      fontSize: size.width * 0.1,
      fontWeight: FontWeight.w700,
    );
    final okSpan = TextSpan(text: 'OK', style: okStyle);
    final okPainter = TextPainter(
        text: okSpan, textDirection: TextDirection.ltr)
      ..layout();
    okPainter.paint(
      canvas,
      center - Offset(okPainter.width / 2, okPainter.height / 2),
    );

    // Arrows
    _drawArrow(canvas, center + Offset(0, -arrowOffset), 0,
        arrowSize, pressed == _PressedZone.up);
    _drawArrow(canvas, center + Offset(0, arrowOffset), 3.14159,
        arrowSize, pressed == _PressedZone.down);
    _drawArrow(canvas, center + Offset(-arrowOffset, 0), 1.5708,
        arrowSize, pressed == _PressedZone.left);
    _drawArrow(canvas, center + Offset(arrowOffset, 0), -1.5708,
        arrowSize, pressed == _PressedZone.right);
  }

  void _drawArrow(Canvas canvas, Offset pos, double rotation,
      double size, bool pressed) {
    final paint = Paint()
      ..color = pressed ? AppColors.textPrimary : AppColors.textSecondary
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(rotation);

    final path = Path()
      ..moveTo(0, -size)
      ..lineTo(size * 0.7, size * 0.4)
      ..lineTo(-size * 0.7, size * 0.4)
      ..close();
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DPadPainter old) => old.pressed != pressed;
}
