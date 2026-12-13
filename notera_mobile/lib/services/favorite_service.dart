import 'dart:async';
import 'dart:convert';

import '../config/api_client.dart';
import '../config/api_config.dart';
import '../models/favorite_song.dart';
import 'auth_service.dart';

class FavoriteService {
  final AuthService _authService = AuthService();
  static const Duration _timeout = Duration(seconds: 20);

  /// Aktif kullanıcının JWT token'ını alarak Authorization header'ı hazırlar
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Oturum bulunamadı. Lütfen tekrar giriş yapın.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// 1. Kullanıcının tüm favori şarkılarını getirir (GET /api/favorites)
  Future<List<FavoriteSong>> getMyFavorites() async {
    final headers = await _getAuthHeaders();
    final client = await ApiClient.create();

    try {
      final response = await client
          .get(Uri.parse('${ApiConfig.baseUrl}/favorites'), headers: headers)
          .timeout(_timeout);

      if (response.statusCode == 401) {
        throw Exception('Oturum süreniz doldu. Lütfen tekrar giriş yapın.');
      }

      if (response.statusCode != 200) {
        throw Exception('Favoriler yüklenemedi (${response.statusCode}).');
      }

      final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((item) => FavoriteSong.fromJson(item as Map<String, dynamic>))
          .toList();
    } finally {
      client.close();
    }
  }

  /// 2. Belirli bir şarkının favorilerde olup olmadığını kontrol eder (GET /api/favorites/check/{songId})
  Future<bool> checkFavorite(int songId) async {
    final headers = await _getAuthHeaders();
    final client = await ApiClient.create();

    try {
      final response = await client
          .get(
            Uri.parse('${ApiConfig.baseUrl}/favorites/check/$songId'),
            headers: headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 401) {
        throw Exception('Oturum süreniz doldu.');
      }

      if (response.statusCode != 200) {
        throw Exception('Favori durumu kontrol edilemedi.');
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      return (data['isFavorite'] ?? data['IsFavorite'] ?? false) as bool;
    } finally {
      client.close();
    }
  }

  /// 3. Şarkıyı favorilere ekler (POST /api/favorites/{songId})
  Future<bool> addFavorite(int songId) async {
    final headers = await _getAuthHeaders();
    final client = await ApiClient.create();

    try {
      final response = await client
          .post(
            Uri.parse('${ApiConfig.baseUrl}/favorites/$songId'),
            headers: headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 401) {
        throw Exception('Oturum süreniz doldu. Lütfen tekrar giriş yapın.');
      }

      if (response.statusCode == 404) {
        throw Exception('Şarkı bulunamadı.');
      }

      if (response.statusCode != 200) {
        throw Exception('Favorilere eklenemedi (${response.statusCode}).');
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      return (data['isFavorite'] ?? true) as bool;
    } finally {
      client.close();
    }
  }

  /// 4. Şarkıyı favorilerden çıkarır (DELETE /api/favorites/{songId})
  Future<bool> removeFavorite(int songId) async {
    final headers = await _getAuthHeaders();
    final client = await ApiClient.create();

    try {
      final response = await client
          .delete(
            Uri.parse('${ApiConfig.baseUrl}/favorites/$songId'),
            headers: headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 401) {
        throw Exception('Oturum süreniz doldu. Lütfen tekrar giriş yapın.');
      }

      if (response.statusCode != 200) {
        throw Exception('Favorilerden çıkarılamadı (${response.statusCode}).');
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      return (data['isFavorite'] ?? false) as bool;
    } finally {
      client.close();
    }
  }
}
