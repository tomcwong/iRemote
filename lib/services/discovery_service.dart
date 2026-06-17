import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:network_info_plus/network_info_plus.dart';
import 'package:uuid/uuid.dart';
import '../models/tv_device.dart';

class DiscoveryService {
  static final _uuid = Uuid();

  static Future<String?> getSubnet() async {
    try {
      final info = NetworkInfo();
      final ip = await info.getWifiIP();
      if (ip == null) return null;
      final parts = ip.split('.');
      if (parts.length != 4) return null;
      return '${parts[0]}.${parts[1]}.${parts[2]}';
    } catch (_) {
      return null;
    }
  }

  // Scan subnet for Roku (port 8060) and Samsung (port 8001) and LG (port 3000)
  static Stream<TvDevice> discover() async* {
    final subnet = await getSubnet();
    if (subnet == null) return;

    final controller = StreamController<TvDevice>();

    for (int i = 1; i <= 254; i++) {
      final ip = '$subnet.$i';
      _probePorts(ip, controller);
    }

    // Wait up to 5 seconds for responses
    yield* controller.stream.timeout(
      const Duration(seconds: 8),
      onTimeout: (sink) => sink.close(),
    );
  }

  static Future<void> _probePorts(
      String ip, StreamController<TvDevice> sink) async {
    await Future.wait([
      _probeRoku(ip, sink),
      _probeSamsung(ip, sink),
      _probeLg(ip, sink),
      _probeSony(ip, sink),
    ]);
  }

  static Future<void> _probeRoku(
      String ip, StreamController<TvDevice> sink) async {
    try {
      final res = await http
          .get(Uri.parse('http://$ip:8060/query/device-info'))
          .timeout(const Duration(milliseconds: 600));
      if (res.statusCode == 200) {
        final nameMatch =
            RegExp(r'<friendly-device-name>([^<]+)</friendly-device-name>')
                .firstMatch(res.body);
        sink.add(TvDevice(
          id: 'roku_$ip',
          name: nameMatch?.group(1) ?? 'Roku ($ip)',
          brand: TvBrand.roku,
          connectionType: ConnectionType.wifi,
          ipAddress: ip,
          port: 8060,
        ));
      }
    } catch (_) {}
  }

  static Future<void> _probeSamsung(
      String ip, StreamController<TvDevice> sink) async {
    try {
      final res = await http
          .get(Uri.parse('http://$ip:8001/api/v2/'))
          .timeout(const Duration(milliseconds: 600));
      if (res.statusCode == 200) {
        sink.add(TvDevice(
          id: 'samsung_$ip',
          name: 'Samsung TV ($ip)',
          brand: TvBrand.samsung,
          connectionType: ConnectionType.wifi,
          ipAddress: ip,
          port: 8001,
        ));
      }
    } catch (_) {}
  }

  static Future<void> _probeLg(
      String ip, StreamController<TvDevice> sink) async {
    try {
      // LG webOS responds on port 3000 with WebSocket; try a quick TCP check via HTTP
      final res = await http
          .get(Uri.parse('http://$ip:3000/'))
          .timeout(const Duration(milliseconds: 600));
      // LG may return 404 or 200 but the connection works
      if (res.statusCode < 500) {
        sink.add(TvDevice(
          id: 'lg_$ip',
          name: 'LG TV ($ip)',
          brand: TvBrand.lg,
          connectionType: ConnectionType.wifi,
          ipAddress: ip,
          port: 3000,
        ));
      }
    } catch (_) {}
  }

  static Future<void> _probeSony(
      String ip, StreamController<TvDevice> sink) async {
    try {
      final res = await http
          .get(Uri.parse('http://$ip/sony/system'))
          .timeout(const Duration(milliseconds: 600));
      if (res.statusCode == 200 || res.statusCode == 405) {
        sink.add(TvDevice(
          id: 'sony_$ip',
          name: 'Sony Bravia ($ip)',
          brand: TvBrand.sony,
          connectionType: ConnectionType.wifi,
          ipAddress: ip,
          port: 80,
        ));
      }
    } catch (_) {}
  }

  static TvDevice manualDevice({
    required TvBrand brand,
    required String ipAddress,
    String? name,
  }) {
    final defaultPort = switch (brand) {
      TvBrand.roku => 8060,
      TvBrand.samsung => 8001,
      TvBrand.lg => 3000,
      TvBrand.sony => 80,
      _ => 80,
    };
    return TvDevice(
      id: '${brand.name}_${_uuid.v4().substring(0, 8)}',
      name: name ?? '${brand.displayName} TV',
      brand: brand,
      connectionType: ConnectionType.wifi,
      ipAddress: ipAddress,
      port: defaultPort,
    );
  }
}
