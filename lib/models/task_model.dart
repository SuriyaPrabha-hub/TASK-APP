class TaskModel {
  final String id;
  final String title;
  final String description;
  final String priority; // high, medium, low
  final String status; // pending, in_progress, completed, overdue, rejected
  final DateTime deadline;
  final DateTime createdAt;
  final String assignedBy;
  final String assignedTo;
  final String department;
  final String category;
  final int progressPercentage;
  final List<String> tags;
  final String? remarks;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.deadline,
    required this.createdAt,
    required this.assignedBy,
    required this.assignedTo,
    required this.department,
    required this.category,
    this.progressPercentage = 0,
    this.tags = const [],
    this.remarks,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      priority: json['priority'] as String,
      status: json['status'] as String,
      deadline: DateTime.parse(json['deadline'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      assignedBy: json['assignedBy'] as String,
      assignedTo: json['assignedTo'] as String,
      department: json['department'] as String,
      category: json['category'] as String,
      progressPercentage: json['progressPercentage'] as int? ?? 0,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      remarks: json['remarks'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority,
      'status': status,
      'deadline': deadline.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'assignedBy': assignedBy,
      'assignedTo': assignedTo,
      'department': department,
      'category': category,
      'progressPercentage': progressPercentage,
      'tags': tags,
      'remarks': remarks,
    };
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? priority,
    String? status,
    DateTime? deadline,
    DateTime? createdAt,
    String? assignedBy,
    String? assignedTo,
    String? department,
    String? category,
    int? progressPercentage,
    List<String>? tags,
    String? remarks,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      deadline: deadline ?? this.deadline,
      createdAt: createdAt ?? this.createdAt,
      assignedBy: assignedBy ?? this.assignedBy,
      assignedTo: assignedTo ?? this.assignedTo,
      department: department ?? this.department,
      category: category ?? this.category,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      tags: tags ?? this.tags,
      remarks: remarks ?? this.remarks,
    );
  }
}
