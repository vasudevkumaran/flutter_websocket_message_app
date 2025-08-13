class User {
  final int id;
  final String fullName;
  final String email;

  User({required this.id, required this.fullName, required this.email});

  // A factory constructor to create a User from JSON data
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      fullName: json['user_full_name'] ?? 'Unknown User',
      email: json['user_email'] ?? 'No Email',
    );
  }
}