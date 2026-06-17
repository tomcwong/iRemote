import 'package:flutter/material.dart';
import '../models/remote_key.dart';
import 'remote_button.dart';

class MediaControls extends StatelessWidget {
  const MediaControls({super.key, required this.onKey});
  final void Function(RemoteKey key) onKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        RemoteButton(
          icon: Icons.skip_previous_rounded,
          onTap: () => onKey(RemoteKey.skipPrevious),
          size: 48,
          style: RemoteButtonStyle.flat,
        ),
        RemoteButton(
          icon: Icons.fast_rewind_rounded,
          onTap: () => onKey(RemoteKey.rewind),
          size: 48,
          style: RemoteButtonStyle.flat,
        ),
        // Play/Pause — larger, accented
        RemoteButton(
          icon: Icons.play_arrow_rounded,
          onTap: () => onKey(RemoteKey.playPause),
          style: RemoteButtonStyle.accent,
          size: 60,
        ),
        RemoteButton(
          icon: Icons.fast_forward_rounded,
          onTap: () => onKey(RemoteKey.fastForward),
          size: 48,
          style: RemoteButtonStyle.flat,
        ),
        RemoteButton(
          icon: Icons.skip_next_rounded,
          onTap: () => onKey(RemoteKey.skipNext),
          size: 48,
          style: RemoteButtonStyle.flat,
        ),
      ],
    );
  }
}
