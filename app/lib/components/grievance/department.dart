class Department {
  final String id;
  final String name;
  final String code;
  final String description;
  final String email;
  final String phone;
  final int slaHours;

  Department({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.email,
    required this.phone,
    required this.slaHours,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      slaHours: json['slaHours'] ?? 0,
    );
  }
}
