import 'package:quanlychungcu/utils/performance_logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Debug script để kiểm tra dữ liệu thanh toán bằng PerformanceLogger.
class DebugPaymentData extends StatefulWidget {
  final String apartmentBuildingId;
  final String serviceAllId;
  final String monthId;

  const DebugPaymentData({
    super.key,
    required this.apartmentBuildingId,
    required this.serviceAllId,
    required this.monthId,
  });

  @override
  State<DebugPaymentData> createState() => _DebugPaymentDataState();
}

class _DebugPaymentDataState extends State<DebugPaymentData> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _runDebug();
  }

  Future<void> _runDebug() async {
    await _debugFirestoreData();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debug data has been logged. Check Performance Debug Page.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _debugFirestoreData() async {
    await PerformanceLogger.timeAsync('DebugPayment.AllData', () async {
      try {
        // Get ServiceAll data
        final serviceAll = await PerformanceLogger.timeAsync('DebugPayment.GetServiceAll', () {
          return FirebaseFirestore.instance
              .collection('ApartmentBuilding')
              .doc(widget.apartmentBuildingId)
              .collection('ServiceAll')
              .doc(widget.serviceAllId)
              .get();
        });
        PerformanceLogger.log(
          'SERVICE ALL: Exists=${serviceAll.exists}, Data=${serviceAll.data()}',
          name: 'DebugPayment',
        );

        // Get Month data
        final monthData = await PerformanceLogger.timeAsync('DebugPayment.GetMonth', () {
          return serviceAll.reference.collection('Month').doc(widget.monthId).get();
        });
        PerformanceLogger.log(
          'MONTH: Exists=${monthData.exists}, Data=${monthData.data()}',
          name: 'DebugPayment',
        );

        // Get Room data
        final roomSnapshot = await PerformanceLogger.timeAsync('DebugPayment.GetRooms', () {
          return monthData.reference.collection('Room').get();
        });
        PerformanceLogger.log('ROOM COUNT: ${roomSnapshot.docs.length}', name: 'DebugPayment');

        for (var doc in roomSnapshot.docs) {
          final data = doc.data();
          PerformanceLogger.log(
            'ROOM ID: ${doc.id}, Data: $data, Money Type: ${data['Money']?.runtimeType}',
            name: 'DebugPayment.RoomDetail',
          );
        }
      } catch (e, s) {
        PerformanceLogger.log('ERROR: $e\n$s', name: 'DebugPayment.Error');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Debug Payment Data')),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : const Text(
                'Kiểm tra Performance Debug Page để xem dữ liệu.',
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}
