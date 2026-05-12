import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import '../../controllers/audio_controller.dart';
import '../widgets/neo_box.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'NOW PLAYING',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<AudioController>(
        builder: (context, controller, child) {
          final song = controller.currentSong;

          if (song == null) {
            return const Center(child: Text("Chưa có bài hát nào được chọn"));
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Ảnh bìa bài hát (Neobrutalism Box)
                NeoBox(
                  color: const Color(0xFFF87171), // Đỏ nhạt
                  child: Container(
                    height: 300,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2),
                      image: DecorationImage(
                        image: NetworkImage(song.albumArtUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Thông tin bài hát
                Text(
                  song.title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  song.artist,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 40),

                // Thanh tiến trình (Progress Bar)
                StreamBuilder<Duration>(
                  stream: controller.positionStream,
                  builder: (context, snapshot) {
                    final position = snapshot.data ?? Duration.zero;
                    final duration = controller.audioPlayer.duration ?? Duration.zero;
                    final buffered = controller.audioPlayer.bufferedPosition;

                    return ProgressBar(
                      progress: position,
                      buffered: buffered,
                      total: duration,
                      progressBarColor: const Color(0xFFFFD074), // Vàng
                      baseBarColor: Colors.black12,
                      bufferedBarColor: Colors.black26,
                      thumbColor: Colors.black,
                      barHeight: 8.0,
                      thumbRadius: 8.0,
                      onSeek: (duration) {
                        controller.seek(duration);
                      },
                      timeLabelTextStyle: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),

                // Cụm nút điều khiển (Controls)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Nút Previous
                    NeoBox(
                      color: const Color(0xFF60A5FA), // Xanh dương
                      onTap: controller.playPrevious,
                      child: const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Icon(Icons.skip_previous, size: 36, color: Colors.black),
                      ),
                    ),

                    // Nút Play/Pause
                    NeoBox(
                      color: const Color(0xFFA3E635), // Xanh lá
                      onTap: controller.playPause,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Icon(
                          controller.isPlaying ? Icons.pause : Icons.play_arrow,
                          size: 48,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    // Nút Next
                    NeoBox(
                      color: const Color(0xFF60A5FA), // Xanh dương
                      onTap: controller.playNext,
                      child: const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Icon(Icons.skip_next, size: 36, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}