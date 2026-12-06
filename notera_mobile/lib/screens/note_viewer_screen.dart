import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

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

  late final WebViewController _controller;

  bool _isLoading = true;
  bool _isReady = false;
  String? _error;
  double _zoom = 1.0;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..addJavaScriptChannel(
        'Notera',
        onMessageReceived: (message) {
          if (!mounted) return;

          setState(() {
            _isLoading = false;

            if (message.message == 'ready') {
              _isReady = true;
            } else {
              _error = message.message;
            }
          });
        },
      );

    _loadNote();
  }

  Future<void> _loadNote() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _isReady = false;
      _error = null;
      _zoom = 1.0;
    });

    try {
      final note = await _noteService.getNoteByInstrument(
        widget.songId,
        widget.selectedInstrument.instrumentId,
      );

      final musicXml = note.content ?? '';

      if (musicXml.trim().isEmpty) {
        throw Exception('Bu enstrüman için nota içeriği bulunamadı.');
      }

      if (!mounted) return;

      await _controller.loadHtmlString(_buildHtml(musicXml));
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  String _buildHtml(String musicXml) {
    final encodedXml = base64Encode(utf8.encode(musicXml));

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport"
        content="width=device-width, initial-scale=1.0">

  <style>
html, body {
  margin: 0;
  padding: 0;
  background: white;
  overflow: auto;
}

#score {
  width: 100%;
  min-width: 300px;
  overflow: visible;
}
  </style>
</head>

<body>
  <div id="score"></div>

  <script>
    let osmd;

    async function renderScore() {
      try {
        const bytes = Uint8Array.from(
          atob('$encodedXml'),
          c => c.charCodeAt(0)
        );

        const musicXml = new TextDecoder().decode(bytes);

        osmd = new opensheetmusicdisplay.OpenSheetMusicDisplay(
          document.getElementById('score'),
          {
            autoResize: false,
            drawTitle: false,
            backend: 'svg'
          }
        );

        await osmd.load(musicXml);
        osmd.render();

        Notera.postMessage('ready');

      } catch (error) {
        Notera.postMessage(
          'Nota görüntüleme hatası: ' + error.message
        );
      }
    }

    function setZoom(value) {
      if (osmd) {
        const score = document.getElementById('score');

        score.style.width =
          Math.max(window.innerWidth, window.innerWidth * value) + 'px';

        osmd.Zoom = value;
        osmd.render();
      }
    }
  </script>

  <script
    src="https://cdn.jsdelivr.net/npm/opensheetmusicdisplay@1.9.2/build/opensheetmusicdisplay.min.js"
    onload="renderScore()"
    onerror="Notera.postMessage('OSMD kütüphanesi yüklenemedi.')">
  </script>
</body>
</html>
''';
  }

  Future<void> _changeZoom(double amount) async {
    if (!_isReady) return;

    final newZoom = (_zoom + amount).clamp(0.5, 2.0).toDouble();

    try {
      await _controller.runJavaScript('setZoom($newZoom)');

      if (!mounted) return;

      setState(() {
        _zoom = newZoom;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yakınlaştırma işlemi başarısız.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.selectedInstrument.instrumentName} Notaları'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.songTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),

            Text(
              'Enstrüman: ${widget.selectedInstrument.instrumentName}'
              '${widget.selectedInstrument.key != null ? ' • Karar Sesi: ${widget.selectedInstrument.key}' : ''}',
              style: const TextStyle(color: Colors.grey),
            ),

            const Divider(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _isReady && _zoom > 0.5
                      ? () => _changeZoom(-0.1)
                      : null,
                  icon: const Icon(Icons.zoom_out),
                  tooltip: 'Uzaklaştır',
                ),
                Text(
                  '${(_zoom * 100).round()}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: _isReady && _zoom < 2.0
                      ? () => _changeZoom(0.1)
                      : null,
                  icon: const Icon(Icons.zoom_in),
                  tooltip: 'Yakınlaştır',
                ),
              ],
            ),

            const SizedBox(height: 8),

            Expanded(
              child: Stack(
                children: [
                  WebViewWidget(controller: _controller),

                  if (_isLoading)
                    const ColoredBox(
                      color: Colors.white,
                      child: Center(child: CircularProgressIndicator()),
                    ),

                  if (_error != null)
                    ColoredBox(
                      color: Colors.white,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 48,
                                color: Colors.redAccent,
                              ),
                              const SizedBox(height: 12),
                              Text(_error!, textAlign: TextAlign.center),
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                onPressed: _loadNote,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Tekrar Dene'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
