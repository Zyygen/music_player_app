import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../views/widgets/neo_box.dart';
import '../views/screens/payment_screen.dart'; // BỔ SUNG: Import màn hình thanh toán

class PaywallUtil {
  // Hàm hiển thị Popup thanh toán
  static void showPaywallDialog(BuildContext context) {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            backgroundColor: const Color(0xFFC084FC), // Tím Neobrutalism
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Colors.black, width: 4),
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text("YÊU CẦU NÂNG CẤP VIP",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)
            ),
            content: const Text(
              "Bạn cần mua gói VIP để có thể nghe nhạc không giới hạn trên ứng dụng.",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actionsPadding: const EdgeInsets.only(bottom: 20),
            actions: [
              Column(
                children: [
                  // Gói 50k
                  NeoBox(
                    color: const Color(0xFFA3E635),
                    onTap: () {
                      Navigator.pop(context); // Đóng popup Paywall hiện tại
                      // Chuyển hướng sang màn hình Thanh toán với gói Monthly
                      Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PaymentScreen(plan: 'monthly', price: '50.000đ'))
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                      child: Text("MUA GÓI THÁNG - 50.000đ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Gói 500k
                  NeoBox(
                    color: const Color(0xFFFFD074),
                    onTap: () {
                      Navigator.pop(context); // Đóng popup Paywall hiện tại
                      // Chuyển hướng sang màn hình Thanh toán với gói Yearly
                      Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PaymentScreen(plan: 'yearly', price: '500.000đ'))
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                      child: Text("MUA GÓI NĂM - 500.000đ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                    ),
                  ),
                  const SizedBox(height: 16),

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

  // Hàm "Người gác cổng": Kiểm tra nếu chưa có VIP thì bật Popup, có rồi thì cho phát nhạc
  static void handlePlayMusic(BuildContext context, VoidCallback onPlay) {
    final auth = Provider.of<AuthController>(context, listen: false);
    if (auth.currentUser != null && !auth.currentUser!.isPremium) {
      showPaywallDialog(context);
    } else {
      onPlay();
    }
  }
}