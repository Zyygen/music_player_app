import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/playlist_model.dart';
import '../../controllers/audio_controller.dart';
import '../../controllers/playlist_controller.dart';
import '../widgets/neo_box.dart';
import 'player_screen.dart';
import '../../utils/paywall_util.dart'; // BỔ SUNG IMPORT ĐỂ GỌI PAYWALL

class PlaylistDetailScreen extends StatelessWidget {
  final Playlist initialPlaylist; // Đổi tên biến để phân biệt với state cập nhật liên tục

  const PlaylistDetailScreen({super.key, required this.initialPlaylist});

  // Hộp thoại đổi tên Playlist
  void _showRenameDialog(BuildContext context, String playlistId, String currentName) {
    final TextEditingController nameController = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF3F4F6),
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Colors.black, width: 3),
            borderRadius: BorderRadius.circular(8),
          ),
          title: const Text("ĐỔI TÊN PLAYLIST", style: TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: nameController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "Nhập tên mới...",
              border: OutlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 2)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 2)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("HỦY", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFA3E635),
                side: const BorderSide(color: Colors.black, width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                elevation: 0,
              ),
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  Provider.of<PlaylistController>(context, listen: false)
                      .renamePlaylist(playlistId, nameController.text.trim());
                  Navigator.pop(context);
                }
              },
              child: const Text("LƯU", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  // Hộp thoại xác nhận xóa Playlist
  void _showDeletePlaylistDialog(BuildContext context, String playlistId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF87171), // Đỏ Neobrutalism
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Colors.black, width: 3),
            borderRadius: BorderRadius.circular(8),
          ),
          title: const Text("XÓA PLAYLIST?", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          content: const Text(
            "Bạn có chắc chắn muốn xóa danh sách phát này không? Hành động này không thể hoàn tác.",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("HỦY", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Colors.black, width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                elevation: 0,
              ),
              onPressed: () {
                Provider.of<PlaylistController>(context, listen: false).deletePlaylist(playlistId);
                Navigator.pop(context); // Đóng Dialog
                Navigator.pop(context); // Trở về màn hình Thư viện
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Đã xóa Playlist!")),
                );
              },
              child: const Text("XÓA NGAY", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Bọc toàn bộ bằng Consumer để UI tự update khi đổi tên/xóa bài hát
    return Consumer<PlaylistController>(
      builder: (context, pController, child) {
        // Tìm playlist hiện hành. Nếu vừa xóa xong, trả về playlist rỗng để không bị lỗi màn hình trước khi pop
        final currentPlaylist = pController.myPlaylists.firstWhere(
              (p) => p.id == initialPlaylist.id,
          orElse: () => Playlist(id: '', name: '', songs: []),
        );

        if (currentPlaylist.id.isEmpty) {
          return const Scaffold(backgroundColor: Color(0xFFF3F4F6));
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF3F4F6),
          appBar: AppBar(
            backgroundColor: const Color(0xFF60A5FA), // Xanh dương
            title: Text(
              currentPlaylist.name.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.black),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.black, size: 26),
                onPressed: () => _showRenameDialog(context, currentPlaylist.id, currentPlaylist.name),
              ),
              IconButton(
                icon: const Icon(Icons.delete_forever, color: Colors.black, size: 28),
                onPressed: () => _showDeletePlaylistDialog(context, currentPlaylist.id),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(3),
              child: Container(color: Colors.black, height: 3),
            ),
            elevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // NÚT PHÁT TẤT CẢ
                NeoBox(
                  color: const Color(0xFFA3E635),
                  onTap: () {
                    if (currentPlaylist.songs.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Playlist này đang trống!")),
                      );
                      return;
                    }

                    // CẬP NHẬT: CHẶN BẰNG PAYWALL TRƯỚC KHI GỌI PHÁT NHẠC
                    PaywallUtil.handlePlayMusic(context, () {
                      final audioController = Provider.of<AudioController>(context, listen: false);
                      audioController.loadPlaylist(currentPlaylist.songs);
                      audioController.playSongAtIndex(0);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const PlayerScreen()));
                    });
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_circle_fill, size: 28, color: Colors.black),
                        SizedBox(width: 8),
                        Text("PHÁT TẤT CẢ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: currentPlaylist.songs.isEmpty
                      ? const Center(
                    child: Text("Chưa có bài hát nào được thêm vào đây",
                        style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
                  )
                      : ListView.builder(
                    itemCount: currentPlaylist.songs.length,
                    itemBuilder: (context, index) {
                      final song = currentPlaylist.songs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        // DISMISSIBLE: VUỐT ĐỂ XÓA
                        child: Dismissible(
                          key: ValueKey(song.id + index.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF87171),
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: const Icon(Icons.delete, color: Colors.white, size: 32),
                          ),
                          onDismissed: (direction) {
                            pController.removeSongFromPlaylist(currentPlaylist.id, song.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Đã xóa ${song.title}"), duration: const Duration(seconds: 1)),
                            );
                          },

                          // THẺ BÀI HÁT TRONG DANH SÁCH
                          child: NeoBox(
                            color: Colors.white,
                            onTap: () {
                              // CẬP NHẬT: CHẶN BẰNG PAYWALL
                              PaywallUtil.handlePlayMusic(context, () {
                                final audioController = Provider.of<AudioController>(context, listen: false);
                                audioController.loadPlaylist(currentPlaylist.songs);
                                audioController.playSongAtIndex(index);
                                Navigator.push(context, MaterialPageRoute(builder: (context) => const PlayerScreen()));
                              });
                            },
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              leading: Container(
                                width: 50, height: 50,
                                decoration: BoxDecoration(border: Border.all(color: Colors.black, width: 2), color: Colors.white),
                                child: Image.network(
                                  song.albumArtUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.music_note, color: Colors.black),
                                ),
                              ),
                              title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: const Icon(Icons.play_arrow, color: Colors.black54),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // MINI-PLAYER
          bottomNavigationBar: Consumer<AudioController>(
            builder: (context, controller, child) {
              final currentSong = controller.currentSong;
              if (currentSong == null) return const SizedBox.shrink();

              return GestureDetector(
                onTap: () {
                  // CẬP NHẬT: CHẶN BẰNG PAYWALL KHI BẤM VÀO THANH MINI-PLAYER
                  PaywallUtil.handlePlayMusic(context, () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const PlayerScreen()));
                  });
                },
                child: Container(
                  height: 70,
                  decoration: const BoxDecoration(
                    color: Color(0xFFC084FC),
                    border: Border(top: BorderSide(color: Colors.black, width: 3)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 46, height: 46,
                        decoration: BoxDecoration(border: Border.all(color: Colors.black, width: 2), color: Colors.white),
                        child: Image.network(
                          currentSong.albumArtUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.music_note, color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(currentSong.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(currentSong.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87)),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // CẬP NHẬT: CHẶN CÁC NÚT ĐIỀU KHIỂN TRÊN MINI-PLAYER
                          IconButton(
                              icon: const Icon(Icons.skip_previous, color: Colors.black, size: 28),
                              onPressed: () => PaywallUtil.handlePlayMusic(context, controller.playPrevious)
                          ),
                          IconButton(
                              icon: Icon(controller.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill, color: Colors.black, size: 38),
                              onPressed: () => PaywallUtil.handlePlayMusic(context, controller.playPause)
                          ),
                          IconButton(
                              icon: const Icon(Icons.skip_next, color: Colors.black, size: 28),
                              onPressed: () => PaywallUtil.handlePlayMusic(context, controller.playNext)
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}