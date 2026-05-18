import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/neo_box.dart';
import '../../services/soundcloud_service.dart';
import '../../models/song_model.dart';
import '../../controllers/playlist_controller.dart';
import '../../controllers/audio_controller.dart';
import 'player_screen.dart';
import '../../utils/paywall_util.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Song> _searchResults = [];
  bool _isSearching = false;

  void _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSearching = true);

    final results = await SoundCloudService.searchTracks(query);

    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }
  }

  // Popup tạo Playlist dùng chung
  void _showCreatePlaylistDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: const Color(0xFFF3F4F6),
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Colors.black, width: 3),
              borderRadius: BorderRadius.circular(8),
            ),
            title: const Text("TẠO PLAYLIST", style: TextStyle(fontWeight: FontWeight.bold)),
            content: TextField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: "Nhập tên playlist...",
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
                        .createNewPlaylist(nameController.text.trim());
                    Navigator.pop(context);
                  }
                },
                child: const Text("TẠO MỚI", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        }
    );
  }

  void _showAddToPlaylistSheet(BuildContext context, Song song) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFFFFD074), // Vàng Neobrutalism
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                      "THÊM VÀO PLAYLIST",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1)
                  ),
                  // Nút tạo playlist ngay trong menu Thêm nhạc
                  NeoBox(
                    color: const Color(0xFFA3E635),
                    onTap: () {
                      Navigator.pop(context); // Đóng sheet hiện tại
                      _showCreatePlaylistDialog(context); // Mở dialog tạo
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Icon(Icons.add, color: Colors.black),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 20),

              Consumer<PlaylistController>(
                builder: (context, pController, child) {
                  if (pController.myPlaylists.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text("Bạn chưa có playlist nào. Hãy bấm nút + để tạo nhé!",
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC084FC), // Tím
        title: const Text('TÌM KIẾM', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Colors.black, height: 3),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Thanh Tìm Kiếm
            NeoBox(
              color: Colors.white,
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Nhập tên bài hát, nghệ sĩ...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search, color: Colors.black, size: 28),
                    onPressed: () => _performSearch(_searchController.text),
                  ),
                ),
                onSubmitted: _performSearch,
              ),
            ),
            const SizedBox(height: 24),

            // Kết quả tìm kiếm
            _isSearching
                ? const Expanded(child: Center(child: CircularProgressIndicator(color: Colors.black)))
                : Expanded(
              child: _searchResults.isEmpty
                  ? const Center(
                  child: Text("Tìm kiếm bài hát yêu thích của bạn",
                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54))
              )
                  : ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final song = _searchResults[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: NeoBox(
                      color: Colors.white,
                      child: ListTile(
                        // CẬP NHẬT 1: CHẶN NGHE NHẠC KHI BẤM VÀO BÀI HÁT TÌM KIẾM ĐƯỢC
                        onTap: () {
                          PaywallUtil.handlePlayMusic(context, () {
                            final audioController = Provider.of<AudioController>(context, listen: false);
                            audioController.loadPlaylist(_searchResults);
                            audioController.playSongAtIndex(index);

                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const PlayerScreen()),
                            );
                          });
                        },
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 2),
                            color: Colors.white,
                          ),
                          child: Image.network(
                            song.albumArtUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.music_note, color: Colors.black),
                          ),
                        ),
                        title: Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold)
                        ),
                        subtitle: Text(
                          song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.add_box, color: Colors.black, size: 30),
                          onPressed: () => _showAddToPlaylistSheet(context, song),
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

          if (currentSong == null) {
            return const SizedBox.shrink();
          }

          return GestureDetector(
            onTap: () {
              PaywallUtil.handlePlayMusic(context, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PlayerScreen()),
                );
              });
            },
            child: Container(
              height: 70,
              decoration: const BoxDecoration(
                color: Color(0xFFC084FC),
                border: Border(
                  top: BorderSide(color: Colors.black, width: 3),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2),
                      color: Colors.white,
                    ),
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
                        Text(
                          currentSong.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          currentSong.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // CẬP NHẬT 2: CHẶN CÁC NÚT BẤM CỦA MINI PLAYER
                      IconButton(
                        icon: const Icon(Icons.skip_previous, color: Colors.black, size: 28),
                        onPressed: () => PaywallUtil.handlePlayMusic(context, controller.playPrevious),
                      ),
                      IconButton(
                        icon: Icon(
                          controller.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                          color: Colors.black,
                          size: 38,
                        ),
                        onPressed: () => PaywallUtil.handlePlayMusic(context, controller.playPause),
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next, color: Colors.black, size: 28),
                        onPressed: () => PaywallUtil.handlePlayMusic(context, controller.playNext),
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
  }
}