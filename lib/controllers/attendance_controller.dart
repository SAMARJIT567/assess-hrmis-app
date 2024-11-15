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
  int _totalPresent = 0;
  int _totalHolidays = 0;
  int _totalAbsent = 0;
  int _totalLeave = 0;
  Roster? _roster;
  bool isShift = false;

  ApiCallStatus get apiStatus => _apiStatus;
  List<Attendance> get attendanceList => _attendanceList;
  List<DateTime> get holidays => _holidays;
  int get totalPresent => _totalPresent;
  int get totalAbsent => _totalAbsent;
  int get totalLeave => _totalLeave;
  int get totalHolidays => _totalHolidays;
  Roster? get roster => _roster;

  String _weekendDay = 'Sunday';

  List<int> weekendDays = [];

  void setWeekend(String weekendDay) {
    _weekendDay = weekendDay;
  }

  String get weekendDay => _weekendDay;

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

        if (response.data['roster'] != null) {
          _roster = Roster.fromJson(response.data['roster']);
          isShift = true;
        } else {
          _roster = null;
          isShift = false;
        }

        setWeekend(response.data['weekend']);
        weekendDays =
            _convertWeekendStringToDayNumbers(response.data['weekend']);

        DateTime now = DateTime.now();
        calculateAttendanceSummary(month: now.month, year: now.year);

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

        if (response.data['roster'] != null) {
          _roster = Roster.fromJson(response.data['roster']);
          isShift = true;
        } else {
          _roster = null;
          isShift = false;
        }

        setWeekend(response.data['weekend']);
        weekendDays =
            _convertWeekendStringToDayNumbers(response.data['weekend']);

        PLog.info("In fetch month: $month $year");
        calculateAttendanceSummary(month: month, year: year);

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

  void calculateAttendanceSummary({int? month, int? year}) {
    _totalPresent =
        _attendanceList.where((att) => att.attendance == 'P').length;

    DateTime now = DateTime.now();
    int totalDaysUntilToday;

    if ((month == now.month && year == now.year)) {
      totalDaysUntilToday = now.day;
    } else {
      totalDaysUntilToday = DateTime(year!, month! + 1, 0).day;
    }

    // Define the weekend day based on the database-provided weekend
    int weekendDay = _getWeekendDayFromString(_weekendDay);

    // Filter holidays up to the current date
    _holidays = _holidays
        .where(
            (holiday) => holiday.isBefore(now) || holiday.isAtSameMomentAs(now))
        .toList();
    _totalHolidays = _holidays.length;

    int holidaysOnWeekends =
        _holidays.where((holiday) => holiday.weekday == weekendDay).length;

    _totalHolidays -= holidaysOnWeekends;

    if (isShift) {
      _totalHolidays = 0;
    }

    int totalWeekends = 0;
    for (int day = 1; day <= totalDaysUntilToday; day++) {
      DateTime date = DateTime(year ?? now.year, month ?? now.month, day);
      if (date.weekday == weekendDay) {
        totalWeekends++;
      }
    }

    totalDaysUntilToday -= totalWeekends;

    _totalAbsent = totalDaysUntilToday - _totalPresent - _totalHolidays;
    _totalLeave = _attendanceList.where((att) => att.attendance == 'L').length;
    notifyListeners();
  }

  int _getWeekendDayFromString(String day) {
    switch (day) {
      case 'Monday':
        return DateTime.monday;
      case 'Tuesday':
        return DateTime.tuesday;
      case 'Wednesday':
        return DateTime.wednesday;
      case 'Thursday':
        return DateTime.thursday;
      case 'Friday':
        return DateTime.friday;
      case 'Saturday':
        return DateTime.saturday;
      default:
        return DateTime.sunday;
    }
  }

  List<int> _convertWeekendStringToDayNumbers(String weekend) {
    switch (weekend) {
      case "Monday":
        return [DateTime.monday];
      case "Tuesday":
        return [DateTime.tuesday];
      case "Wednesday":
        return [DateTime.wednesday];
      case "Thursday":
        return [DateTime.thursday];
      case "Friday":
        return [DateTime.friday];
      case "Saturday":
        return [DateTime.saturday];
      case "Sunday":
        return [DateTime.sunday];
      case "Saturday, Sunday":
        return [DateTime.saturday, DateTime.sunday];
      default:
        return [];
    }
  }
}
