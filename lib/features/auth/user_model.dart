class User {
  final String id;
  final String email;
  final String name;
  final String password; // In a real app, hash this!

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.password,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'email': email, 'name': name, 'password': password};
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      name: map['name'],
      password: map['password'],
    );
  }
}
