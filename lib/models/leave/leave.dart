class Leave {
  final int id;
  final int empId;
  final String empCode;
  final String appliedFor;
  final int leaveTypeId;
  final String? leaveTypeName;
  final DateTime fromDate;
  final DateTime toDate;
  final DateTime? appliedFromDate;
  final DateTime? appliedToDate;
  final String isHalfDay;
  final DateTime? halfDayOn;
  final String reason;
  final String? attachments;
  final String status;
  final List<String> fromUsers;
  final List<String> toUsers;
  final DateTime createdAt;
  final DateTime updatedAt;

  Leave({
    required this.id,
    required this.empId,
    required this.empCode,
    required this.appliedFor,
    required this.leaveTypeId,
    this.leaveTypeName,
    required this.fromDate,
    required this.toDate,
    this.appliedFromDate,
    this.appliedToDate,
    required this.isHalfDay,
    this.halfDayOn,
    required this.reason,
    this.attachments,
    required this.status,
    required this.fromUsers,
    required this.toUsers,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Leave.fromJson(Map<String, dynamic> json) {
    // return Leave(
    //   id: json['id'],
    //   empId: json['emp_id'],
    //   empCode: json['emp_code'],
    //   appliedFor: json['applied_for'],
    //   leaveTypeId: json['leave_type_id'],
    //   fromDate: DateTime.parse(json['from_date']),
    //   toDate: DateTime.parse(json['to_date']),
    //   appliedFromDate: json['applied_from_date'] != null
    //       ? DateTime.parse(json['applied_from_date'])
    //       : null,
    //   appliedToDate: json['applied_to_date'] != null
    //       ? DateTime.parse(json['applied_to_date'])
    //       : null,
    //   isHalfDay: json['is_half_day'],
    //   halfDayOn: json['half_day_on'] != null
    //       ? DateTime.parse(json['half_day_on'])
    //       : null,
    //   reason: json['reason'],
    //   attachments: json['attachments'],
    //   status: json['status'],
    //   fromUsers: _parseStringList(json['from_users']),
    //   toUsers: _parseStringList(json['to_users']),
    //   createdAt: DateTime.parse(json['created_at']),
    //   updatedAt: DateTime.parse(json['updated_at']),
    // );
    return Leave(
      id: json['id'],
      empId: json['emp_id'],
      empCode: json['emp_code'] ?? '',
      appliedFor: json['applied_for'] ?? '',
      leaveTypeId: json['leave_type_id'],
      leaveTypeName: json['leave_type_name'],
      fromDate: DateTime.parse(json['from_date']),
      toDate: DateTime.parse(json['to_date']),
      appliedFromDate: json['applied_from_date'] != null
          ? DateTime.parse(json['applied_from_date'])
          : null,
      appliedToDate: json['applied_to_date'] != null
          ? DateTime.parse(json['applied_to_date'])
          : null,
      isHalfDay: json['is_half_day'] ?? 'No',
      halfDayOn: json['half_day_on'] != null
          ? DateTime.parse(json['half_day_on'])
          : null,
      reason: json['reason'] ?? '',
      attachments: json['attachments'],
      status: json['status'] ?? '',
      fromUsers: _parseStringList(json['from_users']),
      toUsers: _parseStringList(json['to_users']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  static List<String> _parseStringList(String? jsonString) {
    if (jsonString == null) return [];
    try {
      // Remove brackets and split by comma
      return jsonString
          .replaceAll('[', '')
          .replaceAll(']', '')
          .split(',')
          .map((e) => e.trim())
          .toList();
    } catch (e) {
      return [];
    }
  }
}
