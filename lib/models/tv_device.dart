import 'package:flutter/material.dart';

enum TvBrand {
  samsung,
  lg,
  sony,
  roku,
  androidTv,
  appleTv,
  amazonFireTv,
  philips,
  hisense,
  tcl,
  generic,
}

enum ConnectionType { wifi, bluetooth, infrared, auto }

extension TvBrandExt on TvBrand {
  String get displayName => switch (this) {
    TvBrand.samsung => 'Samsung',
    TvBrand.lg => 'LG',
    TvBrand.sony => 'Sony',
    TvBrand.roku => 'Roku',
    TvBrand.androidTv => 'Android TV',
    TvBrand.appleTv => 'Apple TV',
    TvBrand.amazonFireTv => 'Fire TV',
    TvBrand.philips => 'Philips',
    TvBrand.hisense => 'Hisense',
    TvBrand.tcl => 'TCL',
    TvBrand.generic => 'Generic TV',
  };

  IconData get icon => switch (this) {
    TvBrand.androidTv => Icons.android,
    TvBrand.appleTv => Icons.apple,
    TvBrand.roku => Icons.tv,
    TvBrand.amazonFireTv => Icons.local_fire_department,
    _ => Icons.tv,
  };

  Color get brandColor => switch (this) {
    TvBrand.samsung => const Color(0xFF1428A0),
    TvBrand.lg => const Color(0xFFA50034),
    TvBrand.sony => const Color(0xFF000000),
    TvBrand.roku => const Color(0xFF6C1D45),
    TvBrand.androidTv => const Color(0xFF3DDC84),
    TvBrand.appleTv => const Color(0xFF555555),
    TvBrand.amazonFireTv => const Color(0xFFFF9900),
    TvBrand.philips => const Color(0xFF00529F),
    TvBrand.hisense => const Color(0xFF003087),
    TvBrand.tcl => const Color(0xFF003894),
    TvBrand.generic => const Color(0xFF444444),
  };
}

class TvDevice {
  final String id;
  final String name;
  final TvBrand brand;
  final ConnectionType connectionType;
  final String? ipAddress;
  final int? port;
  final String? macAddress;
  final bool isPaired;

  const TvDevice({
    required this.id,
    required this.name,
    required this.brand,
    required this.connectionType,
    this.ipAddress,
    this.port,
    this.macAddress,
    this.isPaired = false,
  });

  TvDevice copyWith({
    String? name,
    bool? isPaired,
    String? ipAddress,
  }) => TvDevice(
    id: id,
    name: name ?? this.name,
    brand: brand,
    connectionType: connectionType,
    ipAddress: ipAddress ?? this.ipAddress,
    port: port,
    macAddress: macAddress,
    isPaired: isPaired ?? this.isPaired,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand.name,
    'connectionType': connectionType.name,
    'ipAddress': ipAddress,
    'port': port,
    'macAddress': macAddress,
    'isPaired': isPaired,
  };

  factory TvDevice.fromJson(Map<String, dynamic> j) => TvDevice(
    id: j['id'] as String,
    name: j['name'] as String,
    brand: TvBrand.values.firstWhere((b) => b.name == j['brand'],
        orElse: () => TvBrand.generic),
    connectionType: ConnectionType.values.firstWhere(
        (c) => c.name == j['connectionType'],
        orElse: () => ConnectionType.wifi),
    ipAddress: j['ipAddress'] as String?,
    port: j['port'] as int?,
    macAddress: j['macAddress'] as String?,
    isPaired: j['isPaired'] as bool? ?? false,
  );
}
