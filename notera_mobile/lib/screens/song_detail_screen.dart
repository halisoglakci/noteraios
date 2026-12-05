import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/song.dart';
import '../models/song_note.dart';
import '../services/note_service.dart';
import 'note_viewer_screen.dart';

class SongDetailScreen extends StatefulWidget {
  final Song song;

  const SongDetailScreen({super.key, required this.song});

  @override
  State<SongDetailScreen> createState() => _SongDetailScreenState();
}

class _SongDetailScreenState extends State<SongDetailScreen> {
  final NoteService _noteService = NoteService();
  late Future<List<SongNote>> _instrumentsFuture;

  @override
  void initState() {
    super.initState();
    _loadInstruments();
  }

  void _loadInstruments() {
    setState(() {
      _instrumentsFuture = _noteService.getNotesBySong(widget.song.id);
    });
  }

  /// Backend'den gelen göreceli görsel yolunu (/images/instruments/guitar.png)
  /// emülatörün erişebileceği tam URL'ye dönüştürür.
  String? _resolveImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.trim().isEmpty) return null;
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }
    final rootUrl = ApiConfig.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    final normalizedPath = imageUrl.startsWith('/') ? imageUrl : '/$imageUrl';
    return '$rootUrl$normalizedPath';
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;

    return Scaffold(
      appBar: AppBar(title: const Text('Şarkı Detayı')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              song.title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Sanatçı: ${song.artist}',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Enstrüman Seçimi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: _loadInstruments,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Yenile',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<SongNote>>(
                future: _instrumentsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 42,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString().replaceFirst(
                              'Exception: ',
                              '',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _loadInstruments,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Tekrar Dene'),
                          ),
                        ],
                      ),
                    );
                  }

                  final instruments = snapshot.data ?? [];

                  // Nota bulunamadı durumunun kullanıcıya gösterilmesi
                  if (instruments.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.music_off,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Bu şarkı için henüz nota kaydı bulunamadı.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: instruments.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = instruments[index];
                      final fullImageUrl = _resolveImageUrl(item.imageUrl);

                      return Card(
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 48,
                              height: 48,
                              color: Colors.grey.shade100,
                              child: fullImageUrl != null
                                  ? Image.network(
                                      fullImageUrl,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) =>
                                          const Icon(Icons.music_note),
                                    )
                                  : const Icon(Icons.music_note),
                            ),
                          ),
                          title: Text(
                            item.instrumentName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: (item.key != null && item.key!.isNotEmpty)
                              ? Text('Karar Sesi: ${item.key}')
                              : const Text(
                                  'Notaları görüntülemek için dokunun',
                                ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NoteViewerScreen(
                                  songId: song.id,
                                  songTitle: song.title,
                                  selectedInstrument: item,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
