import 'user_role.dart';

/// User Model matching MySQL `users` table schema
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
      id: json['id'] as int,
      departmentId: json['department_id'] as int,
      name: json['name'] as String,
      userName: json['user_name'] as String,
      jobTitle: json['job_title'] as String,
      role: UserRole.fromString(json['role'] as String?),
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
