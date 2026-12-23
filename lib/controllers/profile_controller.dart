import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:gmda_hr/common/common.dart';




// class ProfileController extends ChangeNotifier {
//   ApiCallStatus _apiStatus = ApiCallStatus.loading;
//   Employee? _employee;
//   User? _user;

//   ApiCallStatus get apiStatus => _apiStatus;
//   Employee? get employee => _employee;
//   User? get user => _user;

//   /// Fetches the user profile data from the API.
//   ///
//   /// This method sets the [ApiCallStatus] to [ApiCallStatus.loading] and sends a GET request
//   /// to the profile API endpoint. If the request is successful and the response contains
//   /// a non-null 'employee' data, it updates the [_employee] and [_user] with the fetched
//   /// data and sets the [ApiCallStatus] to [ApiCallStatus.success]. If the 'employee' data
//   /// is null, it sets the [ApiCallStatus] to [ApiCallStatus.empty]. In case of any errors
//   /// or a non-successful response, the [ApiCallStatus] is set to [ApiCallStatus.error].
//   /// The listeners are notified after the API call's completion.
//   Future<void> fetchProfile() async {
//     _apiStatus = ApiCallStatus.loading;
//     notifyListeners();

//     try {
//       final response = await ApiBaseHelper.get(
//         '${dotenv.env['AUTH_APP']}${dotenv.env['PROFILE']}',
//       );
//       if (response.statusCode == 200) {
//         if ((response.data['employee']) == null) {
//           _apiStatus = ApiCallStatus.empty;
//           notifyListeners();

//           return;
//         }
//         _employee = Employee.fromJson(response.data['employee']);
//         _user = User.fromJson(response.data['user']);
//         _apiStatus = ApiCallStatus.success;
//       } else {
//         _apiStatus = ApiCallStatus.error;
//       }
//     } catch (e) {
//       _apiStatus = ApiCallStatus.error;
//     }
//     notifyListeners();
//   }
// }

class ProfileResult {
  final bool success;
  final String message;

  ProfileResult.success()
      : success = true,
        message = 'Attendance submitted successfully0000000000';

  ProfileResult.error(this.message) : success = false;
}

class ProfileController extends ChangeNotifier {
  ApiCallStatus _apiStatus = ApiCallStatus.loading;
  Employee? _employee;
  User? _user;
  bool? canTakeHalfLeave; // <-- added

  ApiCallStatus get apiStatus => _apiStatus;
  Employee? get employee => _employee;
  User? get user => _user;

  /// Fetch Half Leave Status from API
  Future<void> fetchHalfLeaveStatus() async {
    try {
      final url = '${dotenv.env['AUTH_APP']}${dotenv.env['HALF_LEAVE_STATUS']}';
      final response = await ApiBaseHelper.get(url);

      if (response.statusCode == 200) {
        canTakeHalfLeave = response.data['half_leave'] ?? false;
      } else {
        canTakeHalfLeave = false;
      }
    } catch (e) {
      canTakeHalfLeave = false;
    }
    notifyListeners();
  }

  /// Fetch Profile and Half Leave Status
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

        // ✅ Fetch Half Leave status right after profile
        await fetchHalfLeaveStatus();

      } else {
        _apiStatus = ApiCallStatus.error;
      }
    } catch (e) {
      _apiStatus = ApiCallStatus.error;
    }
    notifyListeners();
  }
}

