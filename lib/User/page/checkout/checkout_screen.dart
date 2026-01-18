// lib/User/page/checkout/checkout_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:quanlychungcu/core/constants/app_api.dart';
import '../checkout/payment_webview_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final String apartmentBuildingId, serviceAllId, serviceMonthId, roomId;
  final String? serviceName, roomName, electricUnits, electricPrice, waterUnits, waterPrice, garbageBill, wifiBill, note;
  final int? price, month, year;

  const CheckoutScreen({
    super.key,
    required this.apartmentBuildingId, required this.serviceAllId, required this.serviceMonthId, required this.roomId,
    this.serviceName, this.roomName, this.price, this.month, this.year,
    this.electricUnits, this.electricPrice, this.waterUnits, this.waterPrice, this.garbageBill, this.wifiBill, this.note,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isLoading = false;

  Future<void> _submitOrder() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse(AppAPI.createVNPayPaymentUrlMobile),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'amount': widget.price?.toString() ?? '0',
          'orderId': widget.roomId,
          'orderInfo': widget.serviceName == 'Phí Vi Phạm' ? widget.note : 'Thanh toan dich vu ${widget.serviceName}',
          'roomId': widget.roomId,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to create payment URL: ${response.body}');
      }

      final paymentUrl = jsonDecode(response.body)['paymentUrl'];
      if (paymentUrl == null) {
        throw Exception('Payment URL not found');
      }

      if (!mounted) return;
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => PaymentWebViewScreen(paymentUrl: paymentUrl)),
      );

      if (result == true) {
        await _handlePaymentSuccess();
      } else {
        _showErrorDialog('Giao dịch thất bại', 'Thanh toán không thành công hoặc đã bị hủy.');
      }
    } catch (e) {
      _showErrorDialog('Đã có lỗi xảy ra', e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // FIX: Sửa lại logic transaction, đảm bảo đọc trước, ghi sau
  Future<void> _handlePaymentSuccess() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final invoiceRef = FirebaseFirestore.instance
            .collection('ApartmentBuilding').doc(widget.apartmentBuildingId)
            .collection('ServiceAll').doc(widget.serviceAllId)
            .collection('Month').doc(widget.serviceMonthId)
            .collection('Room').doc(widget.roomId);

        // --- BẮT ĐẦU VÙNG ĐỌC DỮ LIỆU ---
        final invoiceSnapshot = await transaction.get(invoiceRef);
        if (!invoiceSnapshot.exists) throw Exception("Không tìm thấy hóa đơn!");
        final invoiceData = invoiceSnapshot.data()!;
        // --- KẾT THÚC VÙNG ĐỌC DỮ LIỆU ---

        // --- BẮT ĐẦU VÙNG GHI DỮ LIỆU ---
        transaction.update(invoiceRef, {'Status': true});

        final userEmail = invoiceData['TenantEmail'] as String?;
        final violationId = invoiceData['violationId'] as String?;

        if (userEmail != null && userEmail.isNotEmpty) {
          final userNotificationsRef = FirebaseFirestore.instance.collection('Users').doc(userEmail).collection('Notifications').doc();
          
          if (violationId != null && violationId.isNotEmpty) {
            final violateRef = FirebaseFirestore.instance.collection('Violate').doc(violationId);
            transaction.update(violateRef, {'StatusHandle': true});
            transaction.set(userNotificationsRef, {
              'Title': 'Bạn đã xử lý một vi phạm',
              'Content': 'Khoản phạt cho vi phạm \'${invoiceData['Note'] ?? ''}\' đã được thanh toán.',
              'UserEmail': userEmail, 'Timestamp': Timestamp.now(), 'Status': false,
            });
          } else {
            transaction.set(userNotificationsRef, {
              'Title': 'Thanh toán dịch vụ thành công',
              'Content': 'Bạn đã thanh toán thành công hóa đơn cho dịch vụ ${widget.serviceName}.',
              'UserEmail': userEmail, 'Timestamp': Timestamp.now(), 'Status': false,
            });
          }
        }
        // --- KẾT THÚC VÙNG GHI DỮ LIỆU ---
      });

      if (!mounted) return;
      await _showSuccessDialog();
      if(mounted) Navigator.of(context).pop(true);
      
    } catch (e) {
      _showErrorDialog('Lỗi cập nhật', 'Không thể cập nhật trạng thái thanh toán. Vui lòng liên hệ quản lý.\nLỗi: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showSuccessDialog() {
    return showDialog(
      context: context, barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Thanh toán thành công!'),
        content: const Text('Trạng thái đã được cập nhật.'),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hoàn tất'))],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    if (!mounted) return;
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(title), content: Text(message), actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Đóng'))]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.serviceName ?? 'Hóa đơn của bạn'), centerTitle: true),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _InvoiceSummaryCard(widget: widget),
                  const SizedBox(height: 24),
                  _PayButton(onSubmit: _submitOrder),
                ],
              ),
            ),
    );
  }
}

// --- TÁCH WIDGETS ĐỂ DỄ QUẢN LÝ ---

class _InvoiceSummaryCard extends StatelessWidget {
  final CheckoutScreen widget;
  const _InvoiceSummaryCard({required this.widget});

  @override
  Widget build(BuildContext context) {
    final bool isViolationFee = widget.serviceName == 'Phí Vi Phạm';
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [const Icon(Icons.apartment, color: Colors.redAccent), const SizedBox(width: 8), Text('Căn Hộ ${widget.roomName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))]),
          const Divider(height: 24),
          if (isViolationFee) ...[
            _DetailRow(icon: Icons.warning_amber_rounded, label: 'Nội dung vi phạm', value: widget.note ?? 'Không có ghi chú'),
            const Divider(height: 24),
            _DetailRow(icon: Icons.price_check, label: 'Tiền phạt', value: '${widget.price} VNĐ'),
          ] else ...[
            _DetailRow(icon: Icons.flash_on, label: 'Tiền điện', value: '${widget.electricUnits} kWh x ${widget.electricPrice} đ'),
            _DetailRow(icon: Icons.water_drop, label: 'Tiền nước', value: '${widget.waterUnits} m³ x ${widget.waterPrice} đ'),
            _DetailRow(icon: Icons.delete, label: 'Tiền rác', value: '${widget.garbageBill} đ'),
            _DetailRow(icon: Icons.wifi, label: 'Tiền mạng', value: '${widget.wifiBill} đ'),
            const Divider(height: 24),
            _DetailRow(icon: Icons.price_check, label: 'Tổng tiền', value: '${widget.price} VNĐ'),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon; final String label; final String value;
  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade600, size: 20),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _PayButton extends StatelessWidget {
  final VoidCallback onSubmit;
  const _PayButton({required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: 50,
      child: ElevatedButton.icon(
        onPressed: onSubmit,
        icon: const Icon(Icons.payment),
        label: const Text('Thanh toán VNPay', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      ),
    );
  }
}
