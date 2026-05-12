class Song {
  final String id;
  final String title;
  final String artist;
  final String albumArtUrl; // Đường dẫn ảnh bìa
  final String audioUrl;    // Đường dẫn file nhạc (local hoặc network)
  final Duration duration;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.albumArtUrl,
    required this.audioUrl,
    required this.duration,
  });

  // Hỗ trợ parse dữ liệu từ JSON (chuẩn bị cho việc gọi API sau này)
  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'],
      title: json['title'],
      artist: json['artist'],
      albumArtUrl: json['albumArtUrl'],
      audioUrl: json['audioUrl'],
      duration: Duration(seconds: json['durationInSeconds']),
    );
  }
}
