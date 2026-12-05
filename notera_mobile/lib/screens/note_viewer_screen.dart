import 'package:flutter/material.dart';

import '../models/song_note.dart';
import '../services/note_service.dart';

class NoteViewerScreen extends StatefulWidget {
  final int songId;
  final String songTitle;
  final SongNote selectedInstrument;

  const NoteViewerScreen({
    super.key,
    required this.songId,
    required this.songTitle,
    required this.selectedInstrument,
  });

  @override
  State<NoteViewerScreen> createState() => _NoteViewerScreenState();
}

class _NoteViewerScreenState extends State<NoteViewerScreen> {
  final NoteService _noteService = NoteService();
  late Future<SongNote> _noteFuture;

  @override
  void initState() {
    super.initState();
    _noteFuture = _noteService.getNoteByInstrument(
      widget.songId,
      widget.selectedInstrument.instrumentId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.selectedInstrument.instrumentName} Notaları'),
      ),
      body: FutureBuilder<SongNote>(
        future: _noteFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.music_off, size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString().replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          }

          final note = snapshot.data;
          final musicXml = note?.content ?? '';

          if (musicXml.trim().isEmpty) {
            return const Center(
              child: Text('Bu enstrüman için nota içeriği bulunamadı.'),
            );
          }

          // TODO (Halis): musicXml içeriğini OpenSheetMusicDisplay / WebView ile porteli nota olarak çizdir ve zoom kontrolleri ekle.
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.songTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enstrüman: ${widget.selectedInstrument.instrumentName}'
                  '${widget.selectedInstrument.key != null && widget.selectedInstrument.key!.isNotEmpty ? ' • Karar Sesi: ${widget.selectedInstrument.key}' : ''}',
                  style: const TextStyle(color: Colors.grey),
                ),
                const Divider(height: 24),
                const Text(
                  'MusicXML Verisi Alındı (Görselleştirme Bekleniyor):',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        musicXml,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
