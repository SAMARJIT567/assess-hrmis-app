import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:permission_handler/permission_handler.dart';
import 'services/services.dart';
import 'routes/routes.dart';
import 'ui/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  ApiBaseHelper.setupDio();

  // Request location permission
  // await _requestLocationPermission();

  runApp(const MainApp());
}

// Future<void> _requestLocationPermission() async {
//   var status = await Permission.location.request();
//   if (status.isDenied) {
//     // If the user denied the permission, you can show a dialog or a message
//     // explaining why the permission is needed.
//   } else if (status.isPermanentlyDenied) {
//     // If the user has permanently denied the permission, you can open the app settings
//     // openAppSettings();
//   }
// }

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
