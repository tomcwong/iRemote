import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/remote_key.dart';
import 'remote_button.dart';

class VolumeChannelControls extends StatelessWidget {
  const VolumeChannelControls({super.key, required this.onKey});
  final void Function(RemoteKey key) onKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Volume rocker
        _Rocker(
          topIcon: Icons.volume_up_rounded,
          topLabel: 'VOL',
          bottomIcon: Icons.volume_down_rounded,
          bottomLabel: '',
          onTop: () => onKey(RemoteKey.volumeUp),
          onBottom: () => onKey(RemoteKey.volumeDown),
          accentColor: AppColors.accentBlue,
        ),
        const SizedBox(width: 20),
        // Mute button in center
        RemoteButton(
          icon: Icons.volume_off_rounded,
          label: 'MUTE',
          onTap: () => onKey(RemoteKey.mute),
          style: RemoteButtonStyle.outlined,
          size: 56,
          labelSize: 8,
        ),
        const SizedBox(width: 20),
        // Channel rocker
        _Rocker(
          topIcon: Icons.keyboard_arrow_up_rounded,
          topLabel: 'CH',
          bottomIcon: Icons.keyboard_arrow_down_rounded,
          bottomLabel: '',
          onTop: () => onKey(RemoteKey.channelUp),
          onBottom: () => onKey(RemoteKey.channelDown),
          accentColor: AppColors.accentPurple,
        ),
      ],
    );
  }
}

class _Rocker extends StatelessWidget {
  const _Rocker({
    required this.topIcon,
    required this.topLabel,
    required this.bottomIcon,
    required this.bottomLabel,
    required this.onTop,
    required this.onBottom,
    required this.accentColor,
  });

  final IconData topIcon;
  final String topLabel;
  final IconData bottomIcon;
  final String bottomLabel;
  final VoidCallback onTop;
  final VoidCallback onBottom;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.1),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RockerButton(
            icon: topIcon,
            label: topLabel,
            onTap: onTop,
            accentColor: accentColor,
            isTop: true,
          ),
          Container(height: 0.5, color: accentColor.withValues(alpha: 0.3)),
          _RockerButton(
            icon: bottomIcon,
            label: bottomLabel,
            onTap: onBottom,
            accentColor: accentColor,
            isTop: false,
          ),
        ],
      ),
    );
  }
}

class _RockerButton extends StatefulWidget {
  const _RockerButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.accentColor,
    required this.isTop,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color accentColor;
  final bool isTop;

  @override
  State<_RockerButton> createState() => _RockerButtonState();
}

class _RockerButtonState extends State<_RockerButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: 64,
        height: 48,
        decoration: BoxDecoration(
          color: _pressed
              ? widget.accentColor.withValues(alpha: 0.25)
              : Colors.transparent,
          borderRadius: BorderRadius.vertical(
            top: widget.isTop ? const Radius.circular(32) : Radius.zero,
            bottom: widget.isTop ? Radius.zero : const Radius.circular(32),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.label.isNotEmpty)
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.accentColor,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            Icon(widget.icon, color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
