import 'package:flutter/material.dart';
import 'dart:async';

class MyCustomDialog extends StatefulWidget {
  final String message;

  const MyCustomDialog({
    super.key,
    this.message = "Đã gửi đường liên kết sửa mật khẩu, hãy xem gmail của bạn",
  });

  @override
  State<MyCustomDialog> createState() => _MyCustomDialogState();
}

class _MyCustomDialogState extends State<MyCustomDialog> {
  bool _animate = false;
  final Duration _dialogDuration = const Duration(seconds: 2);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _animate = true);
    });

    Timer(_dialogDuration, () {
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      elevation: 0,
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icons/icon_success.png',
              width: 72,
            ),
            const SizedBox(height: 24),
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Urbanist',
                color: Color(0xFF1E232C),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 5,
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(5)),
                child: Stack(
                  children: [
                    Container(
                      color: Colors.grey.shade200,
                    ),
                    AnimatedPositioned(
                      duration: _dialogDuration,
                      curve: Curves.linear,
                      left: 0,
                      right: _animate ? 0 : MediaQuery.of(context).size.width,
                      child: Container(
                        height: 5,
                        color: const Color.fromARGB(255, 126, 213, 129),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
