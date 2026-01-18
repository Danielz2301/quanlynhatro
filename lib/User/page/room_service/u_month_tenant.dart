import 'package:quanlychungcu/Admin/components/con_month_tenant.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/page/room_service/u_service_tenant.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserInvoiceViewer extends StatefulWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceName;
  final int idApartmentName;
  
  const UserInvoiceViewer({
    super.key,
    required this.idApartmentBuilding,
    required this.idServiceAll,
    required this.idServiceName,
    required this.idApartmentName,
  });

  @override
  State<UserInvoiceViewer> createState() => _UserInvoiceViewerState();
}

class _UserInvoiceViewerState extends State<UserInvoiceViewer> {
  int _selectedYear = DateTime.now().year;
  String? _selectedMonthId;
  int? _selectedMonthNumber;
  late Future<List<int>> _availableYearsFuture;

  @override
  void initState() {
    super.initState();
    _availableYearsFuture = _fetchAvailableYears();
  }

  Future<List<int>> _fetchAvailableYears() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection("ApartmentBuilding").doc(widget.idApartmentBuilding)
          .collection("ServiceAll").doc(widget.idServiceAll)
          .collection('Month').get();

      if (snapshot.docs.isEmpty) return [];

      final yearsSet = snapshot.docs.map((doc) => doc.data()['Year'] as int).toSet();
      final sortedYears = yearsSet.toList()..sort((a, b) => b.compareTo(a));

      if (mounted && !sortedYears.contains(_selectedYear)) {
        setState(() => _selectedYear = sortedYears.first);
      }
      return sortedYears;
    } catch (e) {
      print("Lỗi khi lấy danh sách năm: $e");
      return [];
    }
  }

  void _onYearSelected(int year) {
    if (_selectedYear != year) {
      setState(() {
        _selectedYear = year;
        _selectedMonthId = null;
        _selectedMonthNumber = null;
      });
    }
  }

  void _onMonthSelected(String monthId, int monthNumber) {
    setState(() {
      _selectedMonthId = monthId;
      _selectedMonthNumber = monthNumber;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email;
    if (userEmail == null) {
      return const Center(child: Text("Lỗi: Không thể xác thực người dùng."));
    }

    return Column(
      children: [
        _YearSelector(
          availableYearsFuture: _availableYearsFuture,
          selectedYear: _selectedYear,
          onYearSelected: _onYearSelected,
        ),
        const Divider(height: 1),
        _MonthSelector(
          key: ValueKey(_selectedYear),
          idApartmentBuilding: widget.idApartmentBuilding,
          idServiceAll: widget.idServiceAll,
          selectedYear: _selectedYear,
          selectedMonthId: _selectedMonthId,
          onMonthSelected: _onMonthSelected,
        ),
        const Divider(height: 1),
        Expanded(
          child: _selectedMonthId == null
              ? Center(child: Text("Chọn một tháng để xem chi tiết", style: TextStyle(fontSize: 16, color: Colors.grey.shade600)))
              : _InvoiceDetails(
                  key: ValueKey(_selectedMonthId),
                  idApartmentBuilding: widget.idApartmentBuilding,
                  idServiceAll: widget.idServiceAll,
                  idServiceMonth: _selectedMonthId!,
                  idServiceName: widget.idServiceName,
                  idApartmentName: widget.idApartmentName,
                  month: _selectedMonthNumber!,
                  year: _selectedYear,
                  userEmail: userEmail, // SỬA LỖI: Truyền userEmail vào
                ),
        ),
      ],
    );
  }
}

class _YearSelector extends StatelessWidget {
  final Future<List<int>> availableYearsFuture;
  final int selectedYear;
  final ValueChanged<int> onYearSelected;

  const _YearSelector({required this.availableYearsFuture, required this.selectedYear, required this.onYearSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          const Text("Năm:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Spacer(),
          FutureBuilder<List<int>>(
            future: availableYearsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Text("Chưa có dữ liệu");
              }
              return DropdownButton<int>(
                value: selectedYear,
                items: snapshot.data!.map((year) => DropdownMenuItem(value: year, child: Text(year.toString()))).toList(),
                onChanged: (value) {
                  if (value != null) onYearSelected(value);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  final String idApartmentBuilding, idServiceAll;
  final int selectedYear;
  final String? selectedMonthId;
  final Function(String, int) onMonthSelected;

  const _MonthSelector({super.key, required this.idApartmentBuilding, required this.idServiceAll, required this.selectedYear, this.selectedMonthId, required this.onMonthSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("ApartmentBuilding").doc(idApartmentBuilding)
            .collection("ServiceAll").doc(idServiceAll)
            .collection('Month').where('Year', isEqualTo: selectedYear)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: LottieLoadingIndicator());
          if (snapshot.hasError) return Center(child: Text('Lỗi: ${snapshot.error}'));
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("Không có hóa đơn trong năm nay"));

          final docs = snapshot.data!.docs..sort((a, b) => (a['Month'] as int).compareTo(b['Month'] as int));

          return ListView.builder(
            scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(8), itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              return MyContainerServiceMonth(
                onTap: () => onMonthSelected(doc.id, doc['Month']),
                isSelected: doc.id == selectedMonthId,
                Month: doc['Month'],
              );
            },
          );
        },
      ),
    );
  }
}

class _InvoiceDetails extends StatelessWidget {
  final String idApartmentBuilding, idServiceAll, idServiceMonth, idServiceName;
  final int idApartmentName, month, year;
  final String userEmail;

  const _InvoiceDetails({super.key, required this.idApartmentBuilding, required this.idServiceAll, required this.idServiceMonth, required this.idServiceName, required this.idApartmentName, required this.month, required this.year, required this.userEmail});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text("Hóa đơn của bạn", style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const Divider(),
        Expanded(
          child: UserInvoiceDetails(
            idApartmentBuilding: idApartmentBuilding,
            idServiceAll: idServiceAll,
            idServiceMonth: idServiceMonth,
            idServiceName: idServiceName,
            month: month,
            year: year,
            idApartmentName: idApartmentName,
            userEmail: userEmail,
          ),
        ),
      ],
    );
  }
}
