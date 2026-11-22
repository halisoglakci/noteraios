import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';

import 'dart:io';

class RecognitionScreen extends StatefulWidget {
  const RecognitionScreen({super.key});

  @override
  State<RecognitionScreen> createState() => _RecognitionScreenState();
}

class _RecognitionScreenState extends State<RecognitionScreen> {
  final AudioRecorder recorder = AudioRecorder();
  final AudioPlayer player = AudioPlayer();

  String? recordedFilePath;

  bool isRecording = false;

  Future<void> _startRecording() async {
    try {
      final hasPermission = await recorder.hasPermission();

      if (!hasPermission) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mikrofon izni verilmedi.')),
        );
        return;
      }

      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/notera_recording.m4a';

      await recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );

      if (!mounted) return;

      setState(() {
        isRecording = true;
        recordedFilePath = null;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Kayıt başlatılamadı: $e')));
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await recorder.stop();
      if (path != null && !await File(path).exists()) {
        throw Exception('Kayıt dosyası oluşturulamadı.');
      }

      if (!mounted) return;

      setState(() {
        isRecording = false;
        recordedFilePath = path;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            path != null
                ? 'Ses kaydedildi: $path'
                : 'Kayıt dosyası oluşturulamadı.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Kayıt durdurulamadı: $e')));
    }
  }

  Future<void> _playRecording() async {
    if (recordedFilePath == null) return;

    try {
      final file = File(recordedFilePath!);

      if (!await file.exists()) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ses dosyası bulunamadı.')),
        );
        return;
      }

      await player.stop();

      await player.play(DeviceFileSource(recordedFilePath!));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ses oynatılamadı: $e')));
    }
  }

  @override
  void dispose() {
    recorder.dispose();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Müzik Tanıma')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.music_note, size: 90, color: Colors.blue),
              const SizedBox(height: 24),
              const Text(
                'Hangi şarkı çalıyor?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Müziği tanımak için aşağıdaki butona basın.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              ElevatedButton.icon(
                onPressed: isRecording ? _stopRecording : _startRecording,
                icon: Icon(isRecording ? Icons.stop : Icons.mic),
                label: Text(isRecording ? 'Kaydı Durdur' : 'Dinlemeyi Başlat'),
              ),

              const SizedBox(height: 16),

              if (recordedFilePath != null && !isRecording)
                OutlinedButton.icon(
                  onPressed: _playRecording,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Kaydı Dinle'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
