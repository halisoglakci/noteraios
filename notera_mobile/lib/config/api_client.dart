import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

class ApiClient {
  static Future<http.Client> create() async {
    if (kDebugMode) {
      final certificate = await rootBundle.load(
        'assets/certificates/notera-dev.pem',
      );

      final context = SecurityContext(
        withTrustedRoots: true,
      );

      context.setTrustedCertificatesBytes(
        certificate.buffer.asUint8List(
          certificate.offsetInBytes,
          certificate.lengthInBytes,
        ),
      );

      return IOClient(
        HttpClient(context: context),
      );
    }

    return http.Client();
  }
}