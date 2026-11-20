class Admin {
  final int id;
  final String name;
  final String email;
  final String department;

  Admin({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    String parsedDepartment = 'IT Infrastructure';
    if (json['department'] != null && json['department'].toString().isNotEmpty) {
      parsedDepartment = json['department'].toString();
    } else if (json['company'] != null && json['company'] is Map) {
      parsedDepartment = json['company']['name']?.toString() ?? 'IT Infrastructure';
    }

    return Admin(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      department: parsedDepartment,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'department': department,
    };
  }
}