class LeaveType {
  final int id;
  final String name;
  final String gender;
  final int maxLeave;
  final String accommodationPeriod;
  final int maxLimit;
  final String limitPeriod;
  final String canApply;
  final String canApplyAt;
  final int? minAllowed;
  final int? maxAllowed;
  final String payType;
  final int creditCount;
  final String creditInterval;
  final String creditTime;
  final String status;
  final String isSandwich;
  final String isHalfPayLink;

  LeaveType({
    required this.id,
    required this.name,
    required this.gender,
    required this.maxLeave,
    required this.accommodationPeriod,
    required this.maxLimit,
    required this.limitPeriod,
    required this.canApply,
    required this.canApplyAt,
    this.minAllowed,
    this.maxAllowed,
    required this.payType,
    required this.creditCount,
    required this.creditInterval,
    required this.creditTime,
    required this.status,
    required this.isSandwich,
    required this.isHalfPayLink,
  });

  factory LeaveType.fromJson(Map<String, dynamic> json) {
    return LeaveType(
      id: json['id'],
      name: json['name'],
      gender: json['gender'],
      maxLeave: json['max_leave'],
      accommodationPeriod: json['accommodation_period'],
      maxLimit: json['max_limit'],
      limitPeriod: json['limit_period'],
      canApply: json['can_apply'],
      canApplyAt: json['can_apply_at'],
      minAllowed: json['min_allowed'],
      maxAllowed: json['max_allowed'],
      payType: json['pay_type'],
      creditCount: json['credit_count'],
      creditInterval: json['credit_intervel'],
      creditTime: json['credit_time'],
      status: json['status'],
      isSandwich: json['is_sandwich'],
      isHalfPayLink: json['is_half_pay_link'],
    );
  }
}
