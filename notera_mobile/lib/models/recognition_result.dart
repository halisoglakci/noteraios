class RecognitionResult {
  final bool success;
  final bool isRecognized;
  final String? title;
  final String? artist;
  final String? album;
  final String? songLink;
  final int? matchedSongId;
  final bool hasDatabaseMatch;
  final String message;

  const RecognitionResult({
    required this.success,
    required this.isRecognized,
    this.title,
    this.artist,
    this.album,
    this.songLink,
    this.matchedSongId,
    required this.hasDatabaseMatch,
    required this.message,
  });

  factory RecognitionResult.fromJson(Map<String, dynamic> json) {
    return RecognitionResult(
      success: json['success'] as bool? ?? false,
      isRecognized: json['isRecognized'] as bool? ?? false,
      title: json['title'] as String?,
      artist: json['artist'] as String?,
      album: json['album'] as String?,
      songLink: json['songLink'] as String?,
      matchedSongId: json['matchedSongId'] as int?,
      hasDatabaseMatch: json['hasDatabaseMatch'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }
}
