import '../models/song_model.dart';

class MockData {
  static List<Song> getSongs() {
    return [
      Song(
        id: '1',
        title: 'Bản nhạc Chill',
        artist: 'Lofi Maker',
        albumArtUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=500',
        // Sử dụng một link nhạc mp3 bản quyền miễn phí để test
        audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
        duration: const Duration(minutes: 6, seconds: 12),
      ),
      Song(
        id: '2',
        title: 'Giai điệu Sáng sớm',
        artist: 'Acoustic Vibe',
        albumArtUrl: 'https://images.unsplash.com/photo-1493225457124-a1a2a5f5294b?w=500',
        audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
        duration: const Duration(minutes: 7, seconds: 5),
      ),
    ];
  }
}