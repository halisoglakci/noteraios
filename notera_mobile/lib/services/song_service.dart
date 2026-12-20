import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_client.dart';
import '../config/api_config.dart';
import '../models/song.dart';
import 'auth_service.dart';

class SongService {
  final AuthService _authService = AuthService();

  static const Duration _timeout = Duration(seconds: 20);

  String get _baseUrl => '${ApiConfig.baseUrl}/mobile/admin/songs';

  // JWT token ile yetkilendirme başlıklarını hazırlar.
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

  // 1. Tüm şarkıları getirir.
  Future<List<Song>> getSongs() async {
    final headers = await _getAuthHeaders();
    final client = await ApiClient.create();

    try {
      final response = await client
          .get(Uri.parse(_baseUrl), headers: headers)
          .timeout(_timeout);

      _checkResponse(response, 200);

      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => Song.fromJson(item as Map<String, dynamic>))
          .toList();
    } finally {
      client.close();
    }
  }

  // 2. ID üzerinden şarkı bilgilerini getirir.
  Future<Song> getSongById(int id) async {
    final headers = await _getAuthHeaders();
    final client = await ApiClient.create();

    try {
      final response = await client
          .get(Uri.parse('$_baseUrl/$id'), headers: headers)
          .timeout(_timeout);

      _checkResponse(response, 200);

      return Song.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } finally {
      client.close();
    }
  }

  // 3. Yeni şarkı oluşturur.
  Future<Song> createSong(Song song) async {
    final headers = await _getAuthHeaders();
    final client = await ApiClient.create();

    try {
      final response = await client
          .post(
            Uri.parse(_baseUrl),
            headers: headers,
            body: jsonEncode(song.toJson()),
          )
          .timeout(_timeout);

      _checkResponse(response, 201);

      return Song.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } finally {
      client.close();
    }
  }

  // 4. Mevcut şarkıyı günceller.
  Future<void> updateSong(Song song) async {
    final headers = await _getAuthHeaders();
    final client = await ApiClient.create();

    try {
      final response = await client
          .put(
            Uri.parse('$_baseUrl/${song.id}'),
            headers: headers,
            body: jsonEncode(song.toJson()),
          )
          .timeout(_timeout);

      _checkResponse(response, 204);
    } finally {
      client.close();
    }
  }

  // 5. Şarkıyı siler.
  Future<void> deleteSong(int id) async {
    final headers = await _getAuthHeaders();
    final client = await ApiClient.create();

    try {
      final response = await client
          .delete(Uri.parse('$_baseUrl/$id'), headers: headers)
          .timeout(_timeout);

      _checkResponse(response, 204);
    } finally {
      client.close();
    }
  }

  // HTTP durum kodlarını kontrol eder.
  void _checkResponse(http.Response response, int expectedStatus) {
    if (response.statusCode == expectedStatus) {
      return;
    }

    switch (response.statusCode) {
      case 400:
        throw Exception(
          _getErrorMessage(response.body, 'Geçersiz şarkı bilgileri.'),
        );

      case 401:
        throw Exception('Oturum süreniz doldu. Lütfen tekrar giriş yapın.');

      case 403:
        throw Exception(
          'Bu işlemi gerçekleştirmek için Admin yetkisi gereklidir.',
        );

      case 404:
        throw Exception(_getErrorMessage(response.body, 'Şarkı bulunamadı.'));

      default:
        throw Exception('Sunucu hatası (${response.statusCode}).');
    }
  }

  // Backend doğrulama mesajlarını ayrıştırır.
  String _getErrorMessage(String body, String fallback) {
    try {
      final data = jsonDecode(body);

      if (data is Map<String, dynamic>) {
        final errors = data['errors'];

        if (errors is Map && errors.isNotEmpty) {
          return errors.values
              .expand((value) => value is List ? value : [value])
              .join('\n');
        }

        return data['message']?.toString() ?? fallback;
      }
    } catch (_) {
      // JSON formatında olmayan yanıtlar.
    }

    return fallback;
  }
}
