import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/audio_controller.dart';
import 'controllers/playlist_controller.dart';
import 'controllers/auth_controller.dart';
import 'views/screens/home_screen.dart';
import 'views/screens/login_screen.dart';
import 'controllers/admin_controller.dart';
import 'views/screens/admin_dashboard_screen.dart'; // BỔ SUNG IMPORT MÀN HÌNH ADMIN

void main() {
  runApp(
    MultiProvider(
      providers: [
        // BỔ SUNG: Khai báo AuthController lên đầu để các Controller khác có thể dùng chung thông tin User sau này nếu cần
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => AdminController()),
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
      // THAY ĐỔI: Sử dụng Consumer để lắng nghe trạng thái đăng nhập
      home: Consumer<AuthController>(
        builder: (context, auth, child) {
          // 1. Nếu chưa đăng nhập (hoặc đã đăng xuất) -> Chuyển hướng ra LoginScreen
          if (!auth.isAuthenticated) {
            return const LoginScreen();
          }

          // 2. Nếu đã đăng nhập -> Kiểm tra Role xem có phải Admin không
          if (auth.currentUser != null && auth.currentUser!.role == 1) {
            return const AdminDashboardScreen(); // Admin thì vào thẳng giao diện Quản trị
          }

          // 3. Nếu là User thường -> Vào thẳng HomeScreen (Trang nhạc)
          return const HomeScreen();
        },
      ),
    );
  }
}