import 'package:flutter/material.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:provider/provider.dart';
import 'package:gmda_hr/controllers/controllers.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:gmda_hr/ui/ui.dart';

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildLegendItem(Colors.green, 'Present'),
                  _buildLegendItem(Colors.red, 'Absent'),
                  _buildLegendItem(Colors.blue, 'Leave'),
                  _buildLegendItem(Colors.purple, 'Weekend'),
                  _buildLegendItem(Colors.orange, 'Holiday'),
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
                height: 400,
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
                    defaultBuilder: (context, date, events) {
                      bool isWeekend =
                          controller.weekendDays.contains(date.weekday);

                      // PLog.info("week day: ${date.weekday}, controller weekend days: ${controller.weekendDays}");

                      bool isHoliday = controller.isShift
                          ? false // No holidays if isShift is true
                          : controller.holidays.any((holiday) =>
                              holiday.year == date.year &&
                              holiday.month == date.month &&
                              holiday.day == date.day);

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

                      Color color;
                      if (isHoliday) {
                        color = Colors.orange;
                      } else if (isWeekend) {
                        color = Colors.purple;
                      } else {
                        switch (attendance.attendance) {
                          case 'P':
                            color = Colors.green;
                            break;
                          case 'A':
                            color = Colors.red;
                            break;
                          case 'L':
                            color = Colors.blue;
                            break;
                          default:
                            color = Colors.grey;
                        }
                      }

                      return GestureDetector(
                        onTap: () {},
                        child: Tooltip(
                          message: 'In Time: ${attendance.inTime ?? "N/A"}\n'
                              'Out Time: ${attendance.outTime ?? "N/A"}\n'
                              'Working Hours: ${attendance.workingHour ?? "N/A"}\n'
                              // 'Overtime Hours: ${attendance.overtime ?? "N/A"}\n'
                              'Remarks: ${attendance.remarks ?? "N/A"}\n'
                              'Admin Status: ${attendance.status}',
                          child: Container(
                            margin: const EdgeInsets.all(4.0),
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                date.day.toString(),
                                style: const TextStyle(color: Colors.white),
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

  String _getMonthName(int index) {
    return Helper.getMonthName(index);
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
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
        Text(label, style: const TextStyle(fontSize: 12)),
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
