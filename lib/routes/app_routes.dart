import 'package:flutter/material.dart';
import 'package:gmda_hr/screens/screens.dart';

class AppRoutes {
  static const String home = "/";
  static const String login = "/login";

  static final Map<String, WidgetBuilder> routes = {
    home: (context) => const HomeScreen(),
    login: (context) => const LoginScreen(),
  };
}
