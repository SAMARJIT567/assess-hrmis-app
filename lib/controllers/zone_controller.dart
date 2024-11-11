import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:dio/dio.dart';
import 'package:camera/camera.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:gmda_hr/screens/camera_preview_screen.dart'; // Import the new screen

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

  Future<void> submitAttendance(BuildContext context) async {
    if (_currentZone == null || _currentLocation == null) return;

    // Check camera permission
    var cameraStatus = await Permission.camera.request();
    if (cameraStatus.isDenied) {
      debugPrint('Camera permission denied');
      return;
    }

    // Initialize the camera
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      debugPrint('No cameras available');
      return; // Handle the error appropriately, e.g., show a message to the user
    }
    final firstCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras
          .first, // Fallback to the first camera if no front camera is found
    );

    // Navigate to the camera preview screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraPreviewScreen(
          camera: firstCamera,
          onImageCaptured: (imagePath) async {
            // Get IMEI number
            String? imei = await _getImei();

            // Get Wi-Fi information
            final info = NetworkInfo();
            String? ssid = await info.getWifiName() ?? '';
            String? bssid = await info.getWifiBSSID() ?? '';

            // Send the data
            await _sendAttendanceData(imagePath, _currentLocation!, imei, ssid,
                bssid, _currentZone!.id);

            // Show snackbar on success
          },
        ),
      ),
    );
  }

  Future<String?> _getImei() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String? imei;
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      imei = androidInfo.id; // Use id as a unique identifier
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      imei = iosInfo.identifierForVendor; // Use identifierForVendor for iOS
    }
    return imei ?? '';
  }

  Future<void> _sendAttendanceData(String imagePath, Position location,
      String? imei, String ssid, String bssid, int zoneId) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(imagePath),
        'latitude': location.latitude,
        'longitude': location.longitude,
        'imei': imei,
        'ssid': ssid,
        'bssid': bssid,
        'zone_id': zoneId,
        'timestamp': DateTime.now().toIso8601String(),
      });

      final response = await ApiBaseHelper.postMultipart(
        '${dotenv.env['LEAVE_APP']}${dotenv.env['SUBMIT_ATTENDANCE']}',
        formData,
      );

      if (response.statusCode == 200) {
        // Handle success response
        print('Attendance submitted successfully');
      } else {
        // Handle error response
        print('Failed to submit attendance: ${response.data}');
      }
    } catch (e) {
      print('Error sending attendance data: $e');
    }
  }
}
