import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song_model.dart';

class AudioController extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<Song> _playlist = [];
  int _currentIndex = 0;
  bool _isPlaying = false;

  Stream<Duration> get positionStream => _audioPlayer.positionStream;
  Stream<Duration> get bufferedPositionStream => _audioPlayer.bufferedPositionStream;
  Stream<Duration?> get durationStream => _audioPlayer.durationStream;
  List<Song> get playlist => _playlist;

  AudioPlayer get audioPlayer => _audioPlayer;
  Song? get currentSong => _playlist.isNotEmpty ? _playlist[_currentIndex] : null;
  bool get isPlaying => _isPlaying;

  AudioController() {
    // Lắng nghe trạng thái phát nhạc từ just_audio
    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
    });
  }

  void loadPlaylist(List<Song> songs) {
    _playlist = songs;
    if (_playlist.isNotEmpty) {
      _setAudioSource(_playlist[_currentIndex].audioUrl);
    }
  }

  Future<void> _setAudioSource(String url) async {
    try {
      await _audioPlayer.setUrl(url);
    } catch (e) {
      print("Lỗi tải bài hát: $e");
    }
  }

  void playPause() {
    if (_audioPlayer.playing) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play();
    }
  }

  void playSongAtIndex(int index) {
    if (index >= 0 && index < _playlist.length) {
      _currentIndex = index;
      _setAudioSource(_playlist[_currentIndex].audioUrl);
      _audioPlayer.play();
      notifyListeners();
    }
  }
  // Hàm tua nhạc
  void seek(Duration position) {
    _audioPlayer.seek(position);
  }

  // Chuyển bài tiếp theo
  void playNext() {
    if (_currentIndex < _playlist.length - 1) {
      playSongAtIndex(_currentIndex + 1);
    }
  }

  // Quay lại bài trước
  void playPrevious() {
    if (_currentIndex > 0) {
      playSongAtIndex(_currentIndex - 1);
    }
  }
}