import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/audio_controller.dart';
import '../../controllers/playlist_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../services/soundcloud_service.dart';
import '../widgets/neo_box.dart';
import 'player_screen.dart';
import 'search_screen.dart';
import 'playlist_detail_screen.dart';
import 'profile_screen.dart';
import '../../utils/paywall_util.dart';
import 'payment_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;

  final List<Map<String, String>> _genres = [
    {'title': 'Lofi Chill', 'query': 'chill lofi', 'image': 'https://images.unsplash.com/photo-1518609878373-06d740f60d8b?w=500&q=80'},
    {'title': 'Hip Hop & Rap', 'query': 'hip hop rap', 'image': 'https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?w=500&q=80'},
    {'title': 'R&B', 'query': 'r&b', 'image': 'https://images.unsplash.com/photo-1619983081563-430f63602796?w=500&q=80'},
    {'title': 'Jazz', 'query': 'jazz', 'image': 'https://images.unsplash.com/photo-1511192336575-5a79af67a629?w=500&q=80'},
    {'title': 'Soul', 'query': 'soul', 'image': 'https://images.unsplash.com/photo-1525201548942-d8732f6617a0?w=500&q=80'},
    {'title': 'Trending', 'query': 'trending music', 'image': 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?w=500&q=80'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchMusicByGenre(_genres[0]['query']!);
  }

  void _fetchMusicByGenre(String query) async {
    setState(() => _isLoading = true);

    final tracks = await SoundCloudService.searchTracks(query);

    if (mounted) {
      Provider.of<AudioController>(context, listen: false).loadPlaylist(tracks);
      setState(() => _isLoading = false);
    }
  }

  void _showPaywallDialog(BuildContext context) {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            backgroundColor: const Color(0xFFC084FC),
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Colors.black, width: 4),
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text("YÊU CẦU NÂNG CẤP TÀI KHOẢN",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)
            ),
            content: const Text(
              "Bạn cần mua gói VIP để có thể nghe nhạc trên ứng dụng này.",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actionsPadding: const EdgeInsets.only(bottom: 20),
            actions: [
              Column(
                children: [
                  // NÚT CHỌN GÓI THÁNG
                  NeoBox(
                    color: const Color(0xFFA3E635),
                    onTap: () {
                      Navigator.pop(context); // 1. Đóng cái popup này lại

                      // 2. Chuyển hướng sang màn hình Thanh Toán (Quét QR)
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const PaymentScreen(plan: 'monthly', price: '50.000đ')
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                      child: Text("MUA GÓI THÁNG - 50.000đ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // NÚT CHỌN GÓI NĂM
                  NeoBox(
                    color: const Color(0xFFFFD074),
                    onTap: () {
                      Navigator.pop(context); // 1. Đóng cái popup này lại

                      // 2. Chuyển hướng sang màn hình Thanh Toán (Quét QR)
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const PaymentScreen(plan: 'yearly', price: '500.000đ')
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                      child: Text("MUA GÓI NĂM - 500.000đ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // NÚT BỎ QUA
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Để sau", style: TextStyle(color: Colors.white, decoration: TextDecoration.underline, fontWeight: FontWeight.bold)),
                  )
                ],
              )
            ],
          );
        }
    );
  }

  void _handlePlayMusic(BuildContext context, VoidCallback onPlay) {
    final auth = Provider.of<AuthController>(context, listen: false);

    if (auth.currentUser != null && !auth.currentUser!.isPremium) {
      _showPaywallDialog(context);
    } else {
      onPlay();
    }
  }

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

  void _showLibrarySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFF60A5FA),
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
                      "THƯ VIỆN CỦA TÔI",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: 1)
                  ),
                  NeoBox(
                    color: const Color(0xFFA3E635),
                    onTap: () => _showCreatePlaylistDialog(context),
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
                      child: Text("Bạn chưa có playlist nào. Hãy tạo mới nhé!",
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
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
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => PlaylistDetailScreen(initialPlaylist: playlist)),
                              );
                            },
                            child: ListTile(
                              title: Text(playlist.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${playlist.songs.length} bài hát', style: const TextStyle(fontWeight: FontWeight.w600)),
                              trailing: IconButton(
                                icon: const Icon(Icons.play_circle_fill, color: Colors.black, size: 36),
                                onPressed: () {
                                  if (playlist.songs.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Playlist này chưa có bài hát nào!")),
                                    );
                                    return;
                                  }
                                  // CHẶN BẤM PHÁT TẤT CẢ TRONG PLAYLIST
                                  _handlePlayMusic(context, () {
                                    final audioController = Provider.of<AudioController>(context, listen: false);
                                    audioController.loadPlaylist(playlist.songs);
                                    audioController.playSongAtIndex(0);
                                    Navigator.pop(context);
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => const PlayerScreen()));
                                  });
                                },
                              ),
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
        title: const Text(
            'KHÁM PHÁ',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)
        ),
        backgroundColor: const Color(0xFFFFD074),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Colors.black, height: 3),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.library_music, color: Colors.black, size: 28),
            onPressed: () => _showLibrarySheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.black, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Consumer<AuthController>(
            builder: (context, auth, child) {
              if (auth.currentUser != null && !auth.currentUser!.isPremium) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: NeoBox(
                    color: const Color(0xFFF87171),
                    onTap: () => _showPaywallDialog(context),
                    child: const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Icon(Icons.lock_outline, color: Colors.white, size: 36),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("TÀI KHOẢN FREE", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                                Text("Bấm để nâng cấp VIP nghe nhạc không giới hạn!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),

          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Text(
              "Trending by genre",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
          ),

          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _genres.length,
              itemBuilder: (context, index) {
                final genre = _genres[index];
                return GestureDetector(
                  onTap: () => _fetchMusicByGenre(genre['query']!),
                  child: Container(
                    width: 120,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 110,
                          width: 120,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.black, width: 2),
                              color: Colors.white,
                              boxShadow: const [
                                BoxShadow(color: Colors.black, offset: Offset(3, 3))
                              ]
                          ),
                          child: Image.network(
                            genre['image']!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Center(
                              child: Icon(Icons.broken_image, size: 40, color: Colors.black54),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          genre['title']!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),
          const Divider(color: Colors.black, thickness: 2, height: 1),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.black))
                : Consumer<AudioController>(
              builder: (context, controller, child) {
                final songs = controller.playlist;

                if (songs.isEmpty) {
                  return const Center(
                    child: Text("Không có bài hát nào ở thể loại này", style: TextStyle(fontWeight: FontWeight.bold)),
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
                        color: const Color(0xFFA3E635),
                        onTap: () {
                          _handlePlayMusic(context, () {
                            controller.playSongAtIndex(index);
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const PlayerScreen()));
                          });
                        },
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(8),
                          leading: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black, width: 2),
                              color: Colors.white,
                            ),
                            child: Image.network(
                              song.albumArtUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.music_note, size: 32, color: Colors.black),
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
          ),
        ],
      ),

      // CẬP NHẬT: MINI-PLAYER BỊ CHẶN TOÀN BỘ NÚT BẤM VÀ CÚ CHẠM
      bottomNavigationBar: Consumer<AudioController>(
        builder: (context, controller, child) {
          final currentSong = controller.currentSong;

          // Nếu chưa bấm chọn bài nào (currentIndex = -1), Mini-Player tự động ẩn
          if (currentSong == null) {
            return const SizedBox.shrink();
          }

          return GestureDetector(
            onTap: () {
              // CẬP NHẬT: Chặn không cho mở màn hình PlayerScreen nếu chưa mua VIP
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
                      // CẬP NHẬT: Chặn các nút điều khiển nhạc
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