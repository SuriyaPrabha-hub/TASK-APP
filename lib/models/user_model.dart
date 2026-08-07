class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // hod, faculty, admin
  final String department;
  final String designation;
  final String phone;
  final String avatarInitials;
  final int totalTasksAssigned;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final double performanceScore;
  final bool isActive;
  final DateTime joinedDate;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.department = '',
    this.designation = '',
    this.phone = '',
    required this.avatarInitials,
    this.totalTasksAssigned = 0,
    this.completedTasks = 0,
    this.pendingTasks = 0,
    this.overdueTasks = 0,
    this.performanceScore = 0.0,
    this.isActive = true,
    required this.joinedDate,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      department: json['department'] as String? ?? '',
      designation: json['designation'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      avatarInitials: json['avatarInitials'] as String? ?? 'U',
      totalTasksAssigned: json['totalTasksAssigned'] as int? ?? 0,
      completedTasks: json['completedTasks'] as int? ?? 0,
      pendingTasks: json['pendingTasks'] as int? ?? 0,
      overdueTasks: json['overdueTasks'] as int? ?? 0,
      performanceScore: (json['performanceScore'] as num?)?.toDouble() ?? 0.0,
      isActive: json['isActive'] as bool? ?? true,
      joinedDate: DateTime.parse(json['joinedDate'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'department': department,
      'designation': designation,
      'phone': phone,
      'avatarInitials': avatarInitials,
      'totalTasksAssigned': totalTasksAssigned,
      'completedTasks': completedTasks,
      'pendingTasks': pendingTasks,
      'overdueTasks': overdueTasks,
      'performanceScore': performanceScore,
      'isActive': isActive,
      'joinedDate': joinedDate.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? department,
    String? designation,
    String? phone,
    String? avatarInitials,
    int? totalTasksAssigned,
    int? completedTasks,
    int? pendingTasks,
    int? overdueTasks,
    double? performanceScore,
    bool? isActive,
    DateTime? joinedDate,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      phone: phone ?? this.phone,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      totalTasksAssigned: totalTasksAssigned ?? this.totalTasksAssigned,
      completedTasks: completedTasks ?? this.completedTasks,
      pendingTasks: pendingTasks ?? this.pendingTasks,
      overdueTasks: overdueTasks ?? this.overdueTasks,
      performanceScore: performanceScore ?? this.performanceScore,
      isActive: isActive ?? this.isActive,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }
}
