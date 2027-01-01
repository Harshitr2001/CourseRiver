class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.isAdmin,
    this.image,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    isAdmin: json['isAdmin'] as bool,
    image: json['image'] as String?,
  );

  final String id;
  final String name;
  final String email;

  /// Only decides what the app shows. The server checks every admin request itself.
  final bool isAdmin;
  final String? image;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'isAdmin': isAdmin,
    'image': image,
  };
}
