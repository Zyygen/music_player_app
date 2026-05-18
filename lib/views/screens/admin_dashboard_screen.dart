import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/neo_box.dart';
import 'login_screen.dart'; // BỔ SUNG IMPORT MÀN HÌNH LOGIN ĐỂ ĐÁ VỀ KHI ĐĂNG XUẤT
import '../../controllers/audio_controller.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  List<UserModel> _users = [];
  bool _isFetching = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  void _loadUsers() async {
    final adminController = Provider.of<AdminController>(context, listen: false);
    final users = await adminController.getAllUsers();
    setState(() {
      _users = users;
      _isFetching = false;
    });
  }

  // Hàm tạo chuỗi định dạng ngày cho Laravel (YYYY-MM-DD HH:MM:SS)
  String _getFutureDate(int days) {
    final date = DateTime.now().add(Duration(days: days));
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} 23:59:59";
  }

  void _showEditPlanDialog(BuildContext context, UserModel user) {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: const Color(0xFFF3F4F6),
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Colors.black, width: 3),
              borderRadius: BorderRadius.circular(8),
            ),
            title: Text("QUẢN LÝ: ${user.name.toUpperCase()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Email: ${user.email}", style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text("Trạng thái: ${user.isPremium ? 'ĐANG CÓ VIP' : 'FREE'}",
                    style: TextStyle(fontWeight: FontWeight.bold, color: user.isPremium ? Colors.green : Colors.red)
                ),
                const SizedBox(height: 20),

                // Nút cấp VIP 1 Tháng
                NeoBox(
                  color: const Color(0xFFA3E635),
                  onTap: () async {
                    Navigator.pop(context);
                    bool success = await Provider.of<AdminController>(context, listen: false)
                        .updateUserPlan(user.id, 'monthly', _getFutureDate(30));
                    if (success) {
                      _loadUsers(); // Tải lại danh sách
                      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã cấp VIP 1 Tháng!")));
                    }
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Center(child: Text("DUYỆT VIP 1 THÁNG", style: TextStyle(fontWeight: FontWeight.bold))),
                  ),
                ),
                const SizedBox(height: 12),

                // Nút cấp VIP 1 Năm
                NeoBox(
                  color: const Color(0xFFFFD074),
                  onTap: () async {
                    Navigator.pop(context);
                    bool success = await Provider.of<AdminController>(context, listen: false)
                        .updateUserPlan(user.id, 'yearly', _getFutureDate(365));
                    if (success) {
                      _loadUsers();
                      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã cấp VIP 1 Năm!")));
                    }
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Center(child: Text("DUYỆT VIP 1 NĂM", style: TextStyle(fontWeight: FontWeight.bold))),
                  ),
                ),
                const SizedBox(height: 12),

                // Nút Khóa VIP
                NeoBox(
                  color: const Color(0xFFF87171),
                  onTap: () async {
                    Navigator.pop(context);
                    bool success = await Provider.of<AdminController>(context, listen: false)
                        .updateUserPlan(user.id, 'none', null);
                    if (success) {
                      _loadUsers();
                      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã khóa VIP thành công!")));
                    }
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Center(child: Text("HỦY / KHÓA VIP", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                  ),
                ),
              ],
            ),
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('ADMIN DASHBOARD', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF60A5FA),
        elevation: 0,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(3), child: Container(color: Colors.black, height: 3)),

        // TẮT NÚT BACK TỰ ĐỘNG
        automaticallyImplyLeading: false,

        // THÊM NÚT ĐĂNG XUẤT CHO ADMIN TRÊN THANH APPBAR
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red, size: 28),
            onPressed: () async {
              // CẬP NHẬT 1: Dừng phát nhạc và reset Mini-Player trước khi đăng xuất
              Provider.of<AudioController>(context, listen: false).stopAndReset();

              // CẬP NHẬT 2: Gọi API đăng xuất
              await Provider.of<AuthController>(context, listen: false).logout();

              if (context.mounted) {
                // Đăng xuất xong điều hướng ra màn hình Đăng nhập và xóa hết các stack cũ
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false
                );
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isFetching
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];

          // Cờ kiểm tra xem user có đang chờ duyệt gói không
          bool isPending = user.pendingPlan != null;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NeoBox(
              // Tím nếu là Admin, Vàng nếu đang chờ duyệt, Trắng nếu bình thường
              color: user.role == 1 ? const Color(0xFFC084FC) : (isPending ? const Color(0xFFFFD074) : Colors.white),
              onTap: () {
                if (user.role == 0) _showEditPlanDialog(context, user);
              },
              child: ListTile(
                leading: Icon(user.role == 1 ? Icons.admin_panel_settings : Icons.person, color: Colors.black, size: 36),
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    // Nếu đang chờ duyệt thì hiện nhãn đỏ
                    if (isPending)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.red, border: Border.all(color: Colors.black, width: 2)),
                        child: const Text("CẦN DUYỆT", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      )
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.email, style: const TextStyle(color: Colors.black87)),
                    const SizedBox(height: 4),
                    Text(
                      user.role == 1 ? 'QUẢN TRỊ VIÊN' : (user.isPremium ? 'ĐANG CÓ VIP (${user.plan})' : 'TÀI KHOẢN FREE'),
                      style: TextStyle(fontWeight: FontWeight.bold, color: user.role == 1 ? Colors.white : (user.isPremium ? Colors.green : Colors.red)),
                    ),
                    // Hiển thị chi tiết gói đang yêu cầu duyệt
                    if (isPending)
                      Text("Yêu cầu duyệt: ${user.pendingPlan == 'monthly' ? 'Gói 1 Tháng' : 'Gói 1 Năm'}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontStyle: FontStyle.italic)),
                  ],
                ),
                trailing: user.role == 0 ? const Icon(Icons.edit, color: Colors.black) : null,
              ),
            ),
          );
        },
      ),
    );
  }
}