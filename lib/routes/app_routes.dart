import 'package:flutter/material.dart';
import 'package:gmda_hr/screens/screens.dart';

class AppRoutes {
  static const String home = "/";
  static const String login = "/login";
  static const String leave = "/leave";
  static const String zoneMap = "/zone-map";
  static const String attendance = "/attendance";
  static const String payslip = "/payslip";
  static const String profile = "/profile";
  static const String settings = "/settings";

  static final Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginScreen(),
    home: (context) => const HomeScreen(),
    leave: (context) => const LeaveScreen(),
    zoneMap: (context) => const ZoneMapScreen(),
    attendance: (context) => const AttendanceScreen(),
    payslip: (context) => const PayslipScreen(),
    profile: (context) => const ProfileScreen(),
    settings: (context) => const SettingsScreen(),
  };
}
