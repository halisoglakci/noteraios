import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../services/recognition_service.dart';
import 'recognition_result_screen.dart';

class RecognitionScreen extends StatefulWidget {
  const RecognitionScreen({super.key});

  @override
  State<RecognitionScreen> createState() => _RecognitionScreenState();
}

class _RecognitionScreenState extends State<RecognitionScreen> {
  static const int _maxRecordSeconds = 10;
  static const int _minRecordSeconds = 3;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  final RecognitionService _recognitionService = RecognitionService();

  bool _isIdentifying = false;

  String? _recordedFilePath;
  bool _isRecording = false;
  bool _isPlaying = false;
  int _elapsedSeconds = 0;
  Timer? _recordTimer;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() => _isPlaying = false);
    });
  }

  Future<void> _startRecording() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (!mounted) return;
        _showMessage(
          'Mikrofon izni verilmedi. Lütfen uygulama ayarlarından izin verin.',
        );
        return;
      }

      if (_isPlaying) {
        await _player.stop();
        _isPlaying = false;
      }

      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/notera_rec_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: path,
      );

      if (!mounted) return;
      setState(() {
        _isRecording = true;
        _recordedFilePath = null;
        _elapsedSeconds = 0;
      });

      _recordTimer?.cancel();
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() => _elapsedSeconds++);

        if (_elapsedSeconds >= _maxRecordSeconds) {
          await _stopRecording(autoStopped: true);
        }
      });
    } catch (e) {
      if (!mounted) return;
      _showMessage('Kayıt başlatılamadı: $e');
    }
  }

  Future<void> _stopRecording({bool autoStopped = false}) async {
    _recordTimer?.cancel();
    try {
      final path = await _recorder.stop();
      final recordedDuration = _elapsedSeconds;

      if (!mounted) return;

      if (path == null || !await File(path).exists()) {
        setState(() {
          _isRecording = false;
          _recordedFilePath = null;
        });
        _showMessage('Ses kaydı dosyası oluşturulamadı.');
        return;
      }

      if (recordedDuration < _minRecordSeconds) {
        await File(path).delete();
        setState(() {
          _isRecording = false;
          _recordedFilePath = null;
        });
        _showMessage(
          'Kayıt çok kısa. En az $_minRecordSeconds saniye kayıt alın.',
        );
        return;
      }

      setState(() {
        _isRecording = false;
        _recordedFilePath = path;
      });

      _showMessage(
        autoStopped
            ? 'Maksimum süre ($_maxRecordSeconds sn) doldu, kayıt tamamlandı.'
            : 'Ses kaydı tamamlandı ($recordedDuration sn).',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRecording = false);
      _showMessage('Kayıt durdurulamadı: $e');
    }
  }

  Future<void> _togglePlayRecording() async {
    if (_recordedFilePath == null) return;

    try {
      if (_isPlaying) {
        await _player.stop();
        if (!mounted) return;
        setState(() => _isPlaying = false);
        return;
      }

      final file = File(_recordedFilePath!);
      if (!await file.exists()) {
        _showMessage('Ses dosyası bulunamadı.');
        return;
      }

      await _player.setAudioContext(
        AudioContext(
          android: AudioContextAndroid(
            isSpeakerphoneOn: true,
            audioMode: AndroidAudioMode.normal,
            usageType: AndroidUsageType.media,
            contentType: AndroidContentType.music,
          ),
        ),
      );

      await _player.setVolume(1.0);

      await _player.play(DeviceFileSource(_recordedFilePath!));
      if (!mounted) return;
      setState(() => _isPlaying = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPlaying = false);
      _showMessage('Ses oynatılamadı: $e');
    }
  }

  void _resetRecording() {
    _recordTimer?.cancel();
    if (_recordedFilePath != null) {
      final file = File(_recordedFilePath!);
      if (file.existsSync()) {
        file.deleteSync();
      }
    }
    setState(() {
      _recordedFilePath = null;
      _elapsedSeconds = 0;
      _isPlaying = false;
    });
  }

  Future<void> _identifySong() async {
    final filePath = _recordedFilePath;

    if (filePath == null || _isIdentifying || _isRecording) {
      return;
    }

    setState(() => _isIdentifying = true);

    try {
      if (_isPlaying) {
        await _player.stop();

        if (!mounted) return;
        setState(() => _isPlaying = false);
      }

      final result = await _recognitionService.identifySong(filePath);

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RecognitionResultScreen(result: result),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Müzik tanıma hatası: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    } finally {
      if (mounted) {
        setState(() => _isIdentifying = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasRecordedFile = _recordedFilePath != null && !_isRecording;

    return Scaffold(
      appBar: AppBar(title: const Text('Müzik Tanıma')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isRecording ? Icons.graphic_eq : Icons.music_note,
                size: 80,
                color: _isRecording ? Colors.redAccent : Colors.blue,
              ),
              const SizedBox(height: 20),
              Text(
                _isRecording ? 'Dinleniyor...' : 'Hangi şarkı çalıyor?',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _isRecording
                    ? 'Kayıt süresi: $_elapsedSeconds / $_maxRecordSeconds sn'
                    : 'Müziği tanımak için mikrofon butonuna basıp 5-10 saniye dinletin.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: _isRecording ? Colors.redAccent : Colors.grey[700],
                ),
              ),
              if (_isRecording) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: _elapsedSeconds / _maxRecordSeconds,
                  color: Colors.redAccent,
                  backgroundColor: Colors.redAccent.withValues(alpha: 0.2),
                ),
              ],
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: _isIdentifying
                    ? null
                    : _isRecording
                    ? () => _stopRecording()
                    : _startRecording,
                icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                label: Text(_isRecording ? 'Kaydı Durdur' : 'Dinlemeyi Başlat'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isRecording ? Colors.redAccent : null,
                  foregroundColor: _isRecording ? Colors.white : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                ),
              ),
              if (hasRecordedFile) ...[
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _isIdentifying ? null : _togglePlayRecording,
                      icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
                      label: Text(_isPlaying ? 'Durdur' : 'Kaydı Dinle'),
                    ),
                    const SizedBox(width: 12),
                    TextButton.icon(
                      onPressed: _isIdentifying ? null : _resetRecording,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Temizle'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // TODO (Halis): _recordedFilePath dosyasini POST /api/recognition/identify uc noktasina gonder
                FilledButton.icon(
                  onPressed: _isIdentifying ? null : _identifySong,
                  icon: _isIdentifying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search),
                  label: Text(
                    _isIdentifying ? 'Şarkı Tanınıyor...' : 'Şarkıyı Tanı',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
