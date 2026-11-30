import 'user_role.dart';

/// User Model matching MySQL `users` table schema & Laravel API Contract
class UserModel {
  final int id;
  final int departmentId;
  final String name;
  final String userName;
  final String jobTitle;
  final UserRole role;

  const UserModel({
    required this.id,
    required this.departmentId,
    required this.name,
    required this.userName,
    required this.jobTitle,
    required this.role,
  });

  bool get isManager => role == UserRole.manager;
  bool get isEmployee => role == UserRole.employee;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      departmentId: json['department_id'] is int
          ? json['department_id'] as int
          : (json['department_id'] != null
              ? int.parse(json['department_id'].toString())
              : 1),
      name: json['name']?.toString() ?? '',
      userName: json['user_name']?.toString() ?? '',
      jobTitle: json['job_title']?.toString() ?? '',
      role: UserRole.fromString(json['role']?.toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'department_id': departmentId,
      'name': name,
      'user_name': userName,
      'job_title': jobTitle,
      'role': role.value,
    };
  }

  UserModel copyWith({
    int? id,
    int? departmentId,
    String? name,
    String? userName,
    String? jobTitle,
    UserRole? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      departmentId: departmentId ?? this.departmentId,
      name: name ?? this.name,
      userName: userName ?? this.userName,
      jobTitle: jobTitle ?? this.jobTitle,
      role: role ?? this.role,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => name;
}
