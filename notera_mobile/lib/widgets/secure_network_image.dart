import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../config/api_client.dart';

class SecureNetworkImage extends StatefulWidget {
  final String url;

  const SecureNetworkImage({super.key, required this.url});

  @override
  State<SecureNetworkImage> createState() => _SecureNetworkImageState();
}

class _SecureNetworkImageState extends State<SecureNetworkImage> {
  late Future<Uint8List> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = _loadImage();
  }

  @override
  void didUpdateWidget(covariant SecureNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.url != widget.url) {
      _imageFuture = _loadImage();
    }
  }

  Future<Uint8List> _loadImage() async {
    final client = await ApiClient.create();

    try {
      final response = await client
          .get(Uri.parse(widget.url))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('Görsel yüklenemedi: ${response.statusCode}');
      }

      return response.bodyBytes;
    } finally {
      client.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Image.memory(
            snapshot.data!,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(Icons.music_note),
          );
        }

        if (snapshot.hasError) {
          return const Icon(Icons.music_note);
        }

        return const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
    );
  }
}
