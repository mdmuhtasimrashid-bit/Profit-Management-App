class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final bool commissionEnabled;
  final int ordersCreated;
  final double totalRevenue;
  final double commissionEarned;
  final String commissionStatus;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    this.commissionEnabled = false,
    this.ordersCreated = 0,
    this.totalRevenue = 0.0,
    this.commissionEarned = 0.0,
    this.commissionStatus = 'Active',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      commissionEnabled: json['commissionEnabled'] ?? false,
      ordersCreated: json['ordersCreated'] ?? 0,
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      commissionEarned: (json['commissionEarned'] ?? 0).toDouble(),
      commissionStatus: json['commissionStatus'] ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'commissionEnabled': commissionEnabled,
      'ordersCreated': ordersCreated,
      'totalRevenue': totalRevenue,
      'commissionEarned': commissionEarned,
      'commissionStatus': commissionStatus,
    };
  }

  String get fullName => '$firstName $lastName';
}
