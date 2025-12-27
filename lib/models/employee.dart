class Employee {
  final String id;
  final String name;
  final String phoneNumber;
  final String position;
  final double commissionPerOrder;
  final DateTime hireDate;
  final String? email;

  Employee({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.position,
    required this.commissionPerOrder,
    required this.hireDate,
    this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'position': position,
      'commissionPerOrder': commissionPerOrder,
      'hireDate': hireDate.toIso8601String(),
      'email': email,
    };
  }

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'] ?? '',
      position: json['position'],
      commissionPerOrder: (json['commissionPerOrder'] as num).toDouble(),
      hireDate: DateTime.parse(json['hireDate']),
      email: json['email'],
    );
  }
}
