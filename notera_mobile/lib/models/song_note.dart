class SongNote {
  final int id;
  final int songId;
  final int instrumentId;
  final String instrumentName;
  final String? imageUrl;
  final String? key;
  final String? content;

  const SongNote({
    required this.id,
    required this.songId,
    required this.instrumentId,
    required this.instrumentName,
    this.imageUrl,
    this.key,
    this.content,
  });

  factory SongNote.fromJson(Map<String, dynamic> json) {
    return SongNote(
      id: (json['id'] as num?)?.toInt() ?? 0,
      songId: (json['songId'] as num?)?.toInt() ?? 0,
      instrumentId: (json['instrumentId'] as num?)?.toInt() ?? 0,
      instrumentName:
          (json['instrumentName'] as String?) ?? 'Bilinmeyen Enstrüman',
      imageUrl: json['imageUrl'] as String?,
      key: json['key'] as String?,
      content: json['content'] as String?,
    );
  }
}
