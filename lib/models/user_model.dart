class User{
  final String id;
  final String username;
  final String email;
  final String role;
  final String isActive;
  final String? avatar;
  final String createdAt;
  final String updatedAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.isActive,
    this.avatar,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.formJson(Map<String, dynamic> json){
    return User(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      isActive: json['isActive'] ?? true,
      avatar: json['avatar'],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}