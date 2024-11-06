import 'package:flutter/material.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:gmda_hr/routes/routes.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:gmda_hr/screens/screens.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ApiCallStatus apiStatus = ApiCallStatus.loading;
  // ApiCallStatus apiStatus = ApiCallStatus.success;

  void checkSession() async {
    bool hasSession = await SessionManagerServcie().hasSession();

    if (hasSession) {
      // to to get home data with login token if false go to login

      setState(() {
        apiStatus = ApiCallStatus.success;
      });
    } else {
      // navigate to named route login
      // ignore: use_build_context_synchronously
      setState(() {
        apiStatus = ApiCallStatus.loading;
      });
      Navigator.of(context).push(
        FadePageRoute(
          page: const LoginScreen(),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    checkSession();
    // _simulateCrash();
  }

  @override
  Widget build(BuildContext context) {
    return ApiHandleUiWidget(
      successWidget: Scaffold(
        body: SingleChildScrollView(
          child: Column(children: [
            // Image.asset(
            //   "assets/images/header.png",
            //   width: double.infinity,
            //   fit: BoxFit.cover,
            // ),
            const SizedBox(height: 50),
            const Text(
              "GMDA HR",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text("Version 1.0.0"),
          ]),
        ),
      ),
      apiCallStatus: apiStatus,
    );
  }
}
