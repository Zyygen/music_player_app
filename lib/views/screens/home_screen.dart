import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/audio_controller.dart';
import '../widgets/neo_box.dart';
import 'player_screen.dart';
import '../../services/soundcloud_service.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialMusic();
  }

  void _loadInitialMusic() async {
    // Lấy các bài hát với từ khóa mặc định là "lofi" hoặc "trending"
    final tracks = await SoundCloudService.searchTracks("chill lofi");

    if (mounted) {
      Provider.of<AudioController>(context, listen: false).loadPlaylist(tracks);
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6), // Xám nhạt
      appBar: AppBar(
        title: const Text(
            'DANH SÁCH PHÁT',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)
        ),
        backgroundColor: const Color(0xFFFFD074), // Vàng Neobrutalism
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Colors.black, height: 3), // Viền AppBar
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          )
        ],
      ),
      // Hiển thị vòng xoay loading nếu đang gọi API
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : Consumer<AudioController>(
        builder: (context, controller, child) {
          // Lấy danh sách bài hát từ AudioController
          final songs = controller.playlist;

          if (songs.isEmpty) {
            return const Center(
              child: Text("Không có bài hát nào", style: TextStyle(fontWeight: FontWeight.bold)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: NeoBox(
                  color: const Color(0xFFA3E635), // Xanh lá mạ
                  onTap: () {
                    // Phát nhạc
                    controller.playSongAtIndex(index);

                    // Chuyển hướng sang PlayerScreen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PlayerScreen(),
                      ),
                    );
                  },
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: Container(
                      width: 60,
                      height: 60,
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
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    subtitle: Text(
                      song.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.play_arrow, color: Colors.black, size: 32),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}