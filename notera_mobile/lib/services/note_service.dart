import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../config/api_client.dart';
import '../models/song_note.dart';

class NoteService {
  /// Seçilen şarkıya ait enstrüman ve nota özetlerini getirir.
  Future<List<SongNote>> getNotesBySong(int songId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/notes/song/$songId');
    final client = await ApiClient.create();

    try {
      final response = await client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          return decoded
              .map((item) => SongNote.fromJson(item as Map<String, dynamic>))
              .toList();
        }

        return [];
      }

      if (response.statusCode == 404) {
        return [];
      }

      throw Exception(
        'Enstrüman listesi alınamadı. HTTP: ${response.statusCode}',
      );
    } on TimeoutException {
      throw Exception('Sunucu yanıt vermedi. Bağlantınızı kontrol edin.');
    } on SocketException {
      throw Exception('Sunucuya bağlanılamadı. Web API çalışıyor mu?');
    } on http.ClientException {
      throw Exception('API bağlantı hatası oluştu.');
    } finally {
      client.close();
    }
  }

  /// Şarkı ve enstrümana göre MusicXML nota içeriğini getirir.
  Future<SongNote> getNoteByInstrument(
    int songId,
    int instrumentId,
  ) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/notes/song/$songId/instrument/$instrumentId',
    );

    final client = await ApiClient.create();

    try {
      final response = await client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return SongNote.fromJson(json);
      }

      if (response.statusCode == 404) {
        throw Exception('Bu enstrüman için henüz nota kaydı bulunamadı.');
      }

      throw Exception('Nota içeriği alınamadı. HTTP: ${response.statusCode}');
    } on TimeoutException {
      throw Exception('Sunucu yanıt vermedi. Tekrar deneyin.');
    } on SocketException {
      throw Exception('Sunucuya bağlanılamadı.');
    } on http.ClientException {
      throw Exception('API bağlantı hatası oluştu.');
    } finally {
      client.close();
    }
  }
}