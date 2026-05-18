import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart'; // BẮT BUỘC IMPORT LẠI ĐỂ GỌI API GỬI REQUEST
import '../widgets/neo_box.dart';

class PaymentScreen extends StatefulWidget {
  final String plan; // 'monthly' hoặc 'yearly'
  final String price; // '50.000đ' hoặc '500.000đ'

  const PaymentScreen({super.key, required this.plan, required this.price});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isProcessing = false;

  void _handlePayment() async {
    setState(() => _isProcessing = true);

    // GỌI API GỬI YÊU CẦU LÊN BẢNG ĐIỀU KHIỂN CỦA ADMIN
    final success = await Provider.of<AuthController>(context, listen: false).requestUpgrade(widget.plan);

    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (success) {
      // NẾU GỬI THÀNH CÔNG: HIỆN THÔNG BÁO CHỜ DUYỆT
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFFA3E635), // Xanh lá
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Colors.black, width: 3),
            borderRadius: BorderRadius.circular(8),
          ),
          title: const Text("YÊU CẦU ĐÃ ĐƯỢC GỬI!", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
          content: Text("Hệ thống đã gửi yêu cầu đăng ký gói VIP ${widget.plan == 'monthly' ? '1 Tháng' : '1 Năm'} của bạn cho Admin.\n\nVui lòng chờ Admin xác nhận giao dịch. Sau khi được duyệt, hãy Đăng xuất và Đăng nhập lại để cập nhật trạng thái nhé!",
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Colors.black, width: 2),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.pop(context); // Đóng Dialog thông báo
                Navigator.pop(context); // Trở về màn hình trước đó (Home)
              },
              child: const Text("VỀ TRANG CHỦ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      );
    } else {
      // NẾU LỖI (VÍ DỤ RỚT MẠNG): HIỆN CẢNH BÁO
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lỗi kết nối. Vui lòng kiểm tra mạng và thử lại!"))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tạo link ảnh QR Code động chứa nội dung thanh toán (Dùng API tạo QR miễn phí)
    final String qrData = "THANH TOAN NEO MUSIC GOI ${widget.plan.toUpperCase()}";
    final String qrUrl = "https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=$qrData";

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('THANH TOÁN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        backgroundColor: const Color(0xFFFFD074), // Vàng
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
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("CHUYỂN KHOẢN NGÂN HÀNG", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text("Gói bạn chọn: VIP ${widget.plan == 'monthly' ? '1 Tháng' : '1 Năm'}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 24),

              // Thẻ hiển thị QR Code
              NeoBox(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Mã QR
                      Container(
                        width: 200, height: 200,
                        decoration: BoxDecoration(border: Border.all(color: Colors.black, width: 3)),
                        child: Image.network(
                          qrUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.qr_code, size: 100)),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Thông tin chuyển khoản
                      const Text("NGÂN HÀNG MB BANK", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      const Text("Số tài khoản: 0123456789", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      const Text("Tên: NGUYEN VAN A", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),

                      // Số tiền cần chuyển
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF60A5FA), // Xanh dương
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                        child: Text(
                          "SỐ TIỀN: ${widget.price}",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text("Nội dung CK: SDT + Tên tài khoản", style: TextStyle(fontStyle: FontStyle.italic, color: Colors.red, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Nút xác nhận đã chuyển khoản
              NeoBox(
                color: const Color(0xFFA3E635), // Xanh lá
                onTap: _isProcessing ? null : _handlePayment,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: _isProcessing
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3))
                        : const Text("TÔI ĐÃ CHUYỂN KHOẢN", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text("Hệ thống sẽ ghi nhận và Admin duyệt thủ công", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}