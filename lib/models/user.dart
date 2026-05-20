enum UserRole {
  admin,
  manager,
  user;

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'manager':
        return UserRole.manager;
      case 'user':
      default:
        return UserRole.user;
    }
  }
}

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role = UserRole.user,
  });

  bool get canCreateProducts => role == UserRole.admin || role == UserRole.manager;
  bool get canManageUsers => role == UserRole.admin;
  bool get isAdmin => role == UserRole.admin;
  bool get isManager => role == UserRole.manager;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.toString().split('.').last,
  };

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.toString().split('.').last,
  };

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['name'],
      email: json['email'],
      role: json['role'] != null 
        ? UserRole.fromString(json['role'])
        : UserRole.user,
    );
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'].toString(),
      name: map['name'],
      email: map['email'],
      role: UserRole.fromString(map['role'] ?? 'user'),
    );
  }
}