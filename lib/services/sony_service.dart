import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/remote_key.dart';
import '../models/tv_device.dart';

class SonyService {
  SonyService(this.device);
  final TvDevice device;

  String get _base => 'http://${device.ipAddress}/sony';
  static const _psk = '0000'; // Default Bravia pre-shared key

  Future<bool> sendKey(RemoteKey key) async {
    final ircc = _toIrccCode(key);
    if (ircc == null) return false;

    try {
      final body = '''<?xml version="1.0"?>
<s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/">
  <s:Body>
    <u:X_SendIRCC xmlns:u="urn:schemas-sony-com:service:IRCC:1">
      <IRCCCode>$ircc</IRCCCode>
    </u:X_SendIRCC>
  </s:Body>
</s:Envelope>''';

      final res = await http
          .post(
            Uri.parse('http://${device.ipAddress}/sony/IRCC'),
            headers: {
              'Content-Type': 'text/xml; charset=utf-8',
              'SOAPACTION': '"urn:schemas-sony-com:service:IRCC:1#X_SendIRCC"',
              'X-Auth-PSK': _psk,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 3));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> sendRestCommand(String method, List<dynamic> params) async {
    try {
      final body = jsonEncode({
        'method': method,
        'params': params,
        'id': 1,
        'version': '1.0',
      });
      final res = await http
          .post(
            Uri.parse('$_base/system'),
            headers: {
              'Content-Type': 'application/json',
              'X-Auth-PSK': _psk,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 3));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> launchApp(String appUri) async {
    try {
      final body = jsonEncode({
        'method': 'setActiveApp',
        'params': [
          {'uri': appUri}
        ],
        'id': 1,
        'version': '1.0',
      });
      final res = await http
          .post(
            Uri.parse('$_base/appControl'),
            headers: {
              'Content-Type': 'application/json',
              'X-Auth-PSK': _psk,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Sony Bravia IRCC codes (subset of common buttons)
  String? _toIrccCode(RemoteKey key) => const {
    RemoteKey.power: 'AAAAAQAAAAEAAAAVAw==',
    RemoteKey.home: 'AAAAAQAAAAEAAABgAw==',
    RemoteKey.back: 'AAAAAgAAAJcAAAAjAw==',
    RemoteKey.up: 'AAAAAQAAAAEAAAB0Aw==',
    RemoteKey.down: 'AAAAAQAAAAEAAAB1Aw==',
    RemoteKey.left: 'AAAAAQAAAAEAAAA0Aw==',
    RemoteKey.right: 'AAAAAQAAAAEAAAAzAw==',
    RemoteKey.ok: 'AAAAAQAAAAEAAABlAw==',
    RemoteKey.volumeUp: 'AAAAAQAAAAEAAAASAw==',
    RemoteKey.volumeDown: 'AAAAAQAAAAEAAAATAw==',
    RemoteKey.mute: 'AAAAAQAAAAEAAAAUAw==',
    RemoteKey.channelUp: 'AAAAAQAAAAEAAAAQAw==',
    RemoteKey.channelDown: 'AAAAAQAAAAEAAAARAw==',
    RemoteKey.playPause: 'AAAAAgAAAJcAAAAaAw==',
    RemoteKey.stop: 'AAAAAgAAAJcAAAAYAw==',
    RemoteKey.rewind: 'AAAAAgAAAJcAAAAbAw==',
    RemoteKey.fastForward: 'AAAAAgAAAJcAAAAcAw==',
    RemoteKey.guide: 'AAAAAgAAAKQAAAAOAw==',
    RemoteKey.info: 'AAAAAgAAAJcAAAAXAw==',
    RemoteKey.colorRed: 'AAAAAgAAAJcAAAAlAw==',
    RemoteKey.colorGreen: 'AAAAAgAAAJcAAAAmAw==',
    RemoteKey.colorYellow: 'AAAAAgAAAJcAAAAnAw==',
    RemoteKey.colorBlue: 'AAAAAgAAAJcAAAAkAw==',
  }[key];

  static const Map<String, String> streamingApps = {
    'netflix': 'com.sony.dtv.networkovideo.netflix.ceb3',
    'youtube': 'com.sony.dtv.ui.youtubeapp.youtube',
    'disneyPlus': 'com.sony.dtv.networkovideo.disneyplus',
    'primevideo': 'com.sony.dtv.networkovideo.amazonvideo.ceb',
  };
}
