import 'package:record/record.dart';

class AudioSearchService {
  final _audioRecorder = AudioRecorder();

  Future<void> startRecording() async {
    if (await _audioRecorder.hasPermission()) {
      // Bắt đầu ghi âm và lưu vào bộ nhớ tạm
      await _audioRecorder.start(const RecordConfig(), path: 'path_to_temp_file.m4a');
    }
  }

  Future<String?> stopRecordingAndSearch() async {
    final path = await _audioRecorder.stop();
    if (path != null) {
      // TODO: Gửi file m4a này lên Server API của bạn (hoặc API thứ 3 như AudD)
      // Server sẽ trả về tên bài hát hoặc ID bài hát.
      // Dưới đây là mock dữ liệu trả về:
      return "Tên bài hát bạn vừa ngân nga";
    }
    return null;
  }
}