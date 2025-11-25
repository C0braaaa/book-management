import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../utils/shared_prefs.dart';

class AuthService {
  static Future<void> login(BuildContext context, String email, String password) async {
    try {
      // Tìm user với email tương ứng
      final user = await SharedPrefs.findUserByEmail(email);
      if (user == null) {
        throw Exception('Email not found');
      }

      // Kiểm tra password
      if (user.password != password) {
        throw Exception('Password is incorrect');
      }

      // Lưu email đăng nhập
      await SharedPrefs.setLoggedIn(email);

      // Điều hướng dựa trên role
      if (!context.mounted) return;
      
      if (user.role == 'admin') {
        Navigator.pushReplacementNamed(
          context, 
          '/admin',
          arguments: email,
        );
      } else {
        Navigator.pushReplacementNamed(
          context, 
          '/home',
          arguments: email,
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> register(BuildContext context, {
    required String email,
    required String username,
    required String password,
  }) async {
    try {
      // Kiểm tra email đã tồn tại
      if (await SharedPrefs.isEmailExists(email)) {
        throw Exception('Email has already exists');
      }

      // Tạo user mới
      final newUser = UserModel(
        email: email,
        username: username,
        password: password,
        role: 'customer', // Role mặc định cho user mới
      );

      // Thêm user mới vào SharedPreferences
      await SharedPrefs.addUser(newUser);

      // Quay lại trang login
      if (!context.mounted) return;
      Navigator.pop(context);
    } catch (e) {
      rethrow;
    }
  }
} 