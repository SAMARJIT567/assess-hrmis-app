import 'package:flutter/material.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/routes/routes.dart';
import 'package:dio/dio.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _email;
  String? _password;
  ApiCallStatus apiStatus = ApiCallStatus.success;

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        apiStatus = ApiCallStatus.loading;
      });

      try {
        final response = await ApiBaseHelper.post(
          'login', // Replace with your actual login endpoint
          FormData.fromMap({
            'email': _email,
            'password': _password,
          }),
        );

        if (response.statusCode == 200) {
          // Handle successful login
          final token =
              response.data['token']; // Adjust based on your API response
          await SessionManagerServcie().saveAuthToken(token); // Save the token

          setState(() {
            apiStatus = ApiCallStatus.success;
          });

          // Navigate to the home screen
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        } else {
          // Handle error response
          setState(() {
            apiStatus = ApiCallStatus.error;
          });
        }
      } on DioException catch (e) {
        // Handle Dio exceptions
        setState(() {
          apiStatus = ApiCallStatus.error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ApiHandleUiWidget(
      successWidget: Scaffold(
        appBar: AppBar(
          title: const Text('Login'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _email = value;
                  },
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _password = value;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _login,
                  child: const Text('Login'),
                ),
              ],
            ),
          ),
        ),
      ),
      apiCallStatus: apiStatus,
    );
  }
}
