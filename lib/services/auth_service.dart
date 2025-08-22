import 'dart:convert';
import 'package:proyecto_final/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static Future<bool> login(String email, String password) async {
    try {
      print('🔐 Intentando login con:');
      print('📧 Email: $email');
      print('🔑 Password: $password');

      // USAR LOS NOMBRES EXACTOS que muestra el Swagger
      final loginData = {
        'correo': email, // Exactamente "correo" (no "email")
        'password': password, // Exactamente "password"
      };

      print('📤 Datos a enviar: $loginData');

      final response = await ApiService.post('/auth/login', loginData);

      // VERIFICAR la respuesta exactamente como viene
      print('🔍 Respuesta completa: $response');

      if (response['token'] != null) {
        print('✅ Login exitoso - Token recibido');

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response['token']);

        // Guardar usuario si viene en la respuesta
        if (response['usuario'] != null) {
          await prefs.setString('user', json.encode(response['usuario']));
        }

        return true;
      }

      print('❌ Login fallido - Sin token en la respuesta');
      return false;
    } catch (e) {
      print('💥 Error en login: $e');
      throw Exception('Error en el login: $e');
    }
  }

  static Future<bool> register(Map<String, dynamic> userData) async {
    try {
      final response = await ApiService.post('/auth/register', userData);

      if (response['token'] != null && response['usuario'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response['token']);
        await prefs.setString('user', json.encode(response['usuario']));
        return true;
      }
      return false;
    } catch (e) {
      if (e.toString().contains('409')) {
        throw Exception('El usuario ya existe');
      } else if (e.toString().contains('400')) {
        throw Exception('Datos de registro inválidos');
      } else {
        throw Exception('Error en el registro: $e');
      }
    }
  }

  static Future<bool> recoverPassword(String email) async {
    try {
      final response = await ApiService.post('/auth/recover', {
        'correo': email,
      });

      // La API devuelve un mensaje de éxito
      return response['mensaje'] != null;
    } catch (e) {
      if (e.toString().contains('404')) {
        throw Exception('Correo no encontrado');
      } else {
        throw Exception('Error al recuperar contraseña: $e');
      }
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
      if (e.toString().contains('401')) {
        throw Exception('Código inválido o expirado');
      } else {
        throw Exception('Error al resetear contraseña: $e');
      }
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
