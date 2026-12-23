import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/controllers/controllers.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AttendanceController()..fetchAttendance(),
      child: const _AttendanceScreenContent(),
    );
  }
}

class _AttendanceScreenContent extends StatefulWidget {
  const _AttendanceScreenContent();

  @override
  _AttendanceScreenContentState createState() =>
      _AttendanceScreenContentState();
}

class _AttendanceScreenContentState extends State<_AttendanceScreenContent> {
  DateTime focusedDay = DateTime.now();
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AttendanceController>();
    final today = DateTime.now();

    return ApiHandleUiWidget(
      apiCallStatus: controller.apiStatus,
      successWidget: Scaffold(
        appBar: AppBar(
          title: const Text('Attendance'),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              //   children: [
              //     _buildLegendItem(Colors.green, 'Present'),
              //     _buildLegendItem(Colors.red, 'Absent'),
              //     _buildLegendItem(Colors.blue, 'Leave'),
              //     _buildLegendItem(Colors.purple, 'Weekend'),
              //     _buildLegendItem(Colors.orange, 'Holiday'),
              //     _buildPresentHolidayLegend(),
              //   ],
              // ),
              Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _buildLegendItem(
                      Colors.green,
                      'Present',
                    ),
                    _buildLegendItem(
                      Colors.red,
                      'Absent',
                    ),
                    _buildLegendItem(
                      Colors.blue,
                      'Leave',
                    ),
                    _buildLegendItem(
                      Colors.purple,
                      'Weekend',
                    ),
                    _buildLegendItem(
                      Colors.orange,
                      'Holiday',
                    ),
                    _buildPresentHolidayLegend(),
                  ],
                ),
              const SizedBox(height: 8.0),

              // Dropdowns for month and year selection
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DropdownButton<int>(
                    value: selectedMonth,
                    items: List.generate(12, (index) {
                      return DropdownMenuItem(
                        value: index + 1,
                        child: Text(
                          _getMonthName(index),
                          style: const TextStyle(fontSize: 16),
                        ),
                      );
                    }),
                    onChanged: (newMonth) {
                      setState(() {
                        selectedMonth = newMonth!;
                        focusedDay = DateTime(selectedYear, selectedMonth);
                      });
                      controller.fetchAttendanceByMonth(
                          selectedMonth, selectedYear);
                    },
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<int>(
                    value: selectedYear,
                    items: List.generate(10, (index) {
                      int year = today.year - 5 + index;
                      return DropdownMenuItem(
                        value: year,
                        child: Text(
                          '$year',
                          style: const TextStyle(fontSize: 16),
                        ),
                      );
                    }),
                    onChanged: (newYear) {
                      setState(() {
                        selectedYear = newYear!;
                        focusedDay = DateTime(selectedYear, selectedMonth);
                      });
                      controller.fetchAttendanceByMonth(
                          selectedMonth, selectedYear);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8.0),

              SizedBox(
                height: 440,
                child: TableCalendar(
                  availableCalendarFormats: const {
                    CalendarFormat.month: 'Month'
                  },
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    headerPadding: const EdgeInsets.symmetric(vertical: 8),
                    titleTextStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    leftChevronIcon: Icon(
                      Icons.chevron_left,
                      color: Theme.of(context).iconTheme.color,
                    ),
                    rightChevronIcon: Icon(
                      Icons.chevron_right,
                      color: Theme.of(context).iconTheme.color,
                    ),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    // Ensure full width and proper spacing
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    // Make week day names more readable
                    weekdayStyle: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    weekendStyle: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  daysOfWeekHeight:
                      40, // Explicitly set height for days of week row
                  calendarFormat: CalendarFormat.month,
                  firstDay: DateTime(selectedYear, selectedMonth, 1),
                  lastDay: DateTime(selectedYear, selectedMonth + 1, 0),
                  focusedDay: focusedDay,
                  weekendDays: controller.weekendDays,
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: Colors.blueGrey,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.deepOrange, width: 2.0),
                    ),
                    weekendTextStyle: const TextStyle(color: Colors.blueAccent),
                    weekendDecoration: const BoxDecoration(
                      color: Color(0xFFE0F7FA),
                      shape: BoxShape.circle,
                    ),
                    defaultDecoration: const BoxDecoration(
                      shape: BoxShape.circle,
                    ),
                    outsideDaysVisible: false,
                  ),
                  calendarBuilders: CalendarBuilders(

                    // ==========================================================
                    // TODAY BUILDER
                    // ==========================================================
                    todayBuilder: (context, date, focusedDay) {

                      // Find attendance record for today
                      Attendance? attendance;

                      try {
                        attendance = controller.attendanceList.firstWhere(
                          (att) =>
                              att.punchDate ==
                              date.toIso8601String().split('T')[0],
                        );
                      } catch (e) {
                        attendance = null;
                      }

                      // ----------------------------------------------------------
                      // If API has NO attendance for today
                      // use the normal "today" decoration
                      // ----------------------------------------------------------
                      // if (attendance == null) {
                      //   return Container(
                      //     margin: const EdgeInsets.all(4.0),
                      //     decoration: const BoxDecoration(
                      //       color: Colors.blueGrey,
                      //       shape: BoxShape.circle,
                      //       border: Border.fromBorderSide(
                      //         BorderSide(
                      //           color: Colors.deepOrange,
                      //           width: 2.0,
                      //         ),
                      //       ),
                      //     ),
                      //     alignment: Alignment.center,
                      //     child: Text(
                      //       date.day.toString(),
                      //       style: const TextStyle(
                      //         color: Colors.white,
                      //       ),
                      //     ),
                      //   );
                      // }

                      if (attendance == null) {
                        return Tooltip(
                          message: 'No attendance record available',
                          child: Container(
                            margin: const EdgeInsets.all(4.0),
                            decoration: const BoxDecoration(
                              color: Colors.blueGrey,
                              shape: BoxShape.circle,
                              border: Border.fromBorderSide(
                                BorderSide(
                                  color: Colors.deepOrange,
                                  width: 2.0,
                                ),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              date.day.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      }                      

                      // ----------------------------------------------------------
                      // Determine weekend
                      // Sunday + 2nd Saturday + 4th Saturday
                      // ----------------------------------------------------------
                      final bool isWeekend =
                          controller.weekendDays.contains(date.weekday) ||
                          _isSecondOrFourthSaturday(date);

                      // ----------------------------------------------------------
                      // Determine holiday
                      // ----------------------------------------------------------
                      final bool isHoliday = controller.isShift
                          ? false
                          : controller.holidays.any(
                              (holiday) =>
                                  holiday.year == date.year &&
                                  holiday.month == date.month &&
                                  holiday.day == date.day,
                            );

                      // ----------------------------------------------------------
                      // Attendance status
                      // ----------------------------------------------------------
                      final String attendanceStatus =
                          attendance.attendance.trim().toUpperCase();

                      final bool isPresent = attendanceStatus == 'P';
                      final bool isAbsent = attendanceStatus == 'A';
                      final bool isLeave = attendanceStatus == 'L';

                      Color color;
                      Border? border;

                      // ----------------------------------------------------------
                      // PRESENT ON HOLIDAY / WEEKEND
                      // ----------------------------------------------------------
                      if ((isHoliday || isWeekend) && isPresent) {
                        color = Colors.green;

                        border = Border.all(
                          color: Colors.orange,
                          width: 3,
                        );
                      }

                      // ----------------------------------------------------------
                      // HOLIDAY
                      // ----------------------------------------------------------
                      else if (isHoliday) {
                        color = Colors.orange;
                      }

                      // ----------------------------------------------------------
                      // WEEKEND
                      // ----------------------------------------------------------
                      else if (isWeekend) {
                        color = Colors.purple;
                      }

                      // ----------------------------------------------------------
                      // NORMAL PRESENT
                      // ----------------------------------------------------------
                      else if (isPresent) {
                        color = Colors.green;
                      }

                      // ----------------------------------------------------------
                      // ABSENT
                      // ----------------------------------------------------------
                      else if (isAbsent) {
                        color = Colors.red;
                      }

                      // ----------------------------------------------------------
                      // LEAVE
                      // ----------------------------------------------------------
                      else if (isLeave) {
                        color = Colors.blue;
                      }

                      // ----------------------------------------------------------
                      // DEFAULT
                      // ----------------------------------------------------------
                      else {
                        color = Colors.grey;
                      }

                      // return Container(
                      //   margin: const EdgeInsets.all(4.0),
                      //   decoration: BoxDecoration(
                      //     color: color,
                      //     shape: BoxShape.circle,
                      //     border: border,
                      //   ),
                      //   alignment: Alignment.center,
                      //   child: Text(
                      //     date.day.toString(),
                      //     style: const TextStyle(
                      //       color: Colors.white,
                      //     ),
                      //   ),
                      // );
                      return Tooltip(
                        message:
                            'In Time: ${attendance.inTime ?? "N/A"}\n'
                            'Out Time: ${attendance.outTime ?? "N/A"}\n'
                            'Working Hours: ${attendance.workingHour ?? "N/A"}\n'
                            'Remarks: ${attendance.remarks ?? "N/A"}\n'
                            'Admin Status: ${attendance.status}',
                        child: Container(
                          margin: const EdgeInsets.all(4.0),
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: border,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            date.day.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );                  
                    },


                    // ==========================================================
                    // NORMAL DAYS
                    // ==========================================================
                    defaultBuilder: (context, date, events) {

                      final bool isWeekend =
                          controller.weekendDays.contains(date.weekday) ||
                          _isSecondOrFourthSaturday(date);

                      final bool isHoliday = controller.isShift
                          ? false
                          : controller.holidays.any(
                              (holiday) =>
                                  holiday.year == date.year &&
                                  holiday.month == date.month &&
                                  holiday.day == date.day,
                            );

                      Attendance attendance =
                          controller.attendanceList.firstWhere(
                        (att) =>
                            att.punchDate ==
                            date.toIso8601String().split('T')[0],
                        orElse: () => Attendance(
                          id: 0,
                          empId: 0,
                          empCode: '',
                          punchDate: date.toIso8601String().split('T')[0],
                          attendance: isWeekend
                              ? ''
                              : date.isBefore(DateTime.now())
                                  ? 'A'
                                  : '',
                          inTime: null,
                          outTime: null,
                          sInTime: null,
                          sOutTime: null,
                          workingHour: null,
                          lateBy: null,
                          earlyGoingBy: null,
                          overtime: null,
                          leaveTypeId: null,
                          isProcessed: 0,
                          remarks: null,
                          status: "",
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                          deletedAt: null,
                        ),
                      );

                      final String attendanceStatus =
                          attendance.attendance.trim().toUpperCase();

                      final bool isPresent = attendanceStatus == 'P';
                      final bool isAbsent = attendanceStatus == 'A';
                      final bool isLeave = attendanceStatus == 'L';

                      Color color;
                      Border? border;

                      // ----------------------------------------------------------
                      // PRESENT ON HOLIDAY / WEEKEND
                      // ----------------------------------------------------------
                      if ((isHoliday || isWeekend) && isPresent) {
                        color = Colors.green;

                        border = Border.all(
                          color: Colors.orange,
                          width: 3,
                        );
                      }

                      // ----------------------------------------------------------
                      // HOLIDAY
                      // ----------------------------------------------------------
                      else if (isHoliday) {
                        color = Colors.orange;
                      }

                      // ----------------------------------------------------------
                      // WEEKEND
                      // ----------------------------------------------------------
                      else if (isWeekend) {
                        color = Colors.purple;
                      }

                      // ----------------------------------------------------------
                      // NORMAL PRESENT
                      // ----------------------------------------------------------
                      else if (isPresent) {
                        color = Colors.green;
                      }

                      // ----------------------------------------------------------
                      // ABSENT
                      // ----------------------------------------------------------
                      else if (isAbsent) {
                        color = Colors.red;
                      }

                      // ----------------------------------------------------------
                      // LEAVE
                      // ----------------------------------------------------------
                      else if (isLeave) {
                        color = Colors.blue;
                      }

                      // ----------------------------------------------------------
                      // DEFAULT
                      // ----------------------------------------------------------
                      else {
                        color = Colors.grey;
                      }

                      return GestureDetector(
                        onTap: () {},
                        child: Tooltip(
                          message:
                              'In Time: ${attendance.inTime ?? "N/A"}\n'
                              'Out Time: ${attendance.outTime ?? "N/A"}\n'
                              'Working Hours: ${attendance.workingHour ?? "N/A"}\n'
                              'Remarks: ${attendance.remarks ?? "N/A"}\n'
                              'Admin Status: ${attendance.status}',
                          child: Container(
                            margin: const EdgeInsets.all(4.0),
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: border,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              date.day.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Move the chart to the bottom
              const SizedBox(height: 16.0),
              _buildAttendanceChart(controller),
              const SizedBox(height: 16.0),

              // Summary Section
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem(
                          context,
                          'Present',
                          controller.totalPresent.toString(),
                          Colors.green,
                        ),
                        _buildSummaryItem(
                          context,
                          'Absent',
                          controller.totalAbsent.toString(),
                          Colors.red,
                        ),
                        _buildSummaryItem(
                          context,
                          'Leave',
                          controller.totalLeave.toString(),
                          Colors.blue,
                        ),
                        _buildSummaryItem(context, "Holidays",
                            controller.totalHolidays.toString(), Colors.orange),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
      BuildContext context, String title, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _buildPresentHolidayLegend() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.orange,
              width: 2,
            ),
          ),
        ),
        const SizedBox(width: 4),
        const Text(
          'Present in Holiday',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  bool _isSecondOrFourthSaturday(DateTime date) {
    // Saturday = 6 in Dart
    if (date.weekday != DateTime.saturday) {
      return false;
    }

    // Determine which Saturday of the month this is.
    final saturdayNumber = ((date.day - 1) ~/ 7) + 1;

    return saturdayNumber == 2 || saturdayNumber == 4;
  }

  String _getMonthName(int index) {
    return Helper.getMonthName(index);
  }

  // Widget _buildLegendItem(Color color, String label) {
  //   return Row(
  //     children: [
  //       Container(
  //         width: 12,
  //         height: 12,
  //         decoration: BoxDecoration(
  //           color: color,
  //           shape: BoxShape.circle,
  //         ),
  //       ),
  //       const SizedBox(width: 4),
  //       Text(label, style: const TextStyle(fontSize: 12)),
  //     ],
  //   );
  // }
    Widget _buildLegendItem(Color color, String label) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      );
    }

  Widget _buildAttendanceChart(AttendanceController controller) {
    return SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(drawBelowEverything: true),
            bottomTitles: const AxisTitles(drawBelowEverything: true),
            topTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  switch (value.toInt()) {
                    case 0:
                      return const Text('Present');
                    case 1:
                      return const Text('Absent');
                    case 2:
                      return const Text('Leave');
                    case 3:
                      return const Text('Holidays');
                    default:
                      return const Text('');
                  }
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(x: 0, barRods: [
              BarChartRodData(
                  toY: controller.totalPresent.toDouble(), color: Colors.green),
            ]),
            BarChartGroupData(x: 1, barRods: [
              BarChartRodData(
                  toY: controller.totalAbsent.toDouble(), color: Colors.red),
            ]),
            BarChartGroupData(x: 2, barRods: [
              BarChartRodData(
                  toY: controller.totalLeave.toDouble(), color: Colors.blue),
            ]),
            BarChartGroupData(x: 3, barRods: [
              BarChartRodData(
                  toY: controller.totalHolidays.toDouble(),
                  color: Colors.orange),
            ]),
          ],
        ),
      ),
    );
  }
}
