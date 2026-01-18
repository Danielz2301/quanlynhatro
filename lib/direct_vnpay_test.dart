import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:quanlychungcu/utils/performance_logger.dart';

class DirectVNPayTestPage extends StatefulWidget {
  const DirectVNPayTestPage({super.key});

  @override
  State<DirectVNPayTestPage> createState() => _DirectVNPayTestPageState();
}

class _DirectVNPayTestPageState extends State<DirectVNPayTestPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            PerformanceLogger.log('WebView page started: $url', name: 'VNPay');
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (url) {
            PerformanceLogger.log('WebView page finished: $url', name: 'VNPay');
            if (mounted) setState(() => _isLoading = false);
            _handlePaymentResult(url);
          },
          onWebResourceError: (error) {
            PerformanceLogger.log(
              'WebView error: ${error.description}', name: 'VNPay.Error',
            );
          },
        ),
      );
    _loadPaymentUrl();
  }

  void _loadPaymentUrl() {
    final url = _buildVNPayUrl();
    PerformanceLogger.log('Loading VNPay URL: $url', name: 'VNPay');
    _controller.loadRequest(url);
  }

  Uri _buildVNPayUrl() {
    final now = DateTime.now();
    final createDate = _formatDate(now);
    final expireDate = _formatDate(now.add(const Duration(minutes: 15)));
    final txnRef = 'TEST${now.millisecondsSinceEpoch}';

    return Uri.https('sandbox.vnpayment.vn', '/paymentv2/vpcpay.html', {
      'vnp_Amount': '10000',
      'vnp_Command': 'pay',
      'vnp_CreateDate': createDate,
      'vnp_CurrCode': 'VND',
      'vnp_ExpireDate': expireDate,
      'vnp_IpAddr': '127.0.0.1',
      'vnp_Locale': 'vn',
      'vnp_OrderInfo': 'Test thanh toan',
      'vnp_OrderType': 'other',
      'vnp_ReturnUrl': 'https://management-apartment.web.app/payment-result',
      'vnp_TmnCode': '4695XKI0', // Test TmnCode
      'vnp_TxnRef': txnRef,
      'vnp_Version': '2.1.0',
    });
  }

  String _formatDate(DateTime date) {
    return date.toIso8601String().replaceAll(RegExp(r'[-:T.]'), '').substring(0, 14);
  }

  void _handlePaymentResult(String url) {
    final uri = Uri.parse(url);
    if (!uri.path.contains('payment-result')) return;

    final params = uri.queryParameters;
    PerformanceLogger.log('Payment result detected: $params', name: 'VNPay.Result');

    final responseCode = params['vnp_ResponseCode'];
    final transactionId = params['vnp_TransactionNo'];
    final success = responseCode == '00';

    final message = success
        ? 'Thanh toán thành công!\nMã GD: $transactionId'
        : 'Thanh toán thất bại!\nMã lỗi: $responseCode';

    _showResultDialog(success, message);
  }

  void _showResultDialog(bool success, String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(success ? '✅ Thành công' : '❌ Thất bại'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              if (success) Navigator.of(context).pop(); // Go back to the previous screen
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Direct VNPay Test'),
        backgroundColor: const Color(0xFF0066CC),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _controller.reload(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại trang',
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Đang tải VNPay...'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
