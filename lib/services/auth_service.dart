import 'dart:convert';
import 'package:proyecto_final/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static Future<bool> login(String email, String password) async {
    try {
      final response = await ApiService.post('/auth/login', {
        'correo': email,
        'password': password,
      });

      if (response['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response['token']);
        await prefs.setString('user', json.encode(response['usuario']));
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  static Future<bool> register(Map<String, dynamic> userData) async {
    try {
      final response = await ApiService.post('/auth/register', userData);
      return response['token'] != null;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  static Future<bool> recoverPassword(String email) async {
    try {
      final response = await ApiService.post('/auth/recover', {
        'correo': email,
      });
      return response['mensaje'] != null;
    } catch (e) {
      throw Exception('Password recovery failed: $e');
    }
  }

  static Future<bool> resetPassword(
      String email, String code, String newPassword) async {
    try {
      await ApiService.post('/auth/reset', {
        'correo': email,
        'codigo': code,
        'nueva_password': newPassword,
      });
      return true;
    } catch (e) {
      throw Exception('Password reset failed: $e');
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      return json.decode(userJson);
    }
    return null;
  }
}
