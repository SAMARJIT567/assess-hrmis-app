import 'dart:math' show min;
import 'dart:async';
import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:pretty_logger/pretty_logger.dart';
import 'package:image/image.dart' as img;
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';
import 'package:camera/camera.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:gmda_hr/services/device_service.dart';
import 'package:gmda_hr/screens/screens.dart';

class ZoneController extends ChangeNotifier {
  ApiCallStatus _apiStatus = ApiCallStatus.loading;
  List<Zone> _zones = [];
  Position? _currentLocation;
  Zone? _currentZone;
  Timer? _locationTimer;
  double? _distanceToClosestZone;

  ApiCallStatus get apiStatus => _apiStatus;
  List<Zone> get zones => _zones;
  Position? get currentLocation => _currentLocation;
  Zone? get currentZone => _currentZone;

  double? get distanceToClosestZone => _distanceToClosestZone;

  String _noZoneRequired = "no";
  String get noZoneRequired => _noZoneRequired;

  String? _currentLocationName;
  String? get currentLocationName => _currentLocationName;

  ZoneController(BuildContext context) {
    _startLocationTracking(context);
  }

  /// Starts a periodic timer that updates the user's current location every 10
  /// seconds. The timer is cancelled when the widget is disposed.
  ///
  /// The [context] is used to show a dialog if the user's mock location is enabled.
  ///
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

  /// Fetches the list of zones from the API and updates the [_zones] list.
  ///
  /// This function sets the [ApiCallStatus] to [ApiCallStatus.loading] and sends a GET
  /// request to the zones API endpoint. If the request is successful, it updates the
  /// [_zones] list with the fetched data and sets the [ApiCallStatus] to
  /// [ApiCallStatus.success]. If the request fails, it sets the [ApiCallStatus] to
  /// [ApiCallStatus.error] or [ApiCallStatus.networkError] based on the type of error.
  /// The listeners are notified after the API call's completion.
  Future<void> fetchZones() async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();
    try {
      final response = await ApiBaseHelper.get(
        '${dotenv.env['LEAVE_APP']}${dotenv.env['ZONES']}',
      );

      if (response.statusCode == 200) {
        final List<dynamic> zonesData = response.data['zones'];
        // final _noZoneRequired = response.data['no_zone_required'];
        _noZoneRequired = response.data['no_zone_required'] ?? "no";

        PLog.info("no zone required: $_noZoneRequired");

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

  /// Periodically updates the user's location and checks if the user is in a
  /// particular zone.
  ///
  /// This function is called every 10 seconds by the [_locationTimer]. It first
  /// checks if the mock location is enabled. If it is, it shows an alert dialog
  /// asking the user to disable mock location. If mock location is not enabled,
  /// it requests the user's current location using the [Helper.getLocation]
  /// function. If the location is successfully retrieved, it updates the
  /// [_currentLocation] and calls [_checkZones] to check if the user is in a
  /// particular zone. Finally, it notifies the listeners of the location change.
  ///
  /// This function is intended to be called by the [_locationTimer] only and
  /// should not be called manually.
  ///
  /// The [context] is used to show a dialog if the user's mock location is enabled.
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
              content: const Text('Please disable mock location/fake GPS app.'),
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
        _updateDistanceToClosestZone();
        _currentLocationName = await Helper().getLocationName(position);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating location: $e');
    }
  }

  /// Checks if the user is in a particular zone.
  ///
  /// This function takes the [_currentLocation] and checks if it is inside any of
  /// the [_zones]. If the user is inside a zone, it updates the [_currentZone]
  /// and notifies the listeners. If the user is not in any zone, it sets the
  /// [_currentZone] to null and notifies the listeners.
  ///
  /// This function is intended to be called by the [_locationTimer] only and
  /// should not be called manually.
  ///
  /// The [context] is used to show a dialog if the user's bssid does not match
  /// the zone's bssid.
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
          String? bssid =  '';

          if(kIsWeb) {
            bssid = '';
          } else {
            bssid = await info.getWifiBSSID() ?? '';
          }

          PLog.info("user ssid $bssid zone bssid: ${zone.bssid}");

          if (_currentZone!.wifiCheck == "Yes" && bssid != zone.bssid) {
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

  /// Check if a given point is inside a given polygon.
  ///
  /// Uses the "ray casting" algorithm to check if the point is inside the polygon.
  /// This algorithm works by casting a ray from the point to the right and counting
  /// the number of times the ray intersects with the edges of the polygon. If the
  /// number of intersections is odd, the point is inside the polygon. If the number
  /// of intersections is even, the point is outside the polygon.
  ///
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

  /// Submits attendance data to the server.
  ///
  /// This function first checks if the user is connected to the office Wi-Fi
  /// and if the camera permission is granted. If either of these conditions
  /// is not met, it returns an error.
  ///
  /// Then, it navigates to the camera preview screen and waits for the user
  /// to take a photo. The photo is then compressed and sent to the server
  /// along with the user's location, IMEI number, Wi-Fi information, and the
  /// current zone's ID.
  ///
  /// The function returns the result of the server request. If the request
  /// is successful, it returns [AttendanceResult.success]. Otherwise, it
  /// returns [AttendanceResult.error] with an appropriate error message.
  // Future<AttendanceResult> submitAttendance(BuildContext context) async {
  //   // need to check wifi also

  //   final info = NetworkInfo();
    
  //   String? bssid =  '';

  //         if(kIsWeb) {
  //           bssid = '';
  //         } else {
  //           bssid = await info.getWifiBSSID() ?? '';
  //         }

  //   PLog.info("user ssid $bssid zone bssid: ${_currentZone?.bssid}");
  //   if (_currentZone?.wifiCheck == "Yes" && bssid != _currentZone?.bssid) {
  //     // Show a popup if the bssid does not match
  //     _showWifiPopup(context);
  //     return AttendanceResult.error('Not connected to Office Wi-Fi');
  //   }

  //   if (_noZoneRequired == "no") {
  //     if (_currentZone == null || _currentLocation == null) {
  //       return AttendanceResult.error(
  //           'Current zone or location is not available.');
  //     }
  //   }

  //   // Check camera permission
  //   var cameraStatus = await Permission.camera.request();
  //   if (cameraStatus.isDenied) {
  //     return AttendanceResult.error('Camera permission denied');
  //   }

  //   // Initialize the camera
  //   final cameras = await availableCameras();
  //   if (cameras.isEmpty) {
  //     return AttendanceResult.error('No cameras available');
  //   }
  //   final firstCamera = cameras.firstWhere(
  //     (camera) => camera.lensDirection == CameraLensDirection.front,
  //     orElse: () => cameras.first,
  //   );

  //   // Navigate to the camera preview screen and wait for the result
  //   final result = await Navigator.push<AttendanceResult>(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => CameraPreviewScreen(
  //         camera: firstCamera,
  //         onImageCaptured: (imagePath) async {
  //           // Get IMEI number
  //           String? imei = await _getImei();

  //           // Get Wi-Fi information
  //           final info = NetworkInfo();
  //           String? ssid = "";
         

  //           String? bssid =  '';

  //         if(kIsWeb) {
  //           bssid = '';
  //           ssid = '';
  //         } else {
  //           bssid = await info.getWifiBSSID() ?? '';
  //           await info.getWifiName() ?? '';
  //         }

  //           // Compress the image
  //           final compressedImagePath = await _compressImage(imagePath);

  //           // Send the data and return the result
  //           return await _sendAttendanceData(compressedImagePath,
  //               _currentLocation!, imei, ssid, bssid, _currentZone?.id ?? 0);
  //         },
  //       ),
  //     ),
  //   );

  //   // Check the result after returning from the camera screen
  //   return result ?? AttendanceResult.error('Image capture not successful');
  // }

    Future<AttendanceResult> submitAttendance(BuildContext context) async {
    // need to check wifi also
    final info = NetworkInfo();
    
    String? bssid = '';
    if (!kIsWeb) {
      bssid = await info.getWifiBSSID() ?? '';
    }

    PLog.info("user ssid $bssid zone bssid: ${_currentZone?.bssid}");
    if (_currentZone?.wifiCheck == "Yes" && bssid != _currentZone?.bssid) {
      // Show a popup if the bssid does not match
      _showWifiPopup(context);
      return AttendanceResult.error('Not connected to Office Wi-Fi');
    }

    if (_noZoneRequired == "no") {
      if (_currentZone == null || _currentLocation == null) {
        return AttendanceResult.error(
            'Current zone or location is not available.');
      }
    }

    // Web platform: submit attendance without image
    if (kIsWeb) {
      return await _sendAttendanceData(
        '', // Empty image path for web
        _currentLocation!,
        '', // Empty IMEI for web
        '', // Empty SSID
        '', // Empty BSSID
        _currentZone?.id ?? 0
      );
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
            String? ssid = "";
            String? bssid = await info.getWifiBSSID() ?? '';

            // Compress the image
            final compressedImagePath = await _compressImage(imagePath);

            // Send the data and return the result
            return await _sendAttendanceData(compressedImagePath,
                _currentLocation!, imei, ssid, bssid, _currentZone?.id ?? 0);
          },
        ),
      ),
    );

    // Check the result after returning from the camera screen
    return result ?? AttendanceResult.error('Image capture not successful');
  }

  /// Compress an image file to a smaller size.
  ///
  /// This function takes the path of an image file as input, loads the image,
  /// resizes it to a width of 800 (optional), encodes it to JPEG format with
  /// a quality of 85, and saves the compressed image to a new file. The path
  /// of the compressed image file is returned as the result.
  ///
  /// The input image file is not modified.
  ///
  /// Args:
  ///   [imagePath]: The path of the image file to be compressed.
  ///
  /// Returns:
  ///   The path of the compressed image file.
  ///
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

  /// Retrieves the IMEI or device identifier.
  ///
  /// On Android, it fetches the device ID, and on iOS, it fetches the identifierForVendor.
  /// Returns an empty string if the identifier is not available.
  Future<String?> _getImei() async {

    if (kIsWeb) {
      return '';
    }

    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String? imei;
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      imei = androidInfo.id;
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      imei = iosInfo.identifierForVendor;
    }
    return imei ?? '';
  }

  /// Submits attendance data to the server.
  ///
  /// [imagePath]: The path of the compressed image file.
  /// [location]: The user's current location.
  /// [imei]: The user's device IMEI or identifier.
  /// [ssid]: The user's current Wi-Fi SSID.
  /// [bssid]: The user's current Wi-Fi BSSID.
  /// [zoneId]: The ID of the zone the user is currently in.
  ///
  /// Returns:
  ///   An [AttendanceResult] indicating the result of the request.
  ///   If the request is successful, [AttendanceResult.success] is returned.
  ///   Otherwise, [AttendanceResult.error] is returned with an appropriate error message.
  // Future<AttendanceResult> _sendAttendanceData(
  //     String imagePath,
  //     Position location,
  //     String? imei,
  //     String ssid,
  //     String bssid,
  //     int zoneId) async {
  //   try {
  //     final formData = FormData.fromMap({
  //       'image': await MultipartFile.fromFile(imagePath),
  //       'latitude': location.latitude,
  //       'longitude': location.longitude,
  //       'imei': imei,
  //       'ssid': ssid,
  //       'bssid': bssid,
  //       'zone_id': zoneId,
  //       'timestamp': DateTime.now().toIso8601String(),
  //     });

  //     final response = await ApiBaseHelper.postMultipart(
  //       '${dotenv.env['LEAVE_APP']}${dotenv.env['SUBMIT_ATTENDANCE']}',
  //       formData,
  //     );

  //     if (response.statusCode == 200) {
  //       return AttendanceResult.success();
  //     } else {
  //       return AttendanceResult.error(
  //           'Failed to submit attendance: ${response.data}');
  //     }
  //   } on DioException catch (error) {
  //     String errorMessage = 'Error sending attendance data';
  //     switch (error.type) {
  //       case DioExceptionType.connectionError:
  //         errorMessage =
  //             'Connection error. Please check your internet connection.';
  //         break;
  //       case DioExceptionType.badResponse:
  //         errorMessage = 'Received invalid response from the server.';
  //         break;
  //       default:
  //         errorMessage = 'An unexpected error occurred';
  //     }
  //     return AttendanceResult.error(errorMessage);
  //   } catch (e) {
  //     PLog.error(e.toString());
  //     return AttendanceResult.error('Something went wrong!');
  //   }
  // }

  // Future<AttendanceResult> _sendAttendanceData(
  //     String imagePath,
  //     Position location,
  //     String? imei,
  //     String ssid,
  //     String bssid,
  //     int zoneId) async {
  //   try {
  //     FormData formData;

  //     final String? deviceId = kIsWeb
  //     ? null
  //     : await DeviceService.getDeviceId();
  //     // Different handling for web and mobile platforms
  //     if (kIsWeb) {
  //       // For web, create FormData without file
  //       formData = FormData.fromMap({
  //         'latitude': location.latitude,
  //         'longitude': location.longitude,
  //         'imei': imei ?? '',
  //         'ssid': ssid,
  //         'bssid': bssid,
  //         'zone_id': zoneId,
  //         'device_id': deviceId,
  //         'is_web': kIsWeb ? 1 : 0,
  //         'timestamp': DateTime.now().toIso8601String(),
  //       });
  //     } else {
  //       // For mobile, include the image file
  //       formData = FormData.fromMap({
  //         'image': await MultipartFile.fromFile(imagePath),
  //         'latitude': location.latitude,
  //         'longitude': location.longitude,
  //         'imei': imei,
  //         'ssid': ssid,
  //         'bssid': bssid,
  //         'zone_id': zoneId,
  //         'device_id': deviceId,
  //         'is_web': kIsWeb ? 1 : 0,
  //         'timestamp': DateTime.now().toIso8601String(),
  //       });
  //     }

  //     final response = await ApiBaseHelper.postMultipart(
  //       '${dotenv.env['LEAVE_APP']}${dotenv.env['SUBMIT_ATTENDANCE']}',
  //       formData,
  //     );

  //     //print("Response Data: ${response.data}");

  //     if (response.statusCode == 200) {
  //       final int statusCode = response.data['status_code'] ?? 0;
  //       final String message =
  //           response.data['message'] ?? 'Unknown response';

  //       if (statusCode == 1) {
  //         return AttendanceResult.success(message);
  //       } else {
  //         return AttendanceResult.error(message);
  //       }

  //     } else {

  //       return AttendanceResult.error(
  //         'Failed to submit attendance: ${response.data}',
  //       );

  //     }
  //     } on DioException catch (error) {
  //       PLog.error('Dio Error Type: ${error.type}');
  //       PLog.error('Dio Status Code: ${error.response?.statusCode}');
  //       PLog.error('Dio Response: ${error.response?.data}');

  //       String errorMessage = 'Error sending attendance data';

  //       switch (error.type) {
  //         case DioExceptionType.connectionError:
  //           errorMessage =
  //               'Connection error. Please check your internet connection.';
  //           break;

  //         case DioExceptionType.connectionTimeout:
  //         case DioExceptionType.sendTimeout:
  //         case DioExceptionType.receiveTimeout:
  //           errorMessage =
  //               'Request timed out. Please check your internet connection.';
  //           break;

  //         case DioExceptionType.badResponse:
  //           final responseData = error.response?.data;

  //           if (responseData is Map<String, dynamic>) {
  //             errorMessage =
  //                 responseData['message']?.toString() ??
  //                 'Server returned an error.';
  //           } else {
  //             errorMessage = 'Server returned an error.';
  //           }
  //           break;

  //         case DioExceptionType.cancel:
  //           errorMessage = 'Attendance submission was cancelled.';
  //           break;

  //         default:
  //           errorMessage = 'An unexpected error occurred.';
  //       }

  //       return AttendanceResult.error(errorMessage);
  //     }

  //   // } on DioException catch (error) {
  //   //   String errorMessage = 'Error sending attendance data';
  //   //   switch (error.type) {
  //   //     case DioExceptionType.connectionError:
  //   //       errorMessage =
  //   //           'Connection error. Please check your internet connection.';
  //   //       break;
  //   //     case DioExceptionType.badResponse:
  //   //       errorMessage = 'Received invalid response from the server.';
  //   //       break;
  //   //     default:
  //   //       errorMessage = 'An unexpected error occurred';
  //   //   }
  //   //   return AttendanceResult.error(errorMessage);
  //   // } catch (e) {
  //   //   PLog.error(e.toString());
  //   //   return AttendanceResult.error('Something went wrong!');
  //   // }
  // }

      Future<AttendanceResult> _sendAttendanceData(
          String imagePath,
          Position location,
          String? imei,
          String ssid,
          String bssid,
          int zoneId) async {
        try {
          FormData formData;

          // ============================================================
          // GET DEVICE ID
          // ============================================================

          final String? deviceId = kIsWeb
              ? null
              : await DeviceService.getDeviceId();

          PLog.info("Attendance Device ID: $deviceId");
          PLog.info("Attendance Is Web: ${kIsWeb ? 1 : 0}");

          // ============================================================
          // WEB
          // ============================================================

          if (kIsWeb) {
            formData = FormData.fromMap({
              'latitude': location.latitude,
              'longitude': location.longitude,
              'imei': imei ?? '',
              'ssid': ssid,
              'bssid': bssid,
              'zone_id': zoneId,

              // Web does not require device validation
              'device_id': null,
              'is_web': 1,

              'timestamp': DateTime.now().toIso8601String(),
            });
          }

          // ============================================================
          // MOBILE
          // ============================================================

          else {
            formData = FormData.fromMap({
              'image': await MultipartFile.fromFile(imagePath),
              'latitude': location.latitude,
              'longitude': location.longitude,
              'imei': imei ?? '',
              'ssid': ssid,
              'bssid': bssid,
              'zone_id': zoneId,

              // Device ID used for attendance validation
              'device_id': deviceId,
              'is_web': 0,

              'timestamp': DateTime.now().toIso8601String(),
            });
          }

          // ============================================================
          // LOG REQUEST
          // ============================================================

          PLog.info("========================================");
          PLog.info("Submitting Attendance");
          PLog.info("Device ID: $deviceId");
          PLog.info("Is Web: ${kIsWeb ? 1 : 0}");
          PLog.info("Zone ID: $zoneId");
          PLog.info("========================================");

          // ============================================================
          // API CALL
          // ============================================================

          final response = await ApiBaseHelper.postMultipart(
            '${dotenv.env['LEAVE_APP']}${dotenv.env['SUBMIT_ATTENDANCE']}',
            formData,
          );

          // ============================================================
          // SUCCESS RESPONSE - HTTP 200
          // ============================================================

          if (response.statusCode == 200) {
            PLog.info("Attendance API Response: ${response.data}");

            final dynamic responseData = response.data;

            if (responseData is Map) {
              final int statusCode =
                  int.tryParse(
                        responseData['status_code']?.toString() ?? '',
                      ) ??
                      0;

              final String message =
                  responseData['message']?.toString() ??
                  'Unknown response';

              PLog.info("Attendance Status Code: $statusCode");
              PLog.info("Attendance Message: $message");

              if (statusCode == 1) {
                return AttendanceResult.success(message);
              }

              return AttendanceResult.error(message);
            }

            return AttendanceResult.error(
              'Invalid response received from server.',
            );
          }

          // ============================================================
          // NON-200 RESPONSE
          // ============================================================

          return AttendanceResult.error(
            'Server returned HTTP ${response.statusCode}.',
          );
        }

        // ==============================================================
        // DIO EXCEPTION
        // ==============================================================

        on DioException catch (error) {

          PLog.error('DioException Type: ${error.type}');
          PLog.error('DioException Message: ${error.message}');

          final response = error.response;

          if (response != null) {

            PLog.error('HTTP Status: ${response.statusCode}');
            PLog.error('Response Data: ${response.data}');

            String message = 'Server returned an error.';

            if (response.data is Map<String, dynamic>) {
              message =
                  response.data['message']?.toString() ??
                  'Server returned an error.';
            }

            return AttendanceResult.error(message);
          }

          switch (error.type) {

            case DioExceptionType.connectionError:
              return AttendanceResult.error(
                'Connection error. Please check your internet connection.',
              );

            case DioExceptionType.connectionTimeout:
              return AttendanceResult.error(
                'Connection timed out. Please try again.',
              );

            case DioExceptionType.sendTimeout:
              return AttendanceResult.error(
                'Request timed out while sending attendance.',
              );

            case DioExceptionType.receiveTimeout:
              return AttendanceResult.error(
                'Server response timed out. Please try again.',
              );

            default:
              return AttendanceResult.error(
                'Unable to connect to the server.',
              );
          }

        } catch (e) {

          PLog.error(e.toString());

          return AttendanceResult.error(
            'Something went wrong!',
          );
        }
      }  
  /// Calculates the distance to the closest zone
  double? _calculateDistanceToClosestZone() {
    if (_currentLocation == null || _zones.isEmpty) return null;

    double minDistance = double.infinity;
    for (var zone in _zones) {
      // Calculate distance to the polygon's boundary
      double distance = _calculateDistanceToPolygon(
          LatLng(
              lat: _currentLocation!.latitude,
              lng: _currentLocation!.longitude),
          zone.coordinates);

      minDistance = min(minDistance, distance);
    }

    return minDistance == double.infinity
        ? null
        : minDistance / 1000; // Convert to kilometers
  }

  /// Calculates the distance from a point to the nearest point on a polygon
  double _calculateDistanceToPolygon(LatLng point, List<LatLng> polygon) {
    double minDistance = double.infinity;

    // Check distance to each edge of the polygon
    for (int i = 0; i < polygon.length; i++) {
      LatLng start = polygon[i];
      LatLng end = polygon[(i + 1) % polygon.length];

      double distance = _distanceToLineSegment(point, start, end);
      minDistance = min(minDistance, distance);
    }

    return minDistance;
  }

  /// Calculates the shortest distance from a point to a line segment
  double _distanceToLineSegment(LatLng point, LatLng start, LatLng end) {
    // Haversine distance calculation
    final distance =
        Geolocator.distanceBetween(point.lat, point.lng, start.lat, start.lng);

    return distance;
  }

  /// Updates the distance to the closest zone
  void _updateDistanceToClosestZone() {
    _distanceToClosestZone = _calculateDistanceToClosestZone();
  }
}

// class AttendanceResult {
//   final bool success;
//   final String message;

//   AttendanceResult.success()
//       : success = true,
//         message = 'Attendance submitted successfully1111';

//   AttendanceResult.error(this.message) : success = false;
// }

class AttendanceResult {
  final bool success;
  final String message;
  final int statusCode;

  AttendanceResult.success(this.message, {this.statusCode = 1})
      : success = true;

  AttendanceResult.error(this.message, {this.statusCode = 0})
      : success = false;
}
