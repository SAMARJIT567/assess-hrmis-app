import 'dart:convert';

class User {
  final int id;
  final String empCode;
  final String name;
  final String email;
  final DateTime? emailVerifiedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final List<String> permissionIds;
  final List<String> roleIds;
  final int? shiftId;
  final int? roster;
  final DateTime? lastRosterResetDt;

  User({
    required this.id,
    required this.empCode,
    required this.name,
    required this.email,
    this.emailVerifiedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.permissionIds,
    required this.roleIds,
    this.shiftId,
    this.roster,
    this.lastRosterResetDt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      empCode: json['emp_code'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      emailVerifiedAt: json['email_verified_at'] != null
          ? DateTime.parse(json['email_verified_at'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
      permissionIds: _parseStringList(json['permission_ids']),
      roleIds: _parseStringList(json['role_ids']),
      shiftId: json['shift_id'] as int?,
      roster: json['roster'] as int?,
      lastRosterResetDt: json['last_roster_reset_dt'] != null
          ? DateTime.parse(json['last_roster_reset_dt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'emp_code': empCode,
      'name': name,
      'email': email,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'permission_ids': permissionIds.toString(),
      'role_ids': roleIds.toString(),
      'shift_id': shiftId,
      'roster': roster,
      'last_roster_reset_dt': lastRosterResetDt?.toIso8601String(),
    };
  }

  static List<String> _parseStringList(String? value) {
    if (value == null) return [];

    try {
      // Remove the outer quotes and parse as List
      String cleanValue = value.replaceAll('"', '');
      // Parse the string array
      List<dynamic> list = List<dynamic>.from(
        const JsonDecoder().convert(cleanValue),
      );
      // Convert all elements to String
      return list.map((e) => e.toString()).toList();
    } catch (e) {
      return [];
    }
  }
}
