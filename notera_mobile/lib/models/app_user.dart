class AppUser {
  final String id;
  final String userName;
  final String email;
  final List<String> roles;

  const AppUser({
    required this.id,
    required this.userName,
    required this.email,
    required this.roles,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      userName: json['userName'] as String,
      email: json['email'] as String,
      roles: List<String>.from(json['roles'] ?? []),
    );
  }

  bool get isAdmin => roles.contains('Admin');

  bool get isUser => roles.contains('User');  
}