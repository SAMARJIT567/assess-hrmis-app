import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pretty_logger/pretty_logger.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:gmda_hr/routes/routes.dart';
import 'dart:math' as math;
import 'package:geocoding/geocoding.dart' as geocoding;

class Helper {
  
  /// Requests location permission and returns the current position of the device.
  ///
  /// If permission is granted, it will return the position of the device.
  /// If permission is denied, it will return a [Position] with all values set to 0 and isMocked set to true.
  ///
  /// The [LocationSettings] used to request the position have the following values:
  /// - [LocationAccuracy.high] to get the most accurate position possible.
  /// - [distanceFilter] set to 10 meters to request a new position if the device moves more than 10 meters.
  ///
  /// If an exception occurs while requesting the position, it will return a [Position] with all values set to 0 and isMocked set to true.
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

  /// Navigate to a route with a fade transition.
  ///
  /// This function pushes a new route onto the navigator that most tightly encloses the given [context].
  ///
  /// The new route is defined by the [routeName], which should be a key in the [AppRoutes.routes] map.
  ///
  /// The [arguments] are passed to the new route.
  ///
  /// The transition is a fade transition.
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

  /// Returns the name of the month given by [index].
  ///
  /// [index] must be between 0 (inclusive) and 11 (inclusive).
  ///
  /// The month names are in English and are in the order of the Gregorian calendar.
  ///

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

  /// Returns the corresponding integer value for a given day of the week.
  ///
  /// The function takes a [day] as input, which should be the name of the day
  /// in string format (e.g., 'Monday', 'Tuesday', etc.). It returns the integer
  /// value representing the day of the week according to Dart's [DateTime] class.
  ///
  /// If the provided [day] does not match any of the recognized day names, the
  /// function defaults to returning the integer value for Sunday.
  int getWeekendDayFromString(String day) {
    switch (day) {
      case 'Monday':
        return DateTime.monday;
      case 'Tuesday':
        return DateTime.tuesday;
      case 'Wednesday':
        return DateTime.wednesday;
      case 'Thursday':
        return DateTime.thursday;
      case 'Friday':
        return DateTime.friday;
      case 'Saturday':
        return DateTime.saturday;
      default:
        return DateTime.sunday;
    }
  }

  /// Converts a given [weekend] string to the corresponding list of integers
  /// representing the day of the week according to Dart's [DateTime] class.
  ///
  /// The function takes a [weekend] string as input, which should be the name of
  /// the day in string format (e.g., 'Monday', 'Tuesday', etc.). It returns a
  /// list of integers representing the day of the week according to Dart's
  /// [DateTime] class. If the provided [weekend] does not match any of the
  /// recognized day names, the function defaults to returning the integer value
  /// for Sunday.
  ///
  /// The returned list always contains a single integer.
  List<int> convertWeekendStringToDayNumbers(String weekend) {
    switch (weekend) {
      case "Monday":
        return [DateTime.monday];
      case "Tuesday":
        return [DateTime.tuesday];
      case "Wednesday":
        return [DateTime.wednesday];
      case "Thursday":
        return [DateTime.thursday];
      case "Friday":
        return [DateTime.friday];
      case "Saturday":
        return [DateTime.saturday];
      default:
        return [DateTime.sunday];
    }
  }

  /// Generates a random default avatar URL using DiceBear API
  ///
  /// Takes an optional [name] parameter as base seed.
  /// Takes an optional [gender] parameter to influence avatar generation.
  /// Returns a URL string for a random avatar image.
  static String getDefaultAvatarUrl(String? name, {String? gender}) {
    final random = math.Random();
    final randomSeed = '${name ?? 'default'}_${random.nextInt(10000)}';
    final genderQuery = gender != null 
      ? '&sex=${gender.toLowerCase() == 'female' ? 'female' : 'male'}' 
      : '';
    return 'https://api.dicebear.com/7.x/avataaars/png?seed=${Uri.encodeComponent(randomSeed)}$genderQuery&backgroundColor=b6e3f4,c0aede,d1d4f9&radius=50';
  }

  /// Fetches the location name for given coordinates
  ///
  /// Returns the most specific location name available:
  /// 1. Locality (city/town)
  /// 2. Sublocality 
  /// 3. Name
  /// 4. 'Unknown Location' if no name is found
  Future<String?> getLocationName(Position position) async {
    try {
      List<geocoding.Placemark> placemarks = await geocoding.placemarkFromCoordinates(
        position.latitude, 
        position.longitude
      );

      // PLog.info("Fetched location name: ${placemarks ?? 'Unknown Location'}");

      if (placemarks.isNotEmpty) {
        geocoding.Placemark place = placemarks[0];
        return '${place.street}, ${place.locality}, ${place.subLocality}, ${place.subAdministrativeArea} , ${place.administrativeArea}, ${place.country}' ?? 'Unknown Location';
      }
      return null;
    } catch (e) {
      PLog.error("Error fetching location name: $e");
      return null;
    }
  }
}
