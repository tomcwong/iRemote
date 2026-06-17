import 'package:flutter/material.dart';
import '../models/remote_key.dart';
import 'remote_button.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({super.key, required this.onKey});
  final void Function(RemoteKey key) onKey;

  static const _keys = [
    [RemoteKey.num1, RemoteKey.num2, RemoteKey.num3],
    [RemoteKey.num4, RemoteKey.num5, RemoteKey.num6],
    [RemoteKey.num7, RemoteKey.num8, RemoteKey.num9],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in _keys) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row
                .map((k) => RemoteButton(
                      label: k.label,
                      onTap: () => onKey(k),
                      size: 54,
                      style: RemoteButtonStyle.raised,
                      labelSize: 16,
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
        ],
        // Bottom row: last channel, 0, mute
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            RemoteButton(
              label: 'LAST',
              onTap: () => onKey(RemoteKey.previousChannel),
              size: 54,
              style: RemoteButtonStyle.outlined,
              labelSize: 10,
            ),
            RemoteButton(
              label: '0',
              onTap: () => onKey(RemoteKey.num0),
              size: 54,
              style: RemoteButtonStyle.raised,
              labelSize: 16,
            ),
            RemoteButton(
              icon: Icons.volume_off_rounded,
              label: 'MUTE',
              onTap: () => onKey(RemoteKey.mute),
              size: 54,
              style: RemoteButtonStyle.outlined,
              labelSize: 8,
            ),
          ],
        ),
      ],
    );
  }
}
