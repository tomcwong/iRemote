import '../models/remote_key.dart';
import '../models/tv_device.dart';
import 'roku_service.dart';
import 'samsung_service.dart';
import 'lg_service.dart';
import 'sony_service.dart';

abstract class BaseRemoteService {
  Future<bool> sendKey(RemoteKey key);
  Future<bool> launchApp(String appId);
  void dispose() {}
}

class RemoteServiceFactory {
  static BaseRemoteService create(TvDevice device) {
    return switch (device.brand) {
      TvBrand.roku => _RokuAdapter(device),
      TvBrand.samsung => _SamsungAdapter(device),
      TvBrand.lg => _LgAdapter(device),
      TvBrand.sony => _SonyAdapter(device),
      _ => _NoOpService(),
    };
  }
}

class _RokuAdapter extends BaseRemoteService {
  _RokuAdapter(TvDevice device) : _service = RokuService(device);
  final RokuService _service;

  @override
  Future<bool> sendKey(RemoteKey key) => _service.sendKey(key);

  @override
  Future<bool> launchApp(String appId) => _service.launchApp(appId);
}

class _SamsungAdapter extends BaseRemoteService {
  _SamsungAdapter(TvDevice device) : _service = SamsungService(device);
  final SamsungService _service;

  @override
  Future<bool> sendKey(RemoteKey key) => _service.sendKey(key);

  @override
  Future<bool> launchApp(String appId) => _service.launchApp(appId);

  @override
  void dispose() => _service.disconnect();
}

class _LgAdapter extends BaseRemoteService {
  _LgAdapter(TvDevice device) : _service = LgService(device);
  final LgService _service;

  @override
  Future<bool> sendKey(RemoteKey key) => _service.sendKey(key);

  @override
  Future<bool> launchApp(String appId) => _service.launchApp(appId);

  @override
  void dispose() => _service.disconnect();
}

class _SonyAdapter extends BaseRemoteService {
  _SonyAdapter(TvDevice device) : _service = SonyService(device);
  final SonyService _service;

  @override
  Future<bool> sendKey(RemoteKey key) => _service.sendKey(key);

  @override
  Future<bool> launchApp(String appId) => _service.launchApp(appId);
}

class _NoOpService extends BaseRemoteService {
  @override
  Future<bool> sendKey(RemoteKey key) async => false;

  @override
  Future<bool> launchApp(String appId) async => false;
}
