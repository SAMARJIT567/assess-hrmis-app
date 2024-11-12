import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';
import 'package:pretty_logger/pretty_logger.dart';

class AttendanceController extends ChangeNotifier {
  ApiCallStatus _apiStatus = ApiCallStatus.loading;
  List<Attendance> _attendanceList = [];
  List<DateTime> _holidays = [];

  ApiCallStatus get apiStatus => _apiStatus;
  List<Attendance> get attendanceList => _attendanceList;
  List<DateTime> get holidays => _holidays;

  Future<void> fetchAttendance() async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();

    try {
      final response = await ApiBaseHelper.get(
        '${dotenv.env['LEAVE_APP']}${dotenv.env['FETCH_ATTENDANCE']}',
      );

      if (response.statusCode == 200) {
        final List<dynamic> attendanceData = response.data['attendence'];
        _attendanceList =
            attendanceData.map((json) => Attendance.fromJson(json)).toList();

        final List<dynamic> holidayData = response.data['holiday'];
        _holidays = holidayData.map((date) => DateTime.parse(date)).toList();

        _apiStatus = ApiCallStatus.success;
      } else {
        _apiStatus = ApiCallStatus.error;
      }
    } catch (e) {
      _apiStatus = ApiCallStatus.error;
      PLog.error("Error fetching attendance: $e");
    }
    notifyListeners();
  }

  Future<void> fetchAttendanceByMonth(int month, int year) async {
    _apiStatus = ApiCallStatus.loading;
    notifyListeners();

    try {
      final response = await ApiBaseHelper.get(
        '${dotenv.env['LEAVE_APP']}${dotenv.env['FETCH_ATTENDANCE']}?month=$month&year=$year',
      );

      if (response.statusCode == 200) {
        final List<dynamic> attendanceData = response.data['attendence'];
        _attendanceList =
            attendanceData.map((json) => Attendance.fromJson(json)).toList();

        final List<dynamic> holidayData = response.data['holiday'];
        _holidays = holidayData.map((date) => DateTime.parse(date)).toList();

        _apiStatus = ApiCallStatus.success;
      } else {
        _apiStatus = ApiCallStatus.error;
      }
    } catch (e) {
      _apiStatus = ApiCallStatus.error;
      PLog.error("Error fetching attendance: $e");
    }
    notifyListeners();
  }
}
