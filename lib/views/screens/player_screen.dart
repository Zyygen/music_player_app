import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import '../../controllers/audio_controller.dart';
import '../../controllers/playlist_controller.dart';
import '../../models/song_model.dart';
import '../widgets/neo_box.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  bool _isQueueExpanded = false;

  void _showAddToPlaylistSheet(BuildContext context, Song song) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFFFFD074),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(
              top: BorderSide(color: Colors.black, width: 4),
              left: BorderSide(color: Colors.black, width: 4),
              right: BorderSide(color: Colors.black, width: 4),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                  "THÊM VÀO PLAYLIST",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1)
              ),
              const SizedBox(height: 20),

              Consumer<PlaylistController>(
                builder: (context, pController, child) {
                  if (pController.myPlaylists.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text("Bạn chưa có playlist nào. Hãy tạo ở màn hình chính nhé!",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    );
                  }

                  return Expanded(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: pController.myPlaylists.length,
                      itemBuilder: (context, index) {
                        final playlist = pController.myPlaylists[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: NeoBox(
                            color: Colors.white,
                            onTap: () {
                              pController.addSongToPlaylist(playlist.id, song);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Đã thêm vào ${playlist.name}!"),
                                  backgroundColor: const Color(0xFFA3E635),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                      side: const BorderSide(color: Colors.black, width: 2),
                                      borderRadius: BorderRadius.circular(8)
                                  ),
                                ),
                              );
                            },
                            child: ListTile(
                              title: Text(playlist.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              trailing: const Icon(Icons.add, color: Colors.black),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Hàm trả về Icon dựa theo trạng thái Repeat
  IconData _getRepeatIcon(RepeatState state) {
    switch (state) {
      case RepeatState.off:
        return Icons.repeat;
      case RepeatState.all:
        return Icons.repeat;
      case RepeatState.one:
        return Icons.repeat_one;
    }
  }

  // Hàm trả về màu sắc Icon dựa theo trạng thái
  Color _getRepeatColor(RepeatState state) {
    return state == RepeatState.off ? Colors.black54 : const Color(0xFFC084FC);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black, size: 36),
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
          final playlist = controller.playlist;

          if (song == null) {
            return const Center(child: Text("Chưa có bài hát nào được chọn"));
          }

          final nextIndex = (controller.currentIndex + 1) % playlist.length;
          final nextSong = playlist.isNotEmpty ? playlist[nextIndex] : null;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                Expanded(
                  flex: _isQueueExpanded ? 4 : 7,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        NeoBox(
                          color: const Color(0xFFF87171),
                          child: Container(
                            height: MediaQuery.of(context).size.height * (_isQueueExpanded ? 0.15 : 0.28),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black, width: 2),
                              color: Colors.white,
                            ),
                            child: Image.network(
                              song.albumArtUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.music_note, size: 50),
                            ),
                          ),
                        ),
                        SizedBox(height: _isQueueExpanded ? 12 : 24),

                        // THANH CÔNG CỤ PHỤ MỚI: [Shuffle] - [Repeat] - [Add Playlist]
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                // Nút Shuffle
                                IconButton(
                                  icon: Icon(
                                    Icons.shuffle,
                                    color: controller.isShuffle ? const Color(0xFFC084FC) : Colors.black54,
                                    size: 28,
                                  ),
                                  onPressed: controller.toggleShuffle,
                                ),
                                // Nút Repeat (3 trạng thái)
                                IconButton(
                                  icon: Icon(
                                    _getRepeatIcon(controller.repeatState),
                                    color: _getRepeatColor(controller.repeatState),
                                    size: 28,
                                  ),
                                  onPressed: controller.toggleRepeat,
                                ),
                              ],
                            ),

                            // Nút Add to Playlist
                            IconButton(
                              icon: const Icon(Icons.playlist_add, color: Colors.black, size: 32),
                              onPressed: () => _showAddToPlaylistSheet(context, song),
                            ),
                          ],
                        ),

                        Text(
                          song.title,
                          style: TextStyle(fontSize: _isQueueExpanded ? 20 : 24, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          song.artist,
                          style: TextStyle(fontSize: _isQueueExpanded ? 14 : 16, fontWeight: FontWeight.w600, color: Colors.black54),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: _isQueueExpanded ? 12 : 24),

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
                              progressBarColor: const Color(0xFFFFD074),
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
                        SizedBox(height: _isQueueExpanded ? 16 : 24),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            NeoBox(
                              color: const Color(0xFF60A5FA),
                              onTap: controller.playPrevious,
                              child: const Padding(
                                padding: EdgeInsets.all(12.0),
                                child: Icon(Icons.skip_previous, size: 32, color: Colors.black),
                              ),
                            ),

                            NeoBox(
                              color: const Color(0xFFA3E635),
                              onTap: controller.playPause,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Icon(
                                  controller.isPlaying ? Icons.pause : Icons.play_arrow,
                                  size: 40,
                                  color: Colors.black,
                                ),
                              ),
                            ),

                            NeoBox(
                              color: const Color(0xFF60A5FA),
                              onTap: controller.playNext,
                              child: const Padding(
                                padding: EdgeInsets.all(12.0),
                                child: Icon(Icons.skip_next, size: 32, color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  flex: _isQueueExpanded ? 6 : 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "TIẾP THEO",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
                          ),
                          NeoBox(
                            color: Colors.white,
                            onTap: () {
                              setState(() {
                                _isQueueExpanded = !_isQueueExpanded;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                              child: Icon(
                                _isQueueExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
                                color: Colors.black,
                                size: 28,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Expanded(
                        child: NeoBox(
                          color: Colors.white,
                          child: _isQueueExpanded
                              ? ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: playlist.length,
                            itemBuilder: (context, index) {
                              final queueSong = playlist[index];
                              final isPlaying = index == controller.currentIndex;

                              return ListTile(
                                tileColor: isPlaying ? const Color(0xFFFFD074).withOpacity(0.3) : Colors.transparent,
                                leading: Text(
                                  "${index + 1}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: isPlaying ? Colors.black : Colors.black54,
                                  ),
                                ),
                                title: Text(
                                  queueSong.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: isPlaying ? FontWeight.bold : FontWeight.w600,
                                    color: isPlaying ? Colors.black : Colors.black87,
                                  ),
                                ),
                                subtitle: Text(
                                  queueSong.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: isPlaying
                                    ? const Icon(Icons.bar_chart, color: Color(0xFFC084FC))
                                    : null,
                                onTap: () {
                                  controller.playSongAtIndex(index);
                                },
                              );
                            },
                          )
                              : (nextSong != null
                              ? Center(
                            child: ListTile(
                              leading: const Icon(Icons.queue_music, color: Colors.black54, size: 30),
                              title: Text(
                                nextSong.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                nextSong.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () {
                                controller.playNext();
                              },
                            ),
                          )
                              : const Center(child: Text("Không có bài hát tiếp theo"))),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}