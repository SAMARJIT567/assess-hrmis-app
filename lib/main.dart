import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:permission_handler/permission_handler.dart';
import 'services/services.dart';
import 'routes/routes.dart';
import 'ui/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  ApiBaseHelper.setupDio();

  // Request necessary permissions
  await _requestPermissions();

  runApp(const MainApp());
}

/// Request location and camera permissions
Future<void> _requestPermissions() async {
  // Request location permissions
  final locationStatus = await Permission.location.request();
  if (locationStatus != PermissionStatus.granted) {
    // Handle permission denied
    debugPrint('Location permission denied');
  }

  // Request camera permissions
  final cameraStatus = await Permission.camera.request();
  if (cameraStatus != PermissionStatus.granted) {
    // Handle permission denied
    debugPrint('Camera permission denied');
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;

    TextTheme textTheme = createTextTheme(context, "Poppins", "Poppins");
    MaterialTheme theme = MaterialTheme(textTheme);

    return MaterialApp(
      title: 'GMDA HR',
      debugShowCheckedModeBanner: false,
      theme: brightness == Brightness.light ? theme.light() : theme.dark(),
      initialRoute: AppRoutes.home,
      routes: AppRoutes.routes,
      onGenerateRoute: (settings) {
        return FadePageRoute(page: AppRoutes.routes[settings.name]!(context));
      },
    );
  }
}
