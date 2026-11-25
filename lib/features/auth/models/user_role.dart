/// User Roles supported across the foundation app
enum UserRole {
  employee('employee', 'موظف'),
  manager('manager', 'مدير قسم');

  final String value;
  final String arabicLabel;

  const UserRole(this.value, this.arabicLabel);

  static UserRole fromString(String? value) {
    if (value == 'manager') return UserRole.manager;
    return UserRole.employee;
  }
}
