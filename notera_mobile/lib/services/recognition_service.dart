import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/recognition_result.dart';

class RecognitionService {
  Future<RecognitionResult> identifySong(String filePath) async {
    final file = File(filePath);

    // Ses dosyasının varlığını kontrol et.
    if (!await file.exists()) {
      throw Exception('Ses dosyası bulunamadı.');
    }

    // API adresini oluştur.
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/recognition/identify',
    );

    // Multipart POST isteğini hazırla.
    final request = http.MultipartRequest('POST', uri);

    // Ses dosyasını isteğe ekle.
    request.files.add(
      await http.MultipartFile.fromPath(
        'audioFile',
        filePath,
      ),
    );

    try {
      // İsteği backend'e gönder.
      final response = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final responseBody = await response.stream
          .bytesToString()
          .timeout(const Duration(seconds: 60));

      // Başarılı yanıtı Dart modeline dönüştür.
      if (response.statusCode == 200) {
        final json = jsonDecode(responseBody)
            as Map<String, dynamic>;

        return RecognitionResult.fromJson(json);
      }

      throw Exception(
        'Müzik tanıma başarısız. HTTP: ${response.statusCode}',
      );
    } on TimeoutException {
      throw Exception('Sunucu yanıt vermedi. Tekrar deneyin.');
    } on SocketException {
      throw Exception('Sunucuya bağlanılamadı.');
    } on http.ClientException {
      throw Exception('API bağlantı hatası oluştu.');
    }
  }
}