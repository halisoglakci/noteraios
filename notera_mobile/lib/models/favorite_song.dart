import 'song.dart';

class FavoriteSong {
  final int id;
  final int songId;
  final String title;
  final String artist;
  final String? album;
  final String? youtubeUrl;
  final DateTime? createdAt;

  FavoriteSong({
    required this.id,
    required this.songId,
    required this.title,
    required this.artist,
    this.album,
    this.youtubeUrl,
    this.createdAt,
  });

  factory FavoriteSong.fromJson(Map<String, dynamic> json) {
    return FavoriteSong(
      id: (json['id'] ?? json['Id'] ?? 0) as int,
      songId: (json['songId'] ?? json['SongId'] ?? 0) as int,
      title: (json['title'] ?? json['Title'] ?? '') as String,
      artist: (json['artist'] ?? json['Artist'] ?? '') as String,
      album: (json['album'] ?? json['Album']) as String?,
      youtubeUrl: (json['youtubeUrl'] ?? json['YoutubeUrl']) as String?,
      createdAt: (json['createdAt'] ?? json['CreatedAt']) != null
          ? DateTime.tryParse(
              (json['createdAt'] ?? json['CreatedAt']).toString(),
            )
          : null,
    );
  }

  Song toSong() {
    return Song(id: songId, title: title, artist: artist);
  }
}
