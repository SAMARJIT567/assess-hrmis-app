import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceService {
  static Future<String> getDeviceId() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    // Flutter Web
    if (kIsWeb) {
      final webInfo = await deviceInfo.webBrowserInfo;

      return '${webInfo.browserName.name}_${webInfo.userAgent ?? "Unknown"}';
    }

    // Android
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;

      // Prefer androidId if available in your package version.
      // Otherwise use id as a fallback.
      return androidInfo.id;
    }

    // iOS
    if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor ?? '';
    }

    return '';
  }
}