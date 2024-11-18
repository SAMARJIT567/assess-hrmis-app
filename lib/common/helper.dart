import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pretty_logger/pretty_logger.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:gmda_hr/routes/routes.dart';

class Helper {
  String formatTime(TimeOfDay timeOfDay) {
    int hour = timeOfDay.hour;
    int minute = timeOfDay.minute;

    String formattedHour = hour.toString().padLeft(2, '0');
    String formattedMinute = minute.toString().padLeft(2, '0');

    return '$formattedHour:$formattedMinute';
  }

  List<String>? getPropertyList(
      Map<String, dynamic> json, String propertyName) {
    if (json[propertyName] != null) {
      dynamic value = json[propertyName];
      if (value is List) {
        return value.map((item) => item.toString()).toList();
      } else {
        return [value.toString()];
      }
    }
    return null;
  }

  Future<Position?> getLocation() async {
    var status = await Permission.location.request();

    PLog.info("permission request: $status");
    if (status.isGranted) {
      try {
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10, // You can adjust this value as needed
          ),
        );
        return position;
      } catch (e) {
        PLog.error("location exception $e");
        return Position(
          latitude: 0.0,
          longitude: 0.0,
          timestamp: DateTime.now(),
          accuracy: 0.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
          floor: null,
          isMocked: true,
        );
      }
    }

    return Position(
      latitude: 0.0,
      longitude: 0.0,
      timestamp: DateTime.now(),
      accuracy: 0.0,
      altitude: 0.0,
      altitudeAccuracy: 0.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
      floor: null,
      isMocked: true,
    );
  }

  static void navigateWithFadeTransition(
    BuildContext context,
    String routeName,
    dynamic arguments,
  ) {
    Navigator.push(
      context,
      FadePageRoute(
        page: AppRoutes.routes[routeName]!(context),
        arguments: arguments,
      ),
    );
  }

  static String getMonthName(int index) {
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return monthNames[index];
  }
}
