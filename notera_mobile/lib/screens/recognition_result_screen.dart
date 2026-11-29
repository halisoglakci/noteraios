import 'package:flutter/material.dart';
import '../models/recognition_result.dart';

class RecognitionResultScreen extends StatelessWidget {
  final RecognitionResult result;

  const RecognitionResultScreen({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final recognized = result.success && result.isRecognized;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tanıma Sonucu'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                recognized
                    ? Icons.check_circle_outline
                    : Icons.music_off,
                size: 90,
                color: recognized ? Colors.green : Colors.orange,
              ),
              const SizedBox(height: 20),

              Text(
                recognized
                    ? 'Şarkı Tanındı!'
                    : result.success
                        ? 'Şarkı Tanınamadı'
                        : 'Tanıma Başarısız',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 24),

              if (recognized) ...[
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.music_note),
                        title: const Text('Şarkı Adı'),
                        subtitle: Text(
                          result.title ?? 'Bilinmiyor',
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: const Text('Sanatçı'),
                        subtitle: Text(
                          result.artist ?? 'Bilinmiyor',
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.album),
                        title: const Text('Albüm'),
                        subtitle: Text(
                          result.album ?? 'Bilinmiyor',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Card(
                  child: ListTile(
                    leading: Icon(
                      result.hasDatabaseMatch
                          ? Icons.check_circle
                          : Icons.info_outline,
                      color: result.hasDatabaseMatch
                          ? Colors.green
                          : Colors.orange,
                    ),
                    title: const Text('Arşiv Durumu'),
                    subtitle: Text(
                      result.hasDatabaseMatch
                          ? 'Şarkı Notera arşivinde mevcut.'
                          : 'Şarkı Notera arşivinde bulunamadı.',
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),

              Text(
                result.message,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}