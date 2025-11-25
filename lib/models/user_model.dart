class UserModel {
  final String email;
  final String username;
  final String password;
  final String role;
  String? imageStr;
  String? phoneNumber;
  String? age;

  UserModel({
    required this.email,
    required this.username,
    required this.password,
    required this.role,
    this.imageStr,
    this.phoneNumber,
    this.age,
  });

  // Chuyển đổi UserModel thành Map
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'username': username,
      'password': password,
      'role': role,
      'imageStr': imageStr,
      'phoneNumber': phoneNumber,
      'age': age,
    };
  }

  // Tạo UserModel từ Map
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      email: json['email'],
      username: json['username'],
      password: json['password'],
      role: json['role'],
      imageStr: json['imageStr'],
      phoneNumber: json['phoneNumber'],
      age: json['age'],
    );
  }
}

// Danh sách users mặc định
final List<UserModel> defaultUsers = [
  UserModel(
    email: 'nguyentin8704@gmail.com',
    username: 'tinz',
    password: '872004@abcxyz',
    role: 'admin',
  ),
  UserModel(
    email: 'cobra0fo@gmail.com',
    username: 'hieu',
    password: 'cobrax04gt@',
    role: 'customer',
  ),
];