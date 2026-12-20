import 'package:flutter/material.dart';

import '../models/song.dart';
import '../services/auth_service.dart';
import '../services/song_service.dart';
import 'login_screen.dart';

class SongFormScreen extends StatefulWidget {
  final Song? song;

  const SongFormScreen({super.key, this.song});

  @override
  State<SongFormScreen> createState() => _SongFormScreenState();
}

class _SongFormScreenState extends State<SongFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final SongService _songService = SongService();
  final AuthService _authService = AuthService();

  late final TextEditingController _titleController;
  late final TextEditingController _artistController;
  late final TextEditingController _albumController;
  late final TextEditingController _youtubeUrlController;

  bool _isSaving = false;

  bool get _isEditMode => widget.song != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.song?.title ?? '');
    _artistController = TextEditingController(text: widget.song?.artist ?? '');
    _albumController = TextEditingController(text: widget.song?.album ?? '');
    _youtubeUrlController = TextEditingController(
      text: widget.song?.youtubeUrl ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _albumController.dispose();
    _youtubeUrlController.dispose();
    super.dispose();
  }

  String? _validateYouTubeUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    if (trimmed.length > 500) {
      return 'YouTube bağlantısı en fazla 500 karakter olabilir.';
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      return 'YouTube bağlantısı https:// ile başlamalıdır.';
    }

    const allowedHosts = {
      'youtube.com',
      'www.youtube.com',
      'm.youtube.com',
      'youtu.be',
    };

    if (!allowedHosts.contains(uri.host.toLowerCase())) {
      return 'Sadece youtube.com veya youtu.be bağlantıları kabul edilir.';
    }

    return null;
  }

  bool _isUnauthorizedError(Object error) {
    final msg = error.toString().toLowerCase();
    return msg.contains('401') ||
        msg.contains('oturum') ||
        msg.contains('süresi doldu') ||
        msg.contains('süreniz doldu');
  }

  Future<void> _handleUnauthorized() async {
    await _authService.logout();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Oturum süreniz doldu. Lütfen tekrar giriş yapın.'),
        backgroundColor: Colors.red,
      ),
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _saveSong() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final albumText = _albumController.text.trim();
    final youtubeText = _youtubeUrlController.text.trim();

    final song = Song(
      id: _isEditMode ? widget.song!.id : 0,
      title: _titleController.text.trim(),
      artist: _artistController.text.trim(),
      album: albumText.isEmpty ? null : albumText,
      youtubeUrl: youtubeText.isEmpty ? null : youtubeText,
    );

    try {
      if (_isEditMode) {
        await _songService.updateSong(song);
      } else {
        await _songService.createSong(song);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Şarkı başarıyla güncellendi.'
                : 'Şarkı başarıyla eklendi.',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      if (_isUnauthorizedError(e)) {
        await _handleUnauthorized();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Şarkıyı Düzenle' : 'Yeni Şarkı Ekle'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  enabled: !_isSaving,
                  maxLength: 200,
                  decoration: const InputDecoration(
                    labelText: 'Şarkı Adı *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.music_note),
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Şarkı adı zorunludur.';
                    }
                    if (trimmed.length > 200) {
                      return 'Şarkı adı en fazla 200 karakter olabilir.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _artistController,
                  enabled: !_isSaving,
                  maxLength: 150,
                  decoration: const InputDecoration(
                    labelText: 'Sanatçı *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Sanatçı adı zorunludur.';
                    }
                    if (trimmed.length > 150) {
                      return 'Sanatçı adı en fazla 150 karakter olabilir.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _albumController,
                  enabled: !_isSaving,
                  maxLength: 200,
                  decoration: const InputDecoration(
                    labelText: 'Albüm (İsteğe bağlı)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.album),
                  ),
                  validator: (value) {
                    if ((value?.trim().length ?? 0) > 200) {
                      return 'Albüm adı en fazla 200 karakter olabilir.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _youtubeUrlController,
                  enabled: !_isSaving,
                  maxLength: 500,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'YouTube Bağlantısı (İsteğe bağlı)',
                    hintText: 'https://www.youtube.com/watch?v=...',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.link),
                  ),
                  validator: _validateYouTubeUrl,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveSong,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      _isSaving
                          ? 'Kaydediliyor...'
                          : (_isEditMode ? 'Güncelle' : 'Kaydet'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
