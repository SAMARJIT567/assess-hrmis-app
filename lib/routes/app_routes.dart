import 'package:flutter/material.dart';
import 'package:gmda_hr/screens/screens.dart';

class AppRoutes {
  static const String home = "/";
  static const String login = "/login";
  static const String leave = "/leave";
  static const String zoneMap = "/zone-map";
  static const String attendance = "/attendance";

  static final Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginScreen(),
    home: (context) => const HomeScreen(),
    leave: (context) => const LeaveScreen(),
    zoneMap: (context) => const ZoneMapScreen(),
    attendance: (context) => const AttendanceScreen(),
  };
}
