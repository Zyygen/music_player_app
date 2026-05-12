import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/song_model.dart';

class SoundCloudService {
  // Thay bằng Client ID thật của bạn từ SoundCloud Developers
  static const String clientId = 'YOUR_SOUNDCLOUD_CLIENT_ID';
  static const String baseUrl = 'https://api-v2.soundcloud.com';

  // Tìm kiếm bài hát theo từ khóa (Tên bài, Nghệ sĩ)
  static Future<List<Song>> searchTracks(String query) async {
    final url = Uri.parse('$baseUrl/search/tracks?q=$query&client_id=$clientId&limit=20');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> collection = data['collection'];

        return collection.map((item) {
          return Song(
            id: item['id'].toString(),
            title: item['title'] ?? 'Unknown Title',
            artist: item['user']['username'] ?? 'Unknown Artist',
            albumArtUrl: item['artwork_url']?.replaceAll('large', 't500x500') ?? 'https://via.placeholder.com/500', // Lấy ảnh nét hơn
            // Format URL để stream nhạc qua just_audio
            audioUrl: '${item['stream_url']}?client_id=$clientId',
            duration: Duration(milliseconds: item['duration'] ?? 0),
          );
        }).toList();
      }
    } catch (e) {
      print("Lỗi khi tìm kiếm SoundCloud: $e");
    }
    return [];
  }
}