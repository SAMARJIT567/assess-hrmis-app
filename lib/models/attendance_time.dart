//  {
//        "morning": [
//        {start_time: 08:00, end_time: 12:00},
//        ],
//        "evening": [
//        {start_time: 08:00, end_time: 12:00},
//        ],
      
//  }

class AttendanceTime {
  final List<ShiftTime> morning;
  final List<ShiftTime> evening;

  AttendanceTime({
    required this.morning,
    required this.evening,
  });

  factory AttendanceTime.fromJson(Map<String, dynamic> json) {
    return AttendanceTime(
      morning: (json['morning'] as List)
          .map((time) => ShiftTime.fromJson(time))
          .toList(),
      evening: (json['evening'] as List)
          .map((time) => ShiftTime.fromJson(time))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'morning': morning.map((time) => time.toJson()).toList(),
      'evening': evening.map((time) => time.toJson()).toList(),
    };
  }
}

class ShiftTime {
  final String startTime;
  final String endTime;

  ShiftTime({
    required this.startTime,
    required this.endTime,
  });

  factory ShiftTime.fromJson(Map<String, dynamic> json) {
    return ShiftTime(
      startTime: json['start_time'],
      endTime: json['end_time'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start_time': startTime,
      'end_time': endTime,
    };
  }
}