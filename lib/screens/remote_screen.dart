import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/remote_key.dart';
import '../models/tv_device.dart';
import '../providers/device_provider.dart';
import '../services/remote_service.dart';
import '../widgets/dpad_widget.dart';
import '../widgets/glass_container.dart';
import '../widgets/media_controls.dart';
import '../widgets/number_pad.dart';
import '../widgets/remote_button.dart';
import '../widgets/streaming_apps_bar.dart';
import '../widgets/volume_channel_controls.dart';

class RemoteScreen extends ConsumerStatefulWidget {
  const RemoteScreen({super.key});

  @override
  ConsumerState<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends ConsumerState<RemoteScreen> {
  BaseRemoteService? _service;
  bool _showNumberPad = false;
  String _feedback = '';
  bool _showFeedback = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final device = ref.read(selectedDeviceProvider);
    if (device != null) {
      _service?.dispose();
      _service = RemoteServiceFactory.create(device);
    }
  }

  @override
  void dispose() {
    _service?.dispose();
    super.dispose();
  }

  Future<void> _send(RemoteKey key) async {
    if (_service == null) {
      _showToast('No device selected');
      return;
    }
    final ok = await _service!.sendKey(key);
    if (!ok && mounted) _showToast('Command failed');
  }

  void _showToast(String msg) {
    setState(() {
      _feedback = msg;
      _showFeedback = true;
    });
    Future.delayed(const Duration(seconds: 2),
        () => mounted ? setState(() => _showFeedback = false) : null);
  }

  @override
  Widget build(BuildContext context) {
    final device = ref.watch(selectedDeviceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0D0D1A), Color(0xFF08080F)],
              ),
            ),
          ),

          // Glow orbs for atmosphere
          Positioned(
            top: -100,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentBlue.withValues(alpha: 0.04),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentPurple.withValues(alpha: 0.05),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildHeader(device),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        _buildPowerInputRow(),
                        const SizedBox(height: 16),
                        _buildStreamingSection(),
                        const SizedBox(height: 16),
                        _buildNavigationSection(),
                        const SizedBox(height: 16),
                        _buildMediaSection(),
                        const SizedBox(height: 16),
                        _buildVolumeChannelSection(),
                        const SizedBox(height: 16),
                        _buildFunctionRow(),
                        const SizedBox(height: 16),
                        _buildColorRow(),
                        const SizedBox(height: 16),
                        AnimatedCrossFade(
                          firstChild: _buildNumberPadToggle(),
                          secondChild: _buildNumberPad(),
                          crossFadeState: _showNumberPad
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 250),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Toast feedback
          if (_showFeedback)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: Text(
                    _feedback,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontSize: 13),
                  ),
                ),
              ).animate().fadeIn(duration: 200.ms),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(TvDevice? device) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.8),
        border: const Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Device info
          Expanded(
            child: device == null
                ? GestureDetector(
                    onTap: () => _openDeviceSetup(),
                    child: Row(
                      children: [
                        const Icon(Icons.tv_off_rounded,
                            color: AppColors.textMuted, size: 20),
                        const SizedBox(width: 8),
                        Text('No Device',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 14)),
                        const SizedBox(width: 4),
                        const Icon(Icons.add_circle_outline,
                            color: AppColors.accentBlue, size: 16),
                      ],
                    ),
                  )
                : GestureDetector(
                    onTap: () => _openDeviceSetup(),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.accentBlue,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentBlue.withValues(alpha: 0.6),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              device.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${device.brand.displayName} Â· ${device.ipAddress ?? "IR"}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),

          // Connection badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: AppColors.accentBlue.withValues(alpha: 0.4), width: 0.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  device?.connectionType == ConnectionType.infrared
                      ? Icons.sensors_rounded
                      : Icons.wifi_rounded,
                  color: AppColors.accentBlue,
                  size: 12,
                ),
                const SizedBox(width: 4),
                Text(
                  device?.connectionType.name.toUpperCase() ?? 'WIFI',
                  style: const TextStyle(
                    color: AppColors.accentBlue,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Settings
          IconButton(
            icon: const Icon(Icons.settings_rounded,
                color: AppColors.textMuted, size: 20),
            onPressed: () => _openDeviceSetup(),
          ),
        ],
      ),
    );
  }

  Widget _buildPowerInputRow() {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Power button â€” large, red glowing
          GestureDetector(
            onTap: () {
              HapticFeedback.heavyImpact();
              _send(RemoteKey.power);
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.powerRed.withValues(alpha: 0.15),
                border: Border.all(
                    color: AppColors.powerRed.withValues(alpha: 0.6), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.powerRed.withValues(alpha: 0.3),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.power_settings_new_rounded,
                  color: AppColors.powerRed, size: 26),
            ),
          ),

          _buildSeparator(),

          // Input/Source
          RemoteButton(
            icon: Icons.input_rounded,
            label: 'SOURCE',
            onTap: () => _send(RemoteKey.inputSource),
            size: 52,
            style: RemoteButtonStyle.outlined,
            labelSize: 8,
          ),

          // HDMI 1/2/3 quick inputs
          Column(
            children: [
              Row(
                children: [
                  for (int i = 1; i <= 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: RemoteButton(
                        label: 'HDMI$i',
                        onTap: () => _send(switch (i) {
                          1 => RemoteKey.inputHdmi1,
                          2 => RemoteKey.inputHdmi2,
                          _ => RemoteKey.inputHdmi3,
                        }),
                        size: 38,
                        isSquare: true,
                        labelSize: 8,
                      ),
                    ),
                ],
              ),
            ],
          ),

          _buildSeparator(),

          // Sleep timer
          RemoteButton(
            icon: Icons.bedtime_rounded,
            label: 'SLEEP',
            onTap: () => _send(RemoteKey.sleep),
            size: 52,
            style: RemoteButtonStyle.outlined,
            labelSize: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildStreamingSection() {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 10),
            child: Text(
              'STREAMING APPS',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          StreamingAppsBar(
            onAppTap: (app) => _launchStreamingApp(app),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationSection() {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          // Top nav row: back, home, menu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              RemoteButton(
                icon: Icons.arrow_back_rounded,
                label: 'BACK',
                onTap: () => _send(RemoteKey.back),
                size: 52,
                labelSize: 8,
              ),
              RemoteButton(
                icon: Icons.home_rounded,
                label: 'HOME',
                onTap: () => _send(RemoteKey.home),
                style: RemoteButtonStyle.accent,
                size: 52,
                labelSize: 8,
              ),
              RemoteButton(
                icon: Icons.menu_rounded,
                label: 'MENU',
                onTap: () => _send(RemoteKey.menu),
                size: 52,
                labelSize: 8,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // D-Pad
          Center(
            child: DPadWidget(
              onUp: () => _send(RemoteKey.up),
              onDown: () => _send(RemoteKey.down),
              onLeft: () => _send(RemoteKey.left),
              onRight: () => _send(RemoteKey.right),
              onOk: () => _send(RemoteKey.ok),
              size: 200,
            ),
          ),

          const SizedBox(height: 20),

          // Bottom nav row: smart hub, search, voice/assistant
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              RemoteButton(
                icon: Icons.apps_rounded,
                label: 'SMART',
                onTap: () => _send(RemoteKey.smartHub),
                size: 52,
                labelSize: 8,
              ),
              RemoteButton(
                icon: Icons.search_rounded,
                label: 'SEARCH',
                onTap: () => _send(RemoteKey.search),
                size: 52,
                labelSize: 8,
              ),
              RemoteButton(
                icon: Icons.mic_rounded,
                label: 'VOICE',
                onTap: () => _send(RemoteKey.voice),
                style: RemoteButtonStyle.accent,
                size: 52,
                labelSize: 8,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMediaSection() {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        children: [
          Text('MEDIA', style: TextStyle(
            color: AppColors.textMuted, fontSize: 10,
            fontWeight: FontWeight.w700, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          MediaControls(onKey: _send),
          const SizedBox(height: 8),
          // Record & Stop
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RemoteButton(
                icon: Icons.fiber_manual_record_rounded,
                label: 'REC',
                onTap: () => _send(RemoteKey.record),
                size: 44,
                labelSize: 8,
                textColor: AppColors.powerRed,
              ),
              const SizedBox(width: 16),
              RemoteButton(
                icon: Icons.stop_rounded,
                label: 'STOP',
                onTap: () => _send(RemoteKey.stop),
                size: 44,
                labelSize: 8,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVolumeChannelSection() {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: VolumeChannelControls(onKey: _send),
    );
  }

  Widget _buildFunctionRow() {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          RemoteButton(
            icon: Icons.list_alt_rounded,
            label: 'GUIDE',
            onTap: () => _send(RemoteKey.guide),
            size: 50,
            labelSize: 8,
            isSquare: true,
          ),
          RemoteButton(
            icon: Icons.info_outline_rounded,
            label: 'INFO',
            onTap: () => _send(RemoteKey.info),
            size: 50,
            labelSize: 8,
            isSquare: true,
          ),
          RemoteButton(
            icon: Icons.subtitles_rounded,
            label: 'SUB',
            onTap: () => _send(RemoteKey.subtitle),
            size: 50,
            labelSize: 8,
            isSquare: true,
          ),
          RemoteButton(
            icon: Icons.star_rounded,
            label: 'FAV',
            onTap: () => _send(RemoteKey.favorites),
            size: 50,
            labelSize: 8,
            isSquare: true,
          ),
          RemoteButton(
            icon: Icons.settings_rounded,
            label: 'SETUP',
            onTap: () => _send(RemoteKey.settings),
            size: 50,
            labelSize: 8,
            isSquare: true,
          ),
        ],
      ),
    );
  }

  Widget _buildColorRow() {
    final colorButtons = [
      (AppColors.colorRed, RemoteKey.colorRed, 'A'),
      (AppColors.colorGreen, RemoteKey.colorGreen, 'B'),
      (AppColors.colorYellow, RemoteKey.colorYellow, 'C'),
      (AppColors.colorBlue, RemoteKey.colorBlue, 'D'),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: colorButtons
          .map((entry) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: RemoteButton(
                  label: entry.$3,
                  onTap: () => _send(entry.$2),
                  size: 44,
                  color: entry.$1.withValues(alpha: 0.2),
                  textColor: entry.$1,
                ),
              ))
          .toList(),
    );
  }

  Widget _buildNumberPadToggle() {
    return GestureDetector(
      onTap: () => setState(() => _showNumberPad = true),
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.dialpad_rounded,
                color: AppColors.textMuted, size: 18),
            const SizedBox(width: 8),
            Text(
              'NUMBER PAD',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.keyboard_arrow_down_rounded,
                color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberPad() {
    return GlassContainer(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('NUMBER PAD',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  )),
              GestureDetector(
                onTap: () => setState(() => _showNumberPad = false),
                child: const Icon(Icons.keyboard_arrow_up_rounded,
                    color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          NumberPad(onKey: _send),
        ],
      ),
    );
  }

  Widget _buildSeparator() {
    return Container(
      width: 0.5,
      height: 36,
      color: AppColors.divider,
    );
  }

  void _launchStreamingApp(StreamingApp app) async {
    if (_service == null) {
      _showToast('No device selected');
      return;
    }
    // Pick right app ID based on device brand
    final device = ref.read(selectedDeviceProvider);
    if (device == null) return;

    final appId = switch (device.brand) {
      TvBrand.roku => app.rokuId,
      TvBrand.samsung => app.samsungId,
      TvBrand.lg => app.lgId,
      TvBrand.sony => app.sonyId,
      _ => '',
    };

    if (appId.isEmpty) {
      _showToast('App not available for this TV');
      return;
    }

    final ok = await _service!.launchApp(appId);
    if (!ok && mounted) _showToast('Failed to launch ${app.name}');
  }

  void _openDeviceSetup() {
    Navigator.pushNamed(context, '/setup');
  }
}
