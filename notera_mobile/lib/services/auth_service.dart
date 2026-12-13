import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../config/api_client.dart';
import '../models/app_user.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'jwt_token';
  static const _timeout = Duration(seconds: 20);

  // 1. Kullanıcı kaydı
  Future<void> register({
    required String userName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final client = await ApiClient.create();

    try {
      final response = await client.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/register'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'userName': userName,
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
        }),
      ).timeout(_timeout);

      final data = _decodeResponse(response.body);

      if (response.statusCode != 201 ||
          data['success'] != true) {
        throw Exception(
          _getErrorMessage(data, 'Kayıt başarısız.'),
        );
      }
    } finally {
      client.close();
    }
  }

  // 2. Kullanıcı girişi
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final client = await ApiClient.create();

    try {
      final response = await client.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(_timeout);

      final data = _decodeResponse(response.body);

      if (response.statusCode != 200 ||
          data['success'] != true) {
        throw Exception(
          _getErrorMessage(data, 'Giriş başarısız.'),
        );
      }

      final token = data['token'] as String;
      final user = AppUser.fromJson(
        data['user'] as Map<String, dynamic>,
      );

      await _storage.write(
        key: _tokenKey,
        value: token,
      );

      return user;
    } finally {
      client.close();
    }
  }

  // 3. Saklanan JWT token'ını alma
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // 4. Mevcut oturumu doğrulama
  Future<AppUser?> getCurrentUser() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    final client = await ApiClient.create();

    try {
      final response = await client.get(
        Uri.parse('${ApiConfig.baseUrl}/auth/me'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await logout();
        return null;
      }

      final data = _decodeResponse(response.body);

      if (response.statusCode != 200 ||
          data['success'] != true) {
        throw Exception(
          _getErrorMessage(
            data,
            'Oturum doğrulanamadı.',
          ),
        );
      }

      return AppUser.fromJson(
        data['user'] as Map<String, dynamic>,
      );
    } finally {
      client.close();
    }
  }

  // 5. Kullanıcı çıkışı
  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }

  // 6. JSON yanıtını ayrıştırma
  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final data = jsonDecode(body);

      if (data is Map<String, dynamic>) {
        return data;
      }
    } catch (_) {
      // JSON olmayan sunucu yanıtları
    }

    return {};
  }

  // 7. API hata mesajlarını düzenleme
  String _getErrorMessage(
    Map<String, dynamic> data,
    String fallback,
  ) {
    final errors = data['errors'];

    if (errors is List && errors.isNotEmpty) {
      return errors.join('\n');
    }

    if (errors is Map && errors.isNotEmpty) {
      return errors.values
          .expand((value) =>
              value is List ? value : [value])
          .join('\n');
    }

    return data['message']?.toString() ?? fallback;
  }
}