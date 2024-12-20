import 'dart:convert';

class LatLng {
  final double lat;
  final double lng;

  LatLng({required this.lat, required this.lng});

  factory LatLng.fromJson(Map<String, dynamic> json) {
    return LatLng(
      lat: json['lat'] as double,
      lng: json['lng'] as double,
    );
  }
}

class Zone {
  final int id;
  final String name;
  final List<LatLng> coordinates;
  final String status;
  final String ssid;
  final String bssid;
  final String wifiCheck;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  Zone({
    required this.id,
    required this.name,
    required this.coordinates,
    required this.status,
    required this.ssid,
    required this.bssid,
    required this.wifiCheck,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory Zone.fromJson(Map<String, dynamic> json) {
    List<dynamic> coordinatesJson = List<dynamic>.from(
      json['coordinates'] is String
          ? jsonDecode(json['coordinates'])
          : json['coordinates'],
    );

    return Zone(
      id: json['id'],
      name: json['name'],
      coordinates: coordinatesJson
          .map((coord) => LatLng.fromJson(coord as Map<String, dynamic>))
          .toList(),
      status: json['status'],
      ssid: json['ssid'],
      bssid: json['bssid'],
      wifiCheck: json['wifi_check'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
    );
  }
}
