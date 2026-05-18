import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/song_model.dart';

class SoundCloudService {
  // static const String clientId = '5S6lc0DNynNbQjkTQNDNtDDmWqdo1v0R';
  static const String clientId = 'yNSW5UvBmb1A5j7qPUtIMuB9Itx3jsOC';
  static const String baseUrl = 'https://api-v2.soundcloud.com';

  // Lấy danh sách bài hát
  static Future<List<Song>> searchTracks(String query) async {
    final url = Uri.parse('$baseUrl/search/tracks?q=$query&client_id=$clientId&limit=50');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> collection = data['collection'];

        // Lọc bỏ những bài bị khóa media, sau đó map dữ liệu
        return collection.where((item) => item['media'] != null).map((item) {

          // Lấy đường link chứa file âm thanh (transcoding)
          String transcodingUrl = '';
          final transcodings = item['media']['transcodings'] as List;
          if (transcodings.isNotEmpty) {
            // Ưu tiên chuẩn progressive (mp3) để ExoPlayer dễ đọc nhất
            final progressive = transcodings.firstWhere(
                  (t) => t['format']['protocol'] == 'progressive',
              orElse: () => transcodings.first,
            );
            transcodingUrl = '${progressive['url']}?client_id=$clientId';
          }

          return Song(
            id: item['id'].toString(),
            title: item['title'] ?? 'Unknown',
            artist: item['user']['username'] ?? 'Unknown',
            albumArtUrl: item['artwork_url']?.replaceAll('large', 't500x500') ?? 'https://via.placeholder.com/500',
            audioUrl: transcodingUrl, // Tạm thời lưu link giải mã vào đây
            duration: Duration(milliseconds: item['duration'] ?? 0),
          );
        }).toList();
      }
    } catch (e) {
      print("Lỗi khi tìm kiếm SoundCloud: $e");
    }
    return [];
  }

  // HÀM MỚI: Lấy link MP3/HLS trực tiếp từ máy chủ SoundCloud
  static Future<String?> getRealStreamUrl(String transcodingUrl) async {
    if (transcodingUrl.isEmpty) return null;
    try {
      final response = await http.get(Uri.parse(transcodingUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['url']; // Trả về link MP3/HLS thật sự để phát
      }
    } catch (e) {
      print("Lỗi giải mã link stream: $e");
    }
    return null;
  }
}