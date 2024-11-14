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

  ApiCallStatus get apiStatus => _apiStatus;
  List<Attendance> get attendanceList => _attendanceList;
  List<DateTime> get holidays => _holidays;
  int get totalPresent => _totalPresent;
  int get totalAbsent => _totalAbsent;
  int get totalLeave => _totalLeave;
  int get totalHolidays => _totalHolidays;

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

    PLog.info('Month: $month Year: $year');
    // Check if the month and year are current or previous
    if ((month == now.month && year == now.year)) {
      PLog.info("Im in if");
      totalDaysUntilToday = now.day; // Days until today in the current month
    } else {
      PLog.info("Im else");
      // Calculate total days in the specified month
      totalDaysUntilToday =
          DateTime(year!, month! + 1, 0).day; // Last day of the month
    }

    // Filter holidays to only include those that are today or in the past
    _holidays = _holidays
        .where(
            (holiday) => holiday.isBefore(now) || holiday.isAtSameMomentAs(now))
        .toList();
    _totalHolidays = _holidays.length;

    PLog.info("Total holidays: $_totalHolidays");

    // Count holidays that fall on weekends
    int holidaysOnWeekends = _holidays
        .where((holiday) =>
            holiday.weekday == DateTime.saturday ||
            holiday.weekday == DateTime.sunday)
        .length;

    // Log the number of holidays that are on weekends
    PLog.info("Holidays on weekends: $holidaysOnWeekends");

    // Adjust total holidays
    _totalHolidays -= holidaysOnWeekends;

    PLog.info("Holidays after sub : $_totalHolidays");

    int totalWeekends = 0;
    for (int day = 1; day <= totalDaysUntilToday; day++) {
      DateTime date = DateTime(year ?? now.year, month ?? now.month, day);
      if (date.weekday == DateTime.saturday ||
          date.weekday == DateTime.sunday) {
        totalWeekends++;
      }
    }

    PLog.info("Total weekdays: $totalWeekends");

    PLog.info("Total days in month: $totalDaysUntilToday");

    totalDaysUntilToday = totalDaysUntilToday - totalWeekends;

    PLog.info(
        "Total days until today (excluding weekends): $totalDaysUntilToday");

    PLog.info(
        "Total days present : $_totalPresent Total days holiday : $_totalHolidays");
    // Calculate total absent
    _totalAbsent = totalDaysUntilToday - _totalPresent - _totalHolidays;
    _totalLeave = _attendanceList.where((att) => att.attendance == 'L').length;
    notifyListeners();
  }
}
