import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/remote_key.dart';
import '../models/tv_device.dart';

class LgService {
  LgService(this.device);
  final TvDevice device;

  WebSocketChannel? _channel;
  bool _connected = false;
  String? _clientKey;
  int _msgId = 0;

  final _pendingCallbacks = <String, Function(Map<String, dynamic>)>{};

  String get _wsUrl => 'ws://${device.ipAddress}:3000';

  Future<bool> connect() async {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));
      await _channel!.ready.timeout(const Duration(seconds: 5));
      _channel!.stream.listen(_onMessage,
          onDone: () => _connected = false,
          onError: (_) => _connected = false);

      // LG handshake
      await _handshake();
      return _connected;
    } catch (_) {
      return false;
    }
  }

  Future<void> _handshake() async {
    final payload = jsonEncode({
      'type': 'register',
      'id': 'register_0',
      'payload': {
        'forcePairing': false,
        'pairingType': 'PROMPT',
        'manifest': {
          'manifestVersion': 1,
          'appVersion': '1.1',
          'signed': {'localizedAppNames': {'': 'iRemote'}},
        },
        if (_clientKey != null) 'client-key': _clientKey,
      },
    });
    _channel?.sink.add(payload);
  }

  void _onMessage(dynamic raw) {
    try {
      final msg = jsonDecode(raw as String) as Map<String, dynamic>;
      final type = msg['type'] as String?;
      final id = msg['id'] as String?;

      if (type == 'registered') {
        _clientKey = (msg['payload'] as Map?)?['client-key'] as String?;
        _connected = true;
      } else if (type == 'response' && id != null) {
        final cb = _pendingCallbacks.remove(id);
        cb?.call(msg['payload'] as Map<String, dynamic>? ?? {});
      }
    } catch (_) {}
  }

  String _nextId() => 'msg_${++_msgId}';

  Future<bool> sendKey(RemoteKey key) async {
    if (!_connected) {
      final ok = await connect();
      if (!ok) return false;
    }
    try {
      // LG uses a dedicated input socket for key events
      final keyPayload = jsonEncode({
        'type': 'button',
        'name': key.lgKey,
      });
      _channel?.sink.add(keyPayload);
      return true;
    } catch (_) {
      _connected = false;
      return false;
    }
  }

  Future<bool> launchApp(String appId) async {
    if (!_connected) await connect();
    try {
      final id = _nextId();
      final payload = jsonEncode({
        'type': 'request',
        'id': id,
        'uri': 'ssap://system.launcher/launch',
        'payload': {'id': appId},
      });
      _channel?.sink.add(payload);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setVolume(int level) async {
    if (!_connected) await connect();
    final id = _nextId();
    final payload = jsonEncode({
      'type': 'request',
      'id': id,
      'uri': 'ssap://audio/setVolume',
      'payload': {'volume': level},
    });
    _channel?.sink.add(payload);
    return true;
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
    _connected = false;
  }

  bool get isConnected => _connected;

  // LG webOS app IDs
  static const Map<String, String> streamingApps = {
    'netflix': 'netflix',
    'youtube': 'youtube.leanback.v4',
    'disneyPlus': 'com.disney.disneyplus-prod',
    'primevideo': 'amazon',
    'hboMax': 'hbomax',
    'hulu': 'hulu',
  };
}
