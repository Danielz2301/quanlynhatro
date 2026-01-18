// lib/User/page/checkout/payment_webview_screen.dart
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  final String paymentMethod;

  const PaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    this.paymentMethod = 'VNPay',
  });

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool isLoading = true;
  bool _isPaymentHandled = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) setState(() => isLoading = true);
          },
          onPageFinished: (String url) {
            if (mounted) setState(() => isLoading = false);
          },
          onWebResourceError: (WebResourceError error) {
            if (mounted && error.errorCode != -1) {
              if (Navigator.canPop(context)) {
                Navigator.of(context).pop(false); // Pop with failure
              }
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            if (_isPaymentUrl(request.url)) {
              _checkPaymentResult(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  bool _isPaymentUrl(String url) {
    return url.contains('vnp_ResponseCode');
  }

  void _checkPaymentResult(String url) {
    if (_isPaymentHandled) return;
    _isPaymentHandled = true;

    final uri = Uri.parse(url);
    final responseCode = uri.queryParameters['vnp_ResponseCode'];
    final isSuccess = responseCode == '00';

    // Đóng WebView và trả về kết quả (true hoặc false)
    if (Navigator.canPop(context)) {
      Navigator.of(context).pop(isSuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Thanh toán ${widget.paymentMethod}'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showCancelDialog(),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy thanh toán'),
        content: const Text('Bạn có muốn hủy giao dịch này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tiếp tục'),
          ),
          TextButton(
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.of(context).pop(); // Close dialog
              }
              if (Navigator.canPop(context)) {
                Navigator.of(context).pop(false); // Close webview with failure
              }
            },
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
  }
}
