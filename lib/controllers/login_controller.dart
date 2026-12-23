import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:gmda_hr/services/device_service.dart';
import 'package:flutter/foundation.dart';

class LoginController extends ChangeNotifier {
  ApiCallStatus _apiStatus = ApiCallStatus.success;
  String? _email;
  String? _password;
  bool _obscurePassword = true;
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  ApiCallStatus get apiStatus => _apiStatus;
  bool get obscurePassword => _obscurePassword;
  

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void setEmail(String? value) {
    _email = value;
  }

  void setPassword(String? value) {
    _password = value;
  }

  /// Authenticates the user using the provided email and password.
  ///
  /// This function sets the API status to loading, then sends a POST request
  /// to the login endpoint with the user's credentials. If the login is
  /// successful, it saves the authentication token and user data, updates
  /// the API status to success, and returns a [LoginResult] with the user
  /// information. If the login fails, it sets the API status to error and
  /// returns a [LoginResult] with an error message.
  ///
  /// The function also handles different types of [DioException]s and sets
  /// the appropriate API status and error message based on the exception type.
  Future<LoginResult> login() async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();

    try {
      //final String deviceId = await DeviceService.getDeviceId();
      final String? deviceId = kIsWeb
                    ? null
                    : await DeviceService.getDeviceId();
      final response = await ApiBaseHelper.post(
                        '${dotenv.env['AUTH_APP']}${dotenv.env['LOGIN']}',
                        FormData.fromMap({
                          'email': _email,
                          'password': _password,
                          'device_id': deviceId,
                          'is_web': kIsWeb ? 1 : 0,
                        }),
                      );
 
      if (response.statusCode == 200) {
        final token = response.data['token'];
        final user = User.fromJson(response.data['user']);

        await SessionManagerServcie().saveAuthToken(token);
        await SessionManagerServcie().saveUserData(user);

        _apiStatus = ApiCallStatus.success;
        notifyListeners();
        return LoginResult.success(user);
      } else {
        _apiStatus = ApiCallStatus.error;
        notifyListeners();
        return LoginResult.error('Login failed');
      }
    } on DioException catch (error) {
      String errorMessage = 'An error occurred';

      // report to firebase
      FirebaseCrashlytics.instance.recordError(error, StackTrace.current , reason: 'Login Error');

      switch (error.type) {
        case DioExceptionType.connectionError:
          _apiStatus = ApiCallStatus.error;
          errorMessage = "No Internet connection or server is not reachable.";
          break;
        case DioExceptionType.badResponse:
          _apiStatus = ApiCallStatus.empty;
          errorMessage = "Invalid Credentials / Device not Registered";
          break;
        case DioExceptionType.connectionTimeout:
          _apiStatus = ApiCallStatus.networkError;
          errorMessage = "Connection Timeout.";
          break;
        default:
          _apiStatus = ApiCallStatus.error;
      }

      _apiStatus = ApiCallStatus.success;
      notifyListeners();
      return LoginResult.error(errorMessage);
    }
  }
}

class LoginResult {
  final bool success;
  final String message;
  final User? user;

  LoginResult.success(this.user)
      : success = true,
        message = 'Login successful';

  LoginResult.error(this.message)
      : success = false,
        user = null;
}
