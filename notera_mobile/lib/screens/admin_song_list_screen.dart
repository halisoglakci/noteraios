import 'package:flutter/material.dart';

import '../models/song.dart';
import '../services/auth_service.dart';
import '../services/song_service.dart';
import 'login_screen.dart';
import 'song_form_screen.dart';

class AdminSongListScreen extends StatefulWidget {
  const AdminSongListScreen({super.key});

  @override
  State<AdminSongListScreen> createState() => _AdminSongListScreenState();
}

class _AdminSongListScreenState extends State<AdminSongListScreen> {
  final SongService _songService = SongService();
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();

  List<Song> _songs = [];
  bool _isLoading = true;
  String? _errorMessage;
  int? _deletingSongId;

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  Future<void> _loadSongs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final songs = await _songService.getSongs();
      if (!mounted) return;
      setState(() {
        _songs = songs;
      });
    } catch (e) {
      if (!mounted) return;
      if (_isUnauthorizedError(e)) {
        await _handleUnauthorized();
        return;
      }
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openCreateForm() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const SongFormScreen()),
    );
    if (result == true && mounted) {
      await _loadSongs();
    }
  }

  Future<void> _openEditForm(Song song) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => SongFormScreen(song: song)),
    );
    if (result == true && mounted) {
      await _loadSongs();
    }
  }

  Future<void> _confirmAndDelete(Song song) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Şarkıyı Sil'),
          content: Text(
            '"${song.title}" (${song.artist}) şarkısını silmek istediğinize emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Evet, Sil'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _deletingSongId = song.id;
    });

    try {
      await _songService.deleteSong(song.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${song.title}" başarıyla silindi.'),
          backgroundColor: Colors.green,
        ),
      );
      await _loadSongs();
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
          _deletingSongId = null;
        });
      }
    }
  }

  List<Song> get _filteredSongs {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _songs;
    return _songs.where((song) {
      final album = song.album?.toLowerCase() ?? '';
      return song.title.toLowerCase().contains(query) ||
          song.artist.toLowerCase().contains(query) ||
          album.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredSongs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Şarkı Yönetimi'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadSongs,
            icon: const Icon(Icons.refresh),
            tooltip: 'Yenile',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add),
        label: const Text('Şarkı Ekle'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Şarkı, sanatçı veya albüm ara...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear),
                        )
                      : null,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            Expanded(child: _buildBody(filtered)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(List<Song> filtered) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadSongs,
                child: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadSongs,
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Center(
              child: Text(
                'Gösterilecek şarkı bulunamadı.',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSongs,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final song = filtered[index];
          final isDeleting = _deletingSongId == song.id;

          return Card(
            child: ListTile(
              title: Text(
                song.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                song.album != null && song.album!.isNotEmpty
                    ? '${song.artist} • ${song.album}'
                    : song.artist,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: isDeleting
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _openEditForm(song),
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          tooltip: 'Düzenle',
                        ),
                        IconButton(
                          onPressed: () => _confirmAndDelete(song),
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: 'Sil',
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
