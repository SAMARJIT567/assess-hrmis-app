class Attendance {
  final int id;
  final int empId;
  final String empCode;
  final String punchDate;
  final String? inTime;
  final String? outTime;
  final String? sInTime;
  final String? sOutTime;
  final String? workingHour;
  final String? lateBy;
  final String? earlyGoingBy;
  final String? overtime;
  final int? leaveTypeId;
  final String attendance;
  final String status;
  final int isProcessed;
  final String? remarks;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Attendance({
    required this.id,
    required this.empId,
    required this.empCode,
    required this.punchDate,
    this.inTime,
    this.outTime,
    this.sInTime,
    this.sOutTime,
    this.workingHour,
    this.lateBy,
    this.earlyGoingBy,
    this.overtime,
    this.leaveTypeId,
    required this.attendance,
    required this.status,
    required this.isProcessed,
    this.remarks,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'],
      empId: json['emp_id'],
      empCode: json['emp_code'],
      punchDate: json['punch_date'],
      inTime: json['in_time'],
      outTime: json['out_time'],
      sInTime: json['s_in_time'],
      sOutTime: json['s_out_time'],
      workingHour: json['working_hour'],
      lateBy: json['late_by'],
      earlyGoingBy: json['early_going_by'],
      overtime: json['overtime'],
      leaveTypeId: json['leave_type_id'],
      attendance: json['attendance'],
      status: json['status'],
      isProcessed: json['is_processed'],
      remarks: json['remarks'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
    );
  }
}
