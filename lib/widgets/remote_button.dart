import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';

enum RemoteButtonStyle { flat, raised, outlined, accent, power }

class RemoteButton extends StatefulWidget {
  const RemoteButton({
    super.key,
    this.label,
    this.icon,
    this.onTap,
    this.onLongPress,
    this.style = RemoteButtonStyle.flat,
    this.size = 52,
    this.labelSize = 12,
    this.color,
    this.textColor,
    this.isSquare = false,
    this.sublabel,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final RemoteButtonStyle style;
  final double size;
  final double labelSize;
  final Color? color;
  final Color? textColor;
  final bool isSquare;
  final String? sublabel;

  @override
  State<RemoteButton> createState() => _RemoteButtonState();
}

class _RemoteButtonState extends State<RemoteButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  void _onTapDown(TapDownDetails _) {
    HapticFeedback.lightImpact();
    setState(() => _pressed = true);
  }

  void _onTapUp(TapUpDetails _) => setState(() => _pressed = false);
  void _onTapCancel() => setState(() => _pressed = false);

  Color get _bgColor {
    if (widget.color != null) return widget.color!;
    return switch (widget.style) {
      RemoteButtonStyle.flat => AppColors.glass,
      RemoteButtonStyle.raised => AppColors.surfaceLight,
      RemoteButtonStyle.outlined => Colors.transparent,
      RemoteButtonStyle.accent => AppColors.accentBlue.withValues(alpha: 0.2),
      RemoteButtonStyle.power => AppColors.powerRed.withValues(alpha: 0.15),
    };
  }

  Color get _textColor {
    if (widget.textColor != null) return widget.textColor!;
    return switch (widget.style) {
      RemoteButtonStyle.accent => AppColors.accentBlue,
      RemoteButtonStyle.power => AppColors.powerRed,
      _ => AppColors.textPrimary,
    };
  }

  BoxDecoration get _decoration => BoxDecoration(
        color: _pressed ? _bgColor.withValues(alpha: 0.3) : _bgColor,
        borderRadius: BorderRadius.circular(widget.isSquare ? 12 : widget.size),
        border: Border.all(
          color: switch (widget.style) {
            RemoteButtonStyle.accent => AppColors.accentBlue.withValues(alpha: 0.4),
            RemoteButtonStyle.power => AppColors.powerRed.withValues(alpha: 0.4),
            RemoteButtonStyle.outlined => AppColors.glassBorder,
            _ => AppColors.glassBorder,
          },
          width: 0.5,
        ),
        boxShadow: _pressed
            ? null
            : [
                BoxShadow(
                  color: switch (widget.style) {
                    RemoteButtonStyle.power => AppColors.powerRed.withValues(alpha: 0.2),
                    RemoteButtonStyle.accent => AppColors.accentBlue.withValues(alpha: 0.15),
                    _ => Colors.black.withValues(alpha: 0.3),
                  },
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
      );

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.icon != null)
          Icon(widget.icon, color: _textColor, size: widget.labelSize + 6),
        if (widget.label != null)
          Text(
            widget.label!,
            style: TextStyle(
              color: _textColor,
              fontSize: widget.labelSize,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
            textAlign: TextAlign.center,
          ),
        if (widget.sublabel != null) ...[
          const SizedBox(height: 1),
          Text(
            widget.sublabel!,
            style: TextStyle(
              color: _textColor.withValues(alpha: 0.5),
              fontSize: 8,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ],
    );

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: widget.isSquare ? null : widget.size,
        height: widget.size,
        decoration: _decoration,
        transform: _pressed
            ? Matrix4.diagonal3Values(0.94, 0.94, 1.0)
            : Matrix4.identity(),
        child: Center(child: content),
      ),
    );
  }
}

class IconRemoteButton extends StatelessWidget {
  const IconRemoteButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.onLongPress,
    this.label,
    this.style = RemoteButtonStyle.flat,
    this.size = 52,
    this.color,
  });

  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? label;
  final RemoteButtonStyle style;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return RemoteButton(
      icon: icon,
      label: label,
      onTap: onTap,
      onLongPress: onLongPress,
      style: style,
      size: size,
      color: color,
    );
  }
}
