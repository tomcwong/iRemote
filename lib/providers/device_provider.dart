import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tv_device.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize with ProviderScope override');
});

final deviceListProvider =
    StateNotifierProvider<DeviceListNotifier, List<TvDevice>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return DeviceListNotifier(prefs);
});

final selectedDeviceProvider = StateProvider<TvDevice?>((ref) => null);

final connectionStatusProvider =
    StateProvider<ConnectionStatus>((ref) => ConnectionStatus.disconnected);

enum ConnectionStatus { connected, connecting, disconnected, error }

class DeviceListNotifier extends StateNotifier<List<TvDevice>> {
  DeviceListNotifier(this._prefs) : super([]) {
    _load();
  }

  final SharedPreferences _prefs;
  static const _key = 'saved_devices';

  void _load() {
    final raw = _prefs.getStringList(_key) ?? [];
    state = raw
        .map((s) => TvDevice.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  void addDevice(TvDevice device) {
    if (state.any((d) => d.id == device.id)) return;
    state = [...state, device];
    _save();
  }

  void removeDevice(String id) {
    state = state.where((d) => d.id != id).toList();
    _save();
  }

  void updateDevice(TvDevice device) {
    state = [
      for (final d in state)
        if (d.id == device.id) device else d,
    ];
    _save();
  }

  void _save() {
    _prefs.setStringList(
      _key,
      state.map((d) => jsonEncode(d.toJson())).toList(),
    );
  }
}
