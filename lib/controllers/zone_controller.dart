import 'dart:async';
import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:dio/dio.dart';
import 'package:camera/camera.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:gmda_hr/screens/screens.dart';
import 'package:pretty_logger/pretty_logger.dart'; // Import the new screen
import 'package:image/image.dart' as img;
import 'package:url_launcher/url_launcher.dart';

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

  ZoneController(BuildContext context) {
    _startLocationTracking(context);
  }

  void _startLocationTracking(BuildContext context) {
    _locationTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      await _updateLocation(context);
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

  Future<void> _updateLocation(BuildContext context) async {
    try {
      // Check if mock location is enabled might not work in iOS.
      Position positionMock = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (positionMock.isMocked) {
        // Show alert dialog for mock location
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Mock Location Detected'),
              content: const Text(
                  'Please disable mock location/fake GPS app to use this feature.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (Platform.isAndroid) {
                      const intent = AndroidIntent(
                        action: 'android.settings.LOCATION_SOURCE_SETTINGS',
                      );
                      intent.launch();
                    }
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
        return;
      }

      Position? position = await Helper().getLocation();
      if (position != null) {
        _currentLocation = position;
        _checkZones(context);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating location: $e');
    }
  }

  Future<void> _checkZones(BuildContext context) async {
    if (_currentLocation == null) return;

    for (var zone in _zones) {
      if (_isPointInPolygon(
        LatLng(
            lat: _currentLocation!.latitude, lng: _currentLocation!.longitude),
        zone.coordinates,
      )) {
        if (_currentZone?.id != zone.id) {
          _currentZone = zone;
          // Check if the user's bssid matches the zone's bssid

          final info = NetworkInfo();
          String? bssid = await info.getWifiBSSID() ?? '';

          PLog.info("user ssid $bssid zone bssid: ${zone.bssid}");
          if (bssid != zone.bssid) {
            // Show a popup if the bssid does not match
            _showWifiPopup(context);
          }

          notifyListeners();
        }
        return;
      }
    }
    _currentZone = null;
    notifyListeners();
  }

  void _showWifiPopup(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Wi-Fi Connection Required'),
          content: const Text('Please connect to the office Wi-Fi.'),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                Uri uri;

                if (Platform.isAndroid) {
                  const intent = AndroidIntent(
                    action: 'android.settings.WIFI_SETTINGS',
                  );
                  await intent.launch();
                } else if (Platform.isIOS) {
                  // iOS: Open general settings as Wi-Fi settings cannot be accessed directly
                  uri = Uri.parse('app-settings:');
                  if (!await launchUrl(uri)) {
                    debugPrint('Unable to open iOS settings.');
                  }
                } else {
                  debugPrint('Platform not supported for opening settings.');
                }

                // Attempt to launch the final URI if set
                // if (uri != null && await canLaunchUrl(uri)) {
                //   await launchUrl(uri);
                // } else {
                //   debugPrint('Unable to open settings on this platform.');
                // }
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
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

  Future<AttendanceResult> submitAttendance(BuildContext context) async {
    // need to check wifi also

    final info = NetworkInfo();
    String? bssid = await info.getWifiBSSID() ?? '';

    PLog.info("user ssid $bssid zone bssid: ${_currentZone?.bssid}");
    if (bssid != _currentZone?.bssid) {
      // Show a popup if the bssid does not match
      _showWifiPopup(context);
      return AttendanceResult.error('Not connected to Office Wi-Fi');
    }

    if (_currentZone == null || _currentLocation == null) {
      return AttendanceResult.error(
          'Current zone or location is not available.');
    }

    // Check camera permission
    var cameraStatus = await Permission.camera.request();
    if (cameraStatus.isDenied) {
      return AttendanceResult.error('Camera permission denied');
    }

    // Initialize the camera
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      return AttendanceResult.error('No cameras available');
    }
    final firstCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    // Navigate to the camera preview screen and wait for the result
    final result = await Navigator.push<AttendanceResult>(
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

            // Compress the image
            final compressedImagePath = await _compressImage(imagePath);

            // Send the data and return the result
            return await _sendAttendanceData(compressedImagePath,
                _currentLocation!, imei, ssid, bssid, _currentZone!.id);
          },
        ),
      ),
    );

    // Check the result after returning from the camera screen
    return result ?? AttendanceResult.error('Image capture not successful');
  }

  Future<String> _compressImage(String imagePath) async {
    // Load the image
    final imageFile = img.decodeImage(File(imagePath).readAsBytesSync());

    // Resize the image (optional, adjust width and height as needed)
    final resizedImage =
        img.copyResize(imageFile!, width: 800); // Resize to width of 800

    // Encode the image to JPEG format with a quality of 85
    final compressedImage = img.encodeJpg(resizedImage, quality: 85);

    // Save the compressed image to a new file
    final compressedImagePath = '${imagePath}_compressed.jpg';
    File(compressedImagePath).writeAsBytesSync(compressedImage);

    return compressedImagePath;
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

  Future<AttendanceResult> _sendAttendanceData(
      String imagePath,
      Position location,
      String? imei,
      String ssid,
      String bssid,
      int zoneId) async {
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
        return AttendanceResult.success();
      } else {
        return AttendanceResult.error(
            'Failed to submit attendance: ${response.data}');
      }
    } on DioException catch (error) {
      String errorMessage = 'Error sending attendance data';
      switch (error.type) {
        case DioExceptionType.connectionError:
          errorMessage =
              'Connection error. Please check your internet connection.';
          break;
        case DioExceptionType.badResponse:
          errorMessage = 'Received invalid response from the server.';
          break;
        default:
          errorMessage = 'An unexpected error occurred';
      }
      return AttendanceResult.error(errorMessage);
    } catch (e) {
      return AttendanceResult.error('Something went wrong!');
    }
  }
}

class AttendanceResult {
  final bool success;
  final String message;

  AttendanceResult.success()
      : success = true,
        message = 'Attendance submitted successfully';

  AttendanceResult.error(this.message) : success = false;
}
