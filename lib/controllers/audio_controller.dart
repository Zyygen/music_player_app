import 'dart:math'; // Thư viện để lấy hàm Random cho tính năng Xáo trộn
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song_model.dart';
import '../services/soundcloud_service.dart';

// Định nghĩa 3 trạng thái lặp lại
enum RepeatState { off, all, one }

class AudioController extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<Song> _playlist = [];

  // CẬP NHẬT: Gắn giá trị mặc định là -1 (Chưa chọn bài nào) để ẩn Mini-Player lúc khởi động
  int _currentIndex = -1;
  bool _isPlaying = false;

  // Các biến quản lý Lặp và Xáo trộn
  RepeatState _repeatState = RepeatState.off;
  bool _isShuffle = false;

  // Biến bảo vệ chống chồng chéo bài hát (Race Condition)
  int _sourceLoadId = 0;

  // Getters cho thanh tiến trình
  Stream<Duration> get positionStream => _audioPlayer.positionStream;
  Stream<Duration> get bufferedPositionStream => _audioPlayer.bufferedPositionStream;
  Stream<Duration?> get durationStream => _audioPlayer.durationStream;

  // Getters cho UI
  List<Song> get playlist => _playlist;
  AudioPlayer get audioPlayer => _audioPlayer;

  // Lớp bảo vệ chống lỗi văng app
  Song? get currentSong {
    // CẬP NHẬT: Nếu playlist trống hoặc chưa chọn bài (-1) -> Trả về null để UI tự động ẩn Mini-Player
    if (_playlist.isEmpty || _currentIndex == -1) return null;
    if (_currentIndex >= _playlist.length) return _playlist[0];
    return _playlist[_currentIndex];
  }

  bool get isPlaying => _isPlaying;
  int get currentIndex => _currentIndex;
  RepeatState get repeatState => _repeatState; // Trạng thái lặp
  bool get isShuffle => _isShuffle;            // Trạng thái xáo trộn

  AudioController() {
    // Lắng nghe trạng thái phát nhạc từ just_audio
    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;

      // Xử lý tự động chuyển bài khi hát xong
      if (state.processingState == ProcessingState.completed) {
        if (_repeatState == RepeatState.off) {
          // Nếu tắt lặp lại và bài cuối cùng đã xong -> dừng nhạc
          if (_currentIndex == _playlist.length - 1) {
            _audioPlayer.stop();
            _audioPlayer.seek(Duration.zero);
          } else {
            playNext();
          }
        } else {
          // Nếu đang bật Repeat All hoặc Shuffle
          playNext();
        }
      }

      notifyListeners();
    });
  }

  void loadPlaylist(List<Song> songs) {
    _playlist = songs;

    // BẢO VỆ: Chỉ reset lại index nếu nó đang phát một bài ở ngoài giới hạn của Playlist mới
    if (_currentIndex != -1 && _currentIndex >= _playlist.length) {
      _currentIndex = 0;
    }

    // CẬP NHẬT: Xóa dòng _setAudioSource tự động ở đây để không bị load nhạc ngay khi vào app
    notifyListeners();
  }

  Future<void> _setAudioSource(String transcodingUrl) async {
    // Mỗi lần gọi nạp bài hát mới, tăng ID lên 1
    _sourceLoadId++;
    final int currentLoadId = _sourceLoadId;

    try {
      // Đoạn này mất thời gian chờ mạng
      final realUrl = await SoundCloudService.getRealStreamUrl(transcodingUrl);

      // KIỂM TRA QUAN TRỌNG: Hủy bỏ nạp bài cũ nếu đã có bài mới được gọi
      if (currentLoadId != _sourceLoadId) {
        return;
      }

      // Nạp link MP3 thật vào trình phát
      if (realUrl != null) {
        await _audioPlayer.setUrl(realUrl);
        _applyLoopMode(); // Thiết lập chế độ lặp cho just_audio
      } else {
        print("Bài hát này bị tác giả khóa quyền phát qua API.");
      }
    } catch (e) {
      print("Lỗi nạp bài hát vào player: $e");
    }
  }

  // Hàm thiết lập LoopMode thực tế cho máy phát
  void _applyLoopMode() {
    if (_repeatState == RepeatState.one) {
      _audioPlayer.setLoopMode(LoopMode.one); // just_audio tự lo việc lặp 1 bài
    } else {
      _audioPlayer.setLoopMode(LoopMode.off); // Tắt đi để ta tự xử lý lặp toàn danh sách bằng code
    }
  }

  void playPause() {
    if (_audioPlayer.playing) {
      _audioPlayer.pause();
    } else {
      // Nếu user bấm play nhưng chưa có bài nào được chọn, tự động play bài đầu tiên
      if (_currentIndex == -1 && _playlist.isNotEmpty) {
        playSongAtIndex(0);
      } else {
        _audioPlayer.play();
      }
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

  // Chuyển bài tiếp theo (có tích hợp Xáo trộn và Lặp lại)
  void playNext() {
    if (_currentIndex == -1) {
      if (_playlist.isNotEmpty) playSongAtIndex(0);
      return;
    }

    if (_isShuffle) {
      // 1. Nếu đang bật xáo trộn
      if (_playlist.length > 1) {
        int nextIndex = _currentIndex;
        // Lấy Random 1 bài hát khác với bài hiện tại
        while (nextIndex == _currentIndex) {
          nextIndex = Random().nextInt(_playlist.length);
        }
        playSongAtIndex(nextIndex);
      } else {
        playSongAtIndex(0);
      }
    } else {
      // 2. Nếu đang phát tuần tự bình thường
      if (_currentIndex < _playlist.length - 1) {
        playSongAtIndex(_currentIndex + 1);
      } else {
        // Nếu là bài cuối cùng
        if (_repeatState == RepeatState.all) {
          playSongAtIndex(0); // Vòng lại bài đầu tiên
        }
      }
    }
  }

  // Quay lại bài trước
  void playPrevious() {
    if (_currentIndex == -1) return;

    if (_currentIndex > 0) {
      playSongAtIndex(_currentIndex - 1);
    } else {
      // Nếu đang ở bài đầu mà ấn previous -> tua lại giây thứ 0 của bài đó
      _audioPlayer.seek(Duration.zero);
    }
  }

  // Bật/tắt chế độ lặp lại (Chuyển vòng: Off -> All -> One)
  void toggleRepeat() {
    switch (_repeatState) {
      case RepeatState.off:
        _repeatState = RepeatState.all;
        break;
      case RepeatState.all:
        _repeatState = RepeatState.one;
        break;
      case RepeatState.one:
        _repeatState = RepeatState.off;
        break;
    }
    _applyLoopMode();
    notifyListeners();
  }

  // Bật/tắt chế độ xáo trộn
  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  // =====================================
  // HÀM RESET KHI ĐĂNG XUẤT TÀI KHOẢN
  // =====================================
  void stopAndReset() {
    _audioPlayer.stop(); // Dừng phát nhạc ngay lập tức
    _playlist = [];      // Xóa sạch danh sách phát
    _currentIndex = -1;  // Đưa vị trí về -1 (để ẩn Mini-Player)
    _isPlaying = false;  // Đặt trạng thái về chưa phát
    notifyListeners();   // Cập nhật lại toàn bộ giao diện
  }
}