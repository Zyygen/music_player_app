import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/neo_box.dart';
import '../../services/soundcloud_service.dart';
import '../../models/song_model.dart';
import '../../controllers/playlist_controller.dart';
// import '../../services/audio_search_service.dart'; // Mở comment khi bạn có service này

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Song> _searchResults = [];
  bool _isSearching = false;
  bool _isRecording = false;

  void _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    // Thu bàn phím xuống khi bắt đầu tìm kiếm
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

  // Hàm hiển thị BottomSheet để chọn Playlist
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
              const Text(
                  "THÊM VÀO PLAYLIST",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: 1)
              ),
              const SizedBox(height: 20),

              // Sử dụng Consumer để lấy danh sách playlist hiện có
              Consumer<PlaylistController>(
                builder: (context, pController, child) {
                  if (pController.myPlaylists.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text("Bạn chưa có playlist nào. Hãy tạo mới nhé!",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    );
                  }

                  return Expanded(
                    // Giới hạn chiều cao nếu danh sách quá dài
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
                              Navigator.pop(context); // Đóng bottom sheet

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
                              title: Text(
                                  playlist.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold)
                              ),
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
        backgroundColor: const Color(0xFFC084FC), // Tím Neobrutalism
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
            // Cụm Search Bar & Mic
            Row(
              children: [
                Expanded(
                  child: NeoBox(
                    color: Colors.white,
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: 'Bài hát, nghệ sĩ, lời...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onSubmitted: _performSearch,
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Nút tìm kiếm bằng ngân nga
                NeoBox(
                  color: _isRecording ? const Color(0xFFF87171) : const Color(0xFFA3E635),
                  onTap: () {
                    setState(() => _isRecording = !_isRecording);
                    // TODO: Gọi logic thu âm từ AudioSearchService tại đây
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Icon(
                      _isRecording ? Icons.stop : Icons.mic,
                      color: Colors.black,
                      size: 28,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Kết quả tìm kiếm
            _isSearching
                ? const Expanded(child: Center(child: CircularProgressIndicator(color: Colors.black)))
                : Expanded(
              child: _searchResults.isEmpty
                  ? const Center(
                  child: Text("Nhập tên bài hát để bắt đầu tìm kiếm",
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
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        // Bọc ảnh bằng Container có viền đen để chuẩn form Neobrutalism
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 2),
                            image: DecorationImage(
                              image: NetworkImage(song.albumArtUrl),
                              fit: BoxFit.cover,
                            ),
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
    );
  }
}