enum ShiftType { fullTime, partTime, remote }


enum UserRole { admin, hrManager, employee }

class Employee {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String position;
  final ShiftType shiftType;
  final UserRole role;
  final double baseSalary;
  final int? expectedMonthlyHours;
  final String? profileImageUrl;
  final String? token;
  final List<String> rbacRoles;

  Employee({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.position,
    required this.shiftType,
    required this.role,
    required this.baseSalary,
    this.expectedMonthlyHours,
    this.profileImageUrl,
    this.token,
    this.rbacRoles = const [],
  });

  bool get hasGracePeriod => shiftType == ShiftType.fullTime;

  bool get isAdmin => role == UserRole.admin;
  bool get isHR => role == UserRole.hrManager;
  bool get isEmployee => role == UserRole.employee;

  Employee copyWith({
    String? name,
    String? email,
    String? phone,
    String? profileImageUrl,
    String? position,
    UserRole? role,
    double? baseSalary,
    ShiftType? shiftType,
    int? expectedMonthlyHours,
    List<String>? rbacRoles,
  }) {
    return Employee(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      position: position ?? this.position,
      shiftType: shiftType ?? this.shiftType,
      role: role ?? this.role,
      baseSalary: baseSalary ?? this.baseSalary,
      expectedMonthlyHours: expectedMonthlyHours ?? this.expectedMonthlyHours,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      token: token,
      rbacRoles: rbacRoles ?? this.rbacRoles,
    );
  }
}
