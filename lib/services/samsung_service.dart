import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/remote_key.dart';
import '../models/tv_device.dart';

class SamsungService {
  SamsungService(this.device);
  final TvDevice device;

  WebSocketChannel? _channel;
  bool _connected = false;

  static const _appName = 'iRemote';

  String get _wsUrl {
    final encoded = base64.encode(utf8.encode(_appName));
    final ip = device.ipAddress;
    return 'ws://$ip:8001/api/v2/channels/samsung.remote.control?name=$encoded';
  }

  Future<bool> connect() async {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));
      await _channel!.ready.timeout(const Duration(seconds: 5));
      _channel!.stream.listen(
        _onMessage,
        onDone: () => _connected = false,
        onError: (_) => _connected = false,
      );
      _connected = true;
      return true;
    } catch (_) {
      _connected = false;
      return false;
    }
  }

  void _onMessage(dynamic data) {
    // Handle pairing response and other events
    try {
      final json = jsonDecode(data as String) as Map<String, dynamic>;
      final event = json['event'] as String?;
      if (event == 'ms.channel.connect') {
        _connected = true;
      }
    } catch (_) {}
  }

  Future<bool> sendKey(RemoteKey key) async {
    if (!_connected) {
      final ok = await connect();
      if (!ok) return false;
    }
    try {
      final payload = jsonEncode({
        'method': 'ms.remote.control',
        'params': {
          'Cmd': 'Click',
          'DataOfCmd': key.samsungKey,
          'Option': 'false',
          'TypeOfRemote': 'SendRemoteKey',
        },
      });
      _channel?.sink.add(payload);
      return true;
    } catch (_) {
      _connected = false;
      return false;
    }
  }

  Future<bool> launchApp(String appId) async {
    if (!_connected) await connect();
    try {
      final payload = jsonEncode({
        'method': 'ms.channel.emit',
        'params': {
          'event': 'ed.apps.launch',
          'to': 'host',
          'data': {'appId': appId, 'action_type': 'DEEP_LINK'},
        },
      });
      _channel?.sink.add(payload);
      return true;
    } catch (_) {
      return false;
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
    _connected = false;
  }

  bool get isConnected => _connected;

  // Samsung app IDs for streaming services
  static const Map<String, String> streamingApps = {
    'netflix': '11101200001',
    'youtube': '111299001912',
    'disneyPlus': '3201907018807',
    'primevideo': '3201512006785',
    'hboMax': '3201601007230',
    'hulu': '3201601007625',
  };
}
