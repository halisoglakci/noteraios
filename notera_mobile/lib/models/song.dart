class Song {
  final int id;
  final String title;
  final String artist;
  final String? album;
  final String? youtubeUrl;
  final DateTime? createdAt;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.youtubeUrl,
    this.createdAt,
  });

  // API'den gelen JSON verisini Song nesnesine dönüştürür.
  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Bilinmeyen Şarkı',
      artist: json['artist'] ?? 'Bilinmeyen Sanatçı',
      album: json['album'] as String?,
      youtubeUrl: json['youtubeUrl'] as String?,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }

  // Şarkı ekleme ve güncelleme işlemleri için JSON oluşturur.
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'artist': artist,
      'album': album,
      'youtubeUrl': youtubeUrl,
    };
  }
}
