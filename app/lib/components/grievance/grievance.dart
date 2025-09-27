import 'citizen.dart';
import 'department.dart';

class Grievance {
  final String id;
  final String title;
  final String description;
  final String trackingId;
  final String status;
  final String priority;
  final String channel;
  final String departmentText;
  final Department department;
  final Citizen citizen;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int commentsCount;
  final bool isPublic;

  Grievance({
    required this.id,
    required this.title,
    required this.description,
    required this.trackingId,
    required this.status,
    required this.priority,
    required this.channel,
    required this.departmentText,
    required this.department,
    required this.citizen,
    required this.createdAt,
    required this.updatedAt,
    required this.commentsCount,
    required this.isPublic,
  });

  factory Grievance.fromJson(Map<String, dynamic> json) {
    return Grievance(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      trackingId: json['tracking_id'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      channel: json['channel'] ?? '',
      departmentText: json['department_text'] ?? '',
      department: Department.fromJson(json['department'] ?? {}),
      citizen: Citizen.fromJson(json['citizen'] ?? {}),
      createdAt: DateTime.parse(
          json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          json['updatedAt'] ?? DateTime.now().toIso8601String()),
      commentsCount: json['commentsCount'] ?? 0,
      isPublic: json['isPublic'] ?? false,
    );
  }
}
