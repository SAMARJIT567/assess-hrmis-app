import 'leave_type.dart';
class LeaveAvailability {
  final int id;
  final int empId;
  final String empCode;
  final int leaveTypeId;
  final int availableCount;
  final int usedCount;
  final int usedCountAsOn;
  final DateTime lastCreditedOn;
  final DateTime? lastUsedOn;
  final String calendarYear;
  final LeaveType? leaveType;
  final String leaveTypeName;

  LeaveAvailability({
    required this.id,
    required this.empId,
    required this.empCode,
    required this.leaveTypeId,
    required this.availableCount,
    required this.usedCount,
    required this.usedCountAsOn,
    required this.lastCreditedOn,
    required this.lastUsedOn,
    required this.calendarYear,
    this.leaveType,
    required this.leaveTypeName,
  });

  factory LeaveAvailability.fromJson(Map<String, dynamic> json) {
    return LeaveAvailability(
      id: json['id'],
      empId: json['emp_id'],
      empCode: json['emp_code'],
      leaveTypeId: json['leave_type_id'],
      availableCount: (json['available_count'] as num).toInt(),
      usedCount: (json['used_count'] as num).toInt(),
      usedCountAsOn: (json['used_count_as_on'] as num).toInt(),
      lastCreditedOn: DateTime.parse(json['last_credited_on']),
      lastUsedOn: json['last_used_on'] != null
          ? DateTime.parse(json['last_used_on'])
          : null,
      calendarYear: json['calander_year'],

      leaveType: json['leave_type'] != null
          ? LeaveType.fromJson(json['leave_type'])
          : null,
     leaveTypeName: json['leave_type_name'],     
    );
  }
}
