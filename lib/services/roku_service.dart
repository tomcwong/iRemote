import 'package:http/http.dart' as http;
import '../models/remote_key.dart';
import '../models/tv_device.dart';

class RokuService {
  RokuService(this.device);
  final TvDevice device;

  String get _base => 'http://${device.ipAddress}:${device.port ?? 8060}';

  Future<bool> sendKey(RemoteKey key) async {
    try {
      final res = await http
          .post(Uri.parse('$_base/keypress/${key.rokuKey}'))
          .timeout(const Duration(seconds: 3));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isReachable() async {
    try {
      final res = await http
          .get(Uri.parse('$_base/query/device-info'))
          .timeout(const Duration(seconds: 3));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, String>> getDeviceInfo() async {
    try {
      final res = await http
          .get(Uri.parse('$_base/query/device-info'))
          .timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        return {'raw': res.body};
      }
    } catch (_) {}
    return {};
  }

  Future<List<Map<String, String>>> getInstalledApps() async {
    try {
      final res = await http
          .get(Uri.parse('$_base/query/apps'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final apps = <Map<String, String>>[];
        final regex = RegExp(r'<app id="(\d+)"[^>]*>([^<]+)</app>');
        for (final m in regex.allMatches(res.body)) {
          apps.add({'id': m.group(1)!, 'name': m.group(2)!});
        }
        return apps;
      }
    } catch (_) {}
    return [];
  }

  Future<bool> launchApp(String appId) async {
    try {
      final res = await http
          .post(Uri.parse('$_base/launch/$appId'))
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Roku app IDs for popular streaming services
  static const Map<String, String> streamingApps = {
    'netflix': '12',
    'youtube': '2285',
    'disneyPlus': '291097',
    'primevideo': '13',
    'hulu': '2285',
    'hboMax': '61322',
    'peacock': '593099',
    'paramount': '31440',
  };
}

// Discovery: scan local subnet for Roku devices on port 8060
Future<List<TvDevice>> discoverRokuDevices(String subnet) async {
  final devices = <TvDevice>[];
  final futures = <Future<void>>[];

  for (int i = 1; i <= 254; i++) {
    final ip = '$subnet.$i';
    futures.add(() async {
      try {
        final res = await http
            .get(Uri.parse('http://$ip:8060/query/device-info'))
            .timeout(const Duration(milliseconds: 800));
        if (res.statusCode == 200) {
          final nameMatch = RegExp(r'<friendly-device-name>([^<]+)</friendly-device-name>')
              .firstMatch(res.body);
          final name = nameMatch?.group(1) ?? 'Roku TV ($ip)';
          devices.add(TvDevice(
            id: 'roku_$ip',
            name: name,
            brand: TvBrand.roku,
            connectionType: ConnectionType.wifi,
            ipAddress: ip,
            port: 8060,
          ));
        }
      } catch (_) {}
    }());
  }

  await Future.wait(futures);
  return devices;
}
