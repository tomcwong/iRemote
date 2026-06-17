import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/tv_device.dart';
import '../providers/device_provider.dart';
import '../services/discovery_service.dart';
import '../widgets/glass_container.dart';

class DeviceSetupScreen extends ConsumerStatefulWidget {
  const DeviceSetupScreen({super.key});

  @override
  ConsumerState<DeviceSetupScreen> createState() => _DeviceSetupScreenState();
}

class _DeviceSetupScreenState extends ConsumerState<DeviceSetupScreen> {
  bool _scanning = false;
  final _discovered = <TvDevice>[];
  final _ipController = TextEditingController();
  TvBrand _selectedBrand = TvBrand.samsung;

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  Future<void> _startScan() async {
    setState(() {
      _scanning = true;
      _discovered.clear();
    });

    await for (final device in DiscoveryService.discover()) {
      if (mounted) setState(() => _discovered.add(device));
    }

    if (mounted) setState(() => _scanning = false);
  }

  void _addManual() {
    final ip = _ipController.text.trim();
    if (ip.isEmpty) return;

    final device = DiscoveryService.manualDevice(
      brand: _selectedBrand,
      ipAddress: ip,
    );
    ref.read(deviceListProvider.notifier).addDevice(device);
    ref.read(selectedDeviceProvider.notifier).state = device;
    Navigator.pop(context);
  }

  void _selectDevice(TvDevice device) {
    ref.read(deviceListProvider.notifier).addDevice(device);
    ref.read(selectedDeviceProvider.notifier).state = device;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add TV Device',
            style: TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Auto-discover section
            GlassContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.wifi_find_rounded,
                          color: AppColors.accentBlue, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Auto-Discover on WiFi',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _scanning ? null : _startScan,
                      icon: _scanning
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.accentBlue),
                            )
                          : const Icon(Icons.search_rounded),
                      label: Text(_scanning ? 'Scanning...' : 'Scan Network'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentBlue.withValues(alpha: 0.2),
                        foregroundColor: AppColors.accentBlue,
                        side: const BorderSide(color: AppColors.accentBlue),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  if (_discovered.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Found Devices:',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 8),
                    for (final device in _discovered)
                      _DeviceTile(
                        device: device,
                        onTap: () => _selectDevice(device),
                      ).animate().fadeIn().slideX(begin: 0.2),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Manual entry section
            GlassContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.edit_rounded,
                          color: AppColors.accentPurple, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Add Manually',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Brand selector
                  const Text('TV Brand',
                      style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          letterSpacing: 0.8)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TvBrand.values
                        .where((b) => b != TvBrand.generic)
                        .map((brand) => GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedBrand = brand),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _selectedBrand == brand
                                      ? brand.brandColor.withValues(alpha: 0.3)
                                      : AppColors.glass,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: _selectedBrand == brand
                                        ? brand.brandColor
                                        : AppColors.glassBorder,
                                  ),
                                ),
                                child: Text(
                                  brand.displayName,
                                  style: TextStyle(
                                    color: _selectedBrand == brand
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),

                  const SizedBox(height: 16),

                  // IP address input
                  TextField(
                    controller: _ipController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: 'TV IP Address',
                      labelStyle:
                          const TextStyle(color: AppColors.textMuted),
                      hintText: 'e.g. 192.168.1.100',
                      hintStyle:
                          TextStyle(color: AppColors.textMuted.withValues(alpha: 0.5)),
                      filled: true,
                      fillColor: AppColors.glass,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.glassBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.glassBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.accentBlue),
                      ),
                      prefixIcon: const Icon(Icons.router_rounded,
                          color: AppColors.textMuted),
                    ),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _addManual,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Device'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentPurple.withValues(alpha: 0.2),
                        foregroundColor: AppColors.accentPurple,
                        side:
                            const BorderSide(color: AppColors.accentPurple),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({required this.device, required this.onTap});
  final TvDevice device;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: device.brand.brandColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: device.brand.brandColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(device.brand.icon,
                color: device.brand.brandColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(device.name,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600)),
                  Text(device.ipAddress ?? '',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
