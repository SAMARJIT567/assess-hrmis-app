import 'package:flutter/material.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ProfileController extends ChangeNotifier {
  ApiCallStatus _apiStatus = ApiCallStatus.loading;
  Employee? _employee;
  User? _user;

  ApiCallStatus get apiStatus => _apiStatus;
  Employee? get employee => _employee;
  User? get user => _user;

  Future<void> fetchProfile() async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();

    try {
      final response = await ApiBaseHelper.get(
        '${dotenv.env['AUTH_APP']}${dotenv.env['PROFILE']}',
      );
      if (response.statusCode == 200) {
        if ((response.data['employee']) == null) {
          _apiStatus = ApiCallStatus.empty;
          notifyListeners();

          return;
        }
        _employee = Employee.fromJson(response.data['employee']);
        _user = User.fromJson(response.data['user']);
        _apiStatus = ApiCallStatus.success;
      } else {
        _apiStatus = ApiCallStatus.error;
      }
    } catch (e) {
      _apiStatus = ApiCallStatus.error;
    }
    notifyListeners();
  }
}

class ProfileResult {
  final bool success;
  final String message;

  ProfileResult.success()
      : success = true,
        message = 'Attendance submitted successfully';

  ProfileResult.error(this.message) : success = false;
}
