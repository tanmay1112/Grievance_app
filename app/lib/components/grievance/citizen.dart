class Citizen {
  final String name;
  final String phone;

  Citizen({required this.name, required this.phone});

  factory Citizen.fromJson(Map<String, dynamic> json) {
    return Citizen(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
    );
  }
}
