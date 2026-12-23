import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_options.dart';
import 'services/services.dart';
import 'routes/routes.dart';
import 'controllers/controllers.dart';
import 'ui/ui.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

Future<void> main() async {
  // WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  ApiBaseHelper.setupDio();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );



  if(!kIsWeb) {
  
    // Initialize Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

    // Optional: Enable crash reporting
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  }
  // Request necessary permissions
  await _requestPermissions();

  runApp(const MainApp());
}

/// Request location and camera permissions
Future<void> _requestPermissions() async {

  // FirebaseCrashlytics.instance.crash();
  // throw Exception();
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => SettingsController()),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settingsController, child) {
          TextTheme textTheme = createTextTheme(context, "Poppins", "Poppins");
          MaterialTheme materialTheme = MaterialTheme(textTheme);

          return MaterialApp(
            title: 'ASSEB HR',
            debugShowCheckedModeBanner: false,
            theme: materialTheme.light().copyWith(
                  brightness: Brightness.light,
                ),
            darkTheme: materialTheme.dark().copyWith(
                  brightness: Brightness.dark,
                ),
            themeMode: settingsController.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            initialRoute: AppRoutes.home,
            routes: AppRoutes.routes,
            onGenerateRoute: (settings) {
              return FadePageRoute(
                  page: AppRoutes.routes[settings.name]!(context));
            },
          );
        },
      ),
    );
  }
}
