import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:dio/dio.dart';

class ZoneController extends ChangeNotifier {
  ApiCallStatus _apiStatus = ApiCallStatus.loading;
  List<Zone> _zones = [];
  Position? _currentLocation;
  Zone? _currentZone;
  Timer? _locationTimer;

  ApiCallStatus get apiStatus => _apiStatus;
  List<Zone> get zones => _zones;
  Position? get currentLocation => _currentLocation;
  Zone? get currentZone => _currentZone;

  ZoneController() {
    _startLocationTracking();
  }

  void _startLocationTracking() {
    _locationTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      await _updateLocation();
    });
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchZones() async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();
    try {
      final response = await ApiBaseHelper.get(
        '${dotenv.env['LEAVE_APP']}${dotenv.env['ZONES']}',
      );

      if (response.statusCode == 200) {
        final List<dynamic> zonesData = response.data['zones'];
        _zones = zonesData.map((json) => Zone.fromJson(json)).toList();
        _apiStatus = ApiCallStatus.success;
      } else {
        _apiStatus = ApiCallStatus.error;
      }
    } on DioException catch (error) {
      switch (error.type) {
        case DioExceptionType.connectionError:
          _apiStatus = ApiCallStatus.networkError;
          break;
        default:
          _apiStatus = ApiCallStatus.error;
      }
    }
    notifyListeners();
  }

  Future<void> _updateLocation() async {
    try {
      Position? position = await Helper().getLocation();
      if (position != null) {
        _currentLocation = position;
        _checkZones();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating location: $e');
    }
  }

  void _checkZones() {
    if (_currentLocation == null) return;

    for (var zone in _zones) {
      if (_isPointInPolygon(
        LatLng(
            lat: _currentLocation!.latitude, lng: _currentLocation!.longitude),
        zone.coordinates,
      )) {
        if (_currentZone?.id != zone.id) {
          _currentZone = zone;
          notifyListeners();
        }
        return;
      }
    }
    _currentZone = null;
    notifyListeners();
  }

  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    bool isInside = false;
    int j = polygon.length - 1;

    for (int i = 0; i < polygon.length; i++) {
      if (polygon[i].lng < point.lng && polygon[j].lng >= point.lng ||
          polygon[j].lng < point.lng && polygon[i].lng >= point.lng) {
        if (polygon[i].lat +
                (point.lng - polygon[i].lng) /
                    (polygon[j].lng - polygon[i].lng) *
                    (polygon[j].lat - polygon[i].lat) <
            point.lat) {
          isInside = !isInside;
        }
      }
      j = i;
    }
    return isInside;
  }
}
