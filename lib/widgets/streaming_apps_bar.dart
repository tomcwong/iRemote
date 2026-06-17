import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StreamingApp {
  const StreamingApp({
    required this.name,
    required this.color,
    required this.rokuId,
    required this.samsungId,
    required this.lgId,
    required this.sonyId,
    this.icon,
  });

  final String name;
  final Color color;
  final String rokuId;
  final String samsungId;
  final String lgId;
  final String sonyId;
  final IconData? icon;
}

const streamingApps = [
  StreamingApp(
    name: 'NETFLIX',
    color: Color(0xFFE50914),
    rokuId: '12',
    samsungId: '11101200001',
    lgId: 'netflix',
    sonyId: 'com.sony.dtv.networkovideo.netflix.ceb3',
  ),
  StreamingApp(
    name: 'YouTube',
    color: Color(0xFFFF0000),
    rokuId: '2285',
    samsungId: '111299001912',
    lgId: 'youtube.leanback.v4',
    sonyId: 'com.sony.dtv.ui.youtubeapp.youtube',
  ),
  StreamingApp(
    name: 'Disney+',
    color: Color(0xFF113CCF),
    rokuId: '291097',
    samsungId: '3201907018807',
    lgId: 'com.disney.disneyplus-prod',
    sonyId: 'com.sony.dtv.networkovideo.disneyplus',
  ),
  StreamingApp(
    name: 'Prime',
    color: Color(0xFF00A8E0),
    rokuId: '13',
    samsungId: '3201512006785',
    lgId: 'amazon',
    sonyId: 'com.sony.dtv.networkovideo.amazonvideo.ceb',
  ),
  StreamingApp(
    name: 'Hulu',
    color: Color(0xFF1CE783),
    rokuId: '2285',
    samsungId: '3201601007625',
    lgId: 'hulu',
    sonyId: '',
  ),
  StreamingApp(
    name: 'HBO Max',
    color: Color(0xFF831CE7),
    rokuId: '61322',
    samsungId: '3201601007230',
    lgId: 'hbomax',
    sonyId: '',
  ),
  StreamingApp(
    name: 'Peacock',
    color: Color(0xFF0055A5),
    rokuId: '593099',
    samsungId: '',
    lgId: '',
    sonyId: '',
  ),
  StreamingApp(
    name: 'Paramount',
    color: Color(0xFF0064FF),
    rokuId: '31440',
    samsungId: '',
    lgId: '',
    sonyId: '',
  ),
];

class StreamingAppsBar extends StatelessWidget {
  const StreamingAppsBar({super.key, required this.onAppTap});
  final void Function(StreamingApp app) onAppTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: streamingApps.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (_, i) => _AppChip(
          app: streamingApps[i],
          onTap: () => onAppTap(streamingApps[i]),
        ),
      ),
    );
  }
}

class _AppChip extends StatefulWidget {
  const _AppChip({required this.app, required this.onTap});
  final StreamingApp app;
  final VoidCallback onTap;

  @override
  State<_AppChip> createState() => _AppChipState();
}

class _AppChipState extends State<_AppChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _pressed = true);
      },
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: _pressed ? Matrix4.diagonal3Values(0.92, 0.92, 1.0) : Matrix4.identity(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: widget.app.color.withValues(alpha: _pressed ? 0.35 : 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.app.color.withValues(alpha: 0.5),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.app.color.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.app.name,
              style: TextStyle(
                color: widget.app.color,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
