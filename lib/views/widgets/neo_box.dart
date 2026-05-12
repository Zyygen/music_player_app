import 'package:flutter/material.dart';

class NeoBox extends StatelessWidget {
  final Widget child;
  final Color color;
  final VoidCallback? onTap;

  const NeoBox({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: Colors.black, width: 3), // Viền đen dày
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(4, 4), // Bóng đổ cứng
              blurRadius: 0,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}