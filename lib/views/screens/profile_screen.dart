import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/neo_box.dart';
import 'login_screen.dart';
import 'admin_dashboard_screen.dart';
import '../../controllers/audio_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // HÀM TIỆN ÍCH: Đổi chuỗi ngày của Laravel thành định dạng DD/MM/YYYY
  String _formatDate(String? isoDate) {
    if (isoDate == null) return "Không xác định";
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}";
    } catch (e) {
      return "Không xác định";
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final user = auth.currentUser;

    if (user == null) return const Scaffold();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('HỒ SƠ CỦA TÔI', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF60A5FA), // Xanh dương
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Colors.black, height: 3),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD074), // Vàng
                  border: Border.all(color: Colors.black, width: 3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, size: 60, color: Colors.black),
              ),
            ),
            const SizedBox(height: 20),

            // Thông tin cơ bản
            NeoBox(
              color: Colors.white,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Tên: ${user.name}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text("Email: ${user.email}", style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // CẬP NHẬT: Trạng thái gói cước kèm Ngày tháng
            NeoBox(
              color: user.isPremium ? const Color(0xFFA3E635) : const Color(0xFFF87171), // Xanh lá nếu có gói, Đỏ nếu chưa
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        "TRẠNG THÁI: ${user.isPremium ? 'PREMIUM VIP' : 'CHƯA ĐĂNG KÝ GÓI'}",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: user.isPremium ? Colors.black : Colors.white
                        )
                    ),
                    const SizedBox(height: 12),

                    if (user.isPremium) ...[
                      Text("Gói hiện tại: ${user.plan.toUpperCase()}", style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text("Ngày đăng ký: ${_formatDate(user.updatedAt)}", style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      // Ngày hết hạn được tô đỏ để nhắc nhở
                      Text("Ngày hết hạn: ${_formatDate(user.expiresAt)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                      const SizedBox(height: 12),
                      const Text("Trạng thái: Đang hoạt động", style: TextStyle(fontWeight: FontWeight.bold)),
                    ] else ...[
                      if (user.pendingPlan != null)
                        Text("Đang chờ Admin duyệt: GÓI ${user.pendingPlan == 'monthly' ? '1 THÁNG' : '1 NĂM'}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white))
                      else
                        const Text("Bạn cần đăng ký gói VIP để nghe nhạc!", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
                    ]
                  ],
                ),
              ),
            ),

            const Spacer(),

            // NÚT DÀNH RIÊNG CHO ADMIN (Chỉ hiện khi role == 1)
            if (user.role == 1) ...[
              NeoBox(
                color: const Color(0xFFC084FC), // Tím
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.admin_panel_settings, color: Colors.white),
                      SizedBox(width: 8),
                      Text("QUẢN LÝ NGƯỜI DÙNG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Nút Đăng xuất
            NeoBox(
              color: Colors.white,
              onTap: () async {
                // 1. Dừng nhạc và reset hoàn toàn Mini-Player
                Provider.of<AudioController>(context, listen: false).stopAndReset();

                // 2. Xóa dữ liệu tài khoản
                await auth.logout();

                // 3. Đẩy ra màn hình Login
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text("ĐĂNG XUẤT", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}