import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/audio_controller.dart';
import 'controllers/playlist_controller.dart';
import 'views/screens/home_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioController()),
        ChangeNotifierProvider(create: (_) => PlaylistController()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Music Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto', // Hoặc bất kỳ font monospace/sans-serif nào bạn thích
        primarySwatch: Colors.blue,
      ),
      home: const HomeScreen(),
    );
  }
}