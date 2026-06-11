enum UserRole {
  customer,
  admin,
}

class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'password': password,
    'role': role.name,
  };

  factory AppUser.fromMap(
      Map<String, Object?> map,
      ) {
    return AppUser(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      role: UserRole.values.byName(
        map['role'] as String,
      ),
    );
  }
}