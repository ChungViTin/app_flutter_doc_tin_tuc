class UserModel {
  final int? id;
  final String username;
  final String password;
  final String? email;
  final String? avatar;
  final String? createdAt;

  UserModel({
    this.id,
    required this.username,
    required this.password,
    this.email,
    this.avatar,
    this.createdAt,
  });

  // Chuyển từ JSON (Database) sang Object
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      password: json['password'],
      email: json['email'],
      avatar: json['avatar'],
      createdAt: json['created_at'],
    );
  }

  // Chuyển từ Object sang JSON để lưu vào Database
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'username': username,
      'password': password,
      'email': email,
      'avatar': avatar,
      'created_at': createdAt,
    };
  }
}
