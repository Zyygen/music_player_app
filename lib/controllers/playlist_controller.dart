import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/playlist_model.dart';
import '../models/song_model.dart';

class PlaylistController extends ChangeNotifier {
  List<Playlist> _myPlaylists = [];

  // Getter để các UI Component lắng nghe dữ liệu
  List<Playlist> get myPlaylists => _myPlaylists;

  PlaylistController() {
    // Tự động nạp dữ liệu từ bộ nhớ máy khi khởi tạo Controller
    _loadPlaylistsFromStorage();
  }

  // ==========================================
  // XỬ LÝ DỮ LIỆU LOCAL STORAGE (SHARED PREFERENCES)
  // ==========================================

  Future<void> _loadPlaylistsFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString('user_playlists');

    if (savedData != null) {
      final List<dynamic> decodedData = json.decode(savedData);

      _myPlaylists = decodedData.map((item) {
        return Playlist(
          id: item['id'],
          name: item['name'],
          songs: (item['songs'] as List).map((s) => Song(
            id: s['id'],
            title: s['title'],
            artist: s['artist'],
            albumArtUrl: s['albumArtUrl'],
            audioUrl: s['audioUrl'],
            duration: Duration(seconds: s['durationInSeconds']),
          )).toList(),
        );
      }).toList();

      notifyListeners();
    }
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();

    // Map object thành JSON để lưu trữ
    final data = _myPlaylists.map((p) => {
      'id': p.id,
      'name': p.name,
      'songs': p.songs.map((s) => {
        'id': s.id,
        'title': s.title,
        'artist': s.artist,
        'albumArtUrl': s.albumArtUrl,
        'audioUrl': s.audioUrl,
        'durationInSeconds': s.duration.inSeconds,
      }).toList(),
    }).toList();

    await prefs.setString('user_playlists', json.encode(data));
  }

  // ==========================================
  // LOGIC NGHIỆP VỤ (CRUD PLAYLIST)
  // ==========================================

  // 1. Tạo danh sách phát mới
  void createNewPlaylist(String name) {
    final newPlaylist = Playlist(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      songs: [],
    );
    _myPlaylists.add(newPlaylist);

    _saveToStorage(); // Cập nhật bộ nhớ
    notifyListeners(); // Báo cho UI render lại

    // TODO (Tương lai): Gửi API POST lên Server Laravel
  }

  // 2. Xóa danh sách phát
  void deletePlaylist(String playlistId) {
    _myPlaylists.removeWhere((p) => p.id == playlistId);

    _saveToStorage();
    notifyListeners();
  }

  // 3. Thêm bài hát vào danh sách phát
  void addSongToPlaylist(String playlistId, Song song) {
    final playlist = _myPlaylists.firstWhere((p) => p.id == playlistId);

    // Kiểm tra trùng lặp để tránh add 1 bài nhiều lần
    if (!playlist.songs.any((s) => s.id == song.id)) {
      playlist.songs.add(song);

      _saveToStorage();
      notifyListeners();

      // TODO (Tương lai): Gửi request PUT/PATCH lên Server
    }
  }

  // 4. Xóa bài hát khỏi danh sách phát
  void removeSongFromPlaylist(String playlistId, String songId) {
    final playlist = _myPlaylists.firstWhere((p) => p.id == playlistId);
    playlist.songs.removeWhere((s) => s.id == songId);

    _saveToStorage();
    notifyListeners();
  }

  // 5. Tạo link chia sẻ
  String generateShareLink(String playlistId) {
    // Trả về một URL Deep Link để người khác có thể mở thẳng vào app
    return "https://yourmusicapp.com/playlist/$playlistId";
  }

  // 6. Đổi tên danh sách phát
  void renamePlaylist(String playlistId, String newName) {
    final index = _myPlaylists.indexWhere((p) => p.id == playlistId);
    if (index != -1) {
      final oldPlaylist = _myPlaylists[index];

      // Tạo object Playlist mới để ghi đè (Tránh lỗi final setter)
      _myPlaylists[index] = Playlist(
        id: oldPlaylist.id, // Giữ nguyên ID cũ
        name: newName,      // Cập nhật tên mới
        songs: oldPlaylist.songs, // Giữ nguyên danh sách nhạc
      );

      _saveToStorage();
      notifyListeners();
    }
  }
}