import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:pretty_logger/pretty_logger.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';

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

  List<int> weekendDays = [DateTime.sunday];

  void setWeekend(String weekendDay) {
    _weekendDay = weekendDay;
  }

  String get weekendDay => _weekendDay;

  /// Fetches attendance data from the API and updates the controller's state
  /// with the latest data.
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
            Helper().convertWeekendStringToDayNumbers(response.data['weekend']);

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

  /// Fetches the attendance data for a given month and year.
  ///
  /// This function first sets the [ApiCallStatus] to [ApiCallStatus.loading],
  /// then sends a GET request to the attendance API with the month and year as
  /// query parameters. The response is then parsed and the attendance data is
  /// updated. The [ApiCallStatus] is then set to [ApiCallStatus.success] if the
  /// request is successful, or [ApiCallStatus.error] if the request fails.
  ///
  /// The [AttendanceController] notifies its listeners after the request is
  /// completed.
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
            Helper().convertWeekendStringToDayNumbers(response.data['weekend']);

        PLog.info("Weekend days: $weekendDays");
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

  /// Calculates the total present, absent, leave and holidays for the given
  /// month and year.
  ///
  /// [month] and [year] are optional parameters. If not provided, the current
  /// month and year are used.
  ///
//   void calculateAttendanceSummary({int? month, int? year}) {
//     _totalPresent =
//         _attendanceList.where((att) => att.attendance == 'P').length;

//     DateTime now = DateTime.now();
//     int totalDaysUntilToday;

//     if ((month == now.month && year == now.year)) {
//       totalDaysUntilToday = now.day;
//     } else {
//       totalDaysUntilToday = DateTime(year!, month! + 1, 0).day;
//     }

//     // Define the weekend day based on the database-provided weekend
//     int weekendDay = Helper().getWeekendDayFromString(_weekendDay);

//     // Filter holidays up to the current date
//     _holidays = _holidays
//         .where(
//             (holiday) => holiday.isBefore(now) || holiday.isAtSameMomentAs(now))
//         .toList();
//     _totalHolidays = _holidays.length;

//     int holidaysOnWeekends =
//         _holidays.where((holiday) => holiday.weekday == weekendDay).length;

//     _totalHolidays -= holidaysOnWeekends;

//     if (isShift) {
//       _totalHolidays = 0;
//     }

//     int totalWeekends = 0;
//     for (int day = 1; day <= totalDaysUntilToday; day++) {
//       DateTime date = DateTime(year ?? now.year, month ?? now.month, day);
//       if (date.weekday == weekendDay) {
//         totalWeekends++;
//       }
//     }

//     // totalDaysUntilToday -= totalWeekends;

//     // // _totalAbsent = totalDaysUntilToday - _totalPresent - _totalHolidays;
//     // _totalAbsent = _attendanceList.where((att) => att.attendance == 'A').length;
//     // _totalLeave = _attendanceList.where((att) => att.attendance == 'L').length;
//     totalDaysUntilToday -= totalWeekends;

// _totalPresent = _attendanceList.where((att) {
//   return att.attendance.trim().toUpperCase() == 'P';
// }).length;

// _totalAbsent = _attendanceList.where((att) {
//   return att.attendance.trim().toUpperCase() == 'A';
// }).length;

// _totalLeave = _attendanceList.where((att) {
//   return att.attendance.trim().toUpperCase() == 'L';
// }).length;

// print("Attendance List Count: ${_attendanceList.length}");
// print("TOTAL PRESENT: $_totalPresent");
// print("TOTAL ABSENT: $_totalAbsent");
// print("TOTAL LEAVE: $_totalLeave");
//     notifyListeners();
//   }

void calculateAttendanceSummary({int? month, int? year}) {
  final DateTime now = DateTime.now();

  final int selectedMonth = month ?? now.month;
  final int selectedYear = year ?? now.year;

  // ================================================================
  // 1. TOTAL DAYS
  // ================================================================

  int totalDaysUntilToday;

  if (selectedMonth == now.month && selectedYear == now.year) {
    totalDaysUntilToday = now.day;
  } else {
    totalDaysUntilToday =
        DateTime(selectedYear, selectedMonth + 1, 0).day;
  }

  // ================================================================
  // 2. WEEKEND DAY FROM DATABASE
  // ================================================================

  final int weekendDay =
      Helper().getWeekendDayFromString(_weekendDay);

  // ================================================================
  // 3. HOLIDAYS
  // ================================================================

  // Do not modify _holidays itself because this function may be
  // called multiple times.
  final List<DateTime> validHolidays = _holidays.where((holiday) {
    final bool sameMonth =
        holiday.month == selectedMonth &&
        holiday.year == selectedYear;

    final bool notFuture =
        selectedYear < now.year ||
        (selectedYear == now.year &&
            selectedMonth < now.month) ||
        (selectedYear == now.year &&
            selectedMonth == now.month &&
            holiday.day <= now.day);

    return sameMonth && notFuture;
  }).toList();

  // If employee is on shift/roster, holidays are not applicable.
  if (isShift) {
    _totalHolidays = 0;
  } else {
    // A holiday which falls on a weekend should not be counted
    // separately as a holiday.
    _totalHolidays = validHolidays.where((holiday) {
      final bool isRegularWeekend =
          holiday.weekday == weekendDay;

      final bool isSecondSaturday =
          holiday.weekday == DateTime.saturday &&
          holiday.day >= 8 &&
          holiday.day <= 14;

      final bool isFourthSaturday =
          holiday.weekday == DateTime.saturday &&
          holiday.day >= 22 &&
          holiday.day <= 28;

      final bool isWeekend =
          isRegularWeekend ||
          isSecondSaturday ||
          isFourthSaturday;

      return !isWeekend;
    }).length;
  }

  // ================================================================
  // 4. COUNT WEEKENDS
  // ================================================================

  int totalWeekends = 0;

  for (int day = 1; day <= totalDaysUntilToday; day++) {
    final DateTime date = DateTime(
      selectedYear,
      selectedMonth,
      day,
    );

    // Normal weekend, e.g. Sunday
    final bool isRegularWeekend =
        date.weekday == weekendDay;

    // 2nd Saturday
    final bool isSecondSaturday =
        date.weekday == DateTime.saturday &&
        date.day >= 8 &&
        date.day <= 14;

    // 4th Saturday
    final bool isFourthSaturday =
        date.weekday == DateTime.saturday &&
        date.day >= 22 &&
        date.day <= 28;

    if (isRegularWeekend ||
        isSecondSaturday ||
        isFourthSaturday) {
      totalWeekends++;
    }
  }

  // ================================================================
  // 5. PRESENT
  // ================================================================

  _totalPresent = _attendanceList.where((att) {
    return att.attendance.trim().toUpperCase() == 'P';
  }).length;

  // ================================================================
  // 6. LEAVE
  // ================================================================

  _totalLeave = _attendanceList.where((att) {
    return att.attendance.trim().toUpperCase() == 'L';
  }).length;

  // ================================================================
  // 7. NORMAL WORKING DAYS
  // ================================================================

  int totalWorkingDays =
      totalDaysUntilToday - totalWeekends;

  if (totalWorkingDays < 0) {
    totalWorkingDays = 0;
  }

  // ================================================================
  // 8. PRESENT ON NORMAL WORKING DAYS
  //
  // A P on Sunday / 2nd Saturday / 4th Saturday / holiday
  // should still be counted as PRESENT, but it should NOT consume
  // a normal working day.
  // ================================================================

  int presentOnWorkingDays = 0;

  for (final attendance in _attendanceList) {
    if (attendance.attendance.trim().toUpperCase() != 'P') {
      continue;
    }

    if (attendance.punchDate.isEmpty) {
      continue;
    }

    final DateTime? attendanceDate =
        DateTime.tryParse(attendance.punchDate);

    if (attendanceDate == null) {
      continue;
    }

    // Make sure it belongs to the selected month/year.
    if (attendanceDate.month != selectedMonth ||
        attendanceDate.year != selectedYear) {
      continue;
    }

    final bool isRegularWeekend =
        attendanceDate.weekday == weekendDay;

    final bool isSecondSaturday =
        attendanceDate.weekday == DateTime.saturday &&
        attendanceDate.day >= 8 &&
        attendanceDate.day <= 14;

    final bool isFourthSaturday =
        attendanceDate.weekday == DateTime.saturday &&
        attendanceDate.day >= 22 &&
        attendanceDate.day <= 28;

    final bool isWeekend =
        isRegularWeekend ||
        isSecondSaturday ||
        isFourthSaturday;

    final bool isHoliday =
        !isShift &&
        validHolidays.any((holiday) =>
            holiday.year == attendanceDate.year &&
            holiday.month == attendanceDate.month &&
            holiday.day == attendanceDate.day);

    // Only normal working-day presence is used when calculating
    // how many working days have been accounted for.
    if (!isWeekend && !isHoliday) {
      presentOnWorkingDays++;
    }
  }

  // ================================================================
  // 9. LEAVE ON NORMAL WORKING DAYS
  //
  // Leave on weekend/holiday should not reduce working days.
  // ================================================================

  int leaveOnWorkingDays = 0;

  for (final attendance in _attendanceList) {
    if (attendance.attendance.trim().toUpperCase() != 'L') {
      continue;
    }

    if (attendance.punchDate.isEmpty) {
      continue;
    }

    final DateTime? attendanceDate =
        DateTime.tryParse(attendance.punchDate);

    if (attendanceDate == null) {
      continue;
    }

    if (attendanceDate.month != selectedMonth ||
        attendanceDate.year != selectedYear) {
      continue;
    }

    final bool isRegularWeekend =
        attendanceDate.weekday == weekendDay;

    final bool isSecondSaturday =
        attendanceDate.weekday == DateTime.saturday &&
        attendanceDate.day >= 8 &&
        attendanceDate.day <= 14;

    final bool isFourthSaturday =
        attendanceDate.weekday == DateTime.saturday &&
        attendanceDate.day >= 22 &&
        attendanceDate.day <= 28;

    final bool isWeekend =
        isRegularWeekend ||
        isSecondSaturday ||
        isFourthSaturday;

    final bool isHoliday =
        !isShift &&
        validHolidays.any((holiday) =>
            holiday.year == attendanceDate.year &&
            holiday.month == attendanceDate.month &&
            holiday.day == attendanceDate.day);

    if (!isWeekend && !isHoliday) {
      leaveOnWorkingDays++;
    }
  }

  // ================================================================
  // 10. ABSENT
  //
  // Working days =
  //     Present on working days
  //   + Leave on working days
  //   + Holidays
  //   + Absent
  //
  // Therefore:
  //
  // Absent =
  //     Working days
  //   - Present
  //   - Leave
  //   - Holidays
  // ================================================================

  _totalAbsent =
      totalWorkingDays -
      presentOnWorkingDays -
      leaveOnWorkingDays -
      _totalHolidays;

  // Safety check
  if (_totalAbsent < 0) {
    _totalAbsent = 0;
  }

  // ================================================================
  // 11. DEBUG LOGS
  // ================================================================

  // print(
  //     "Selected Month: $selectedMonth, Year: $selectedYear");

  // print(
  //     "Total Days Until Today: $totalDaysUntilToday");

  // print(
  //     "Total Weekends: $totalWeekends");

  // print(
  //     "Total Working Days: $totalWorkingDays");

  // print(
  //     "Total Holidays: $_totalHolidays");

  // print(
  //     "Present on Working Days: $presentOnWorkingDays");

  // print(
  //     "Leave on Working Days: $leaveOnWorkingDays");

  // print(
  //     "Attendance List Count: ${_attendanceList.length}");

  // print(
  //     "TOTAL PRESENT: $_totalPresent");

  // print(
  //     "TOTAL ABSENT: $_totalAbsent");

  // print(
  //     "TOTAL LEAVE: $_totalLeave");

  // print(
  //     "TOTAL HOLIDAYS: $_totalHolidays");

  notifyListeners();
}

    bool hasAttendanceForDate(DateTime date) {
      return _attendanceList.any((att) {
        final attDate = DateTime.tryParse(att.punchDate);

        if (attDate == null) {
          return false;
        }

        return attDate.year == date.year &&
            attDate.month == date.month &&
            attDate.day == date.day;
      });
    }
}
