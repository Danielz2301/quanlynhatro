import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

// Tối ưu 1 & 2: Chuyển sang StatelessWidget và đổi tên
class LottieLoadingIndicator extends StatelessWidget {
  final double size;
  const LottieLoadingIndicator({super.key, this.size = 100.0});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        // Tối ưu 3: Xóa chữ "Click me" không cần thiết
        child: Lottie.asset('assets/animation/loading.json'),
      ),
    );
  }
}
