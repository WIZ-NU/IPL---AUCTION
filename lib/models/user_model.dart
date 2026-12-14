class UserModel {
  final dynamic id; // 👈 Changed from int to dynamic
  final String name;
  final String email;

  UserModel({required this.id, required this.name, required this.email});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'], // Works with both Strings and Ints now
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}