import 'package:quanlychungcu/Admin/components/con_month_tenant.dart';
import 'package:quanlychungcu/Admin/feature_page/add_month_room.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MonthAparment extends StatefulWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceName;
  const MonthAparment({
    super.key,
    required this.idApartmentBuilding,
    required this.idServiceAll,
    required this.idServiceName,
  });

  @override
  State<MonthAparment> createState() => _MonthAparmentState();
}

class _MonthAparmentState extends State<MonthAparment> {
  // Tối ưu 1: Gọn hóa State
  int _selectedYear = DateTime.now().year;
  String? _selectedMonthId;
  int? _selectedMonthNumber;

  late Future<List<int>> _availableYearsFuture;

  @override
  void initState() {
    super.initState();
    _availableYearsFuture = _fetchAvailableYears();
  }

  // --- LOGIC LẤY DỮ LIỆU ---
  Future<List<int>> _fetchAvailableYears() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("ApartmentBuilding").doc(widget.idApartmentBuilding)
        .collection("ServiceAll").doc(widget.idServiceAll)
        .collection('Month').get();

    final yearsSet = snapshot.docs.map((doc) => doc['Year'] as int).toSet();
    final sortedYears = yearsSet.toList()..sort((a, b) => b.compareTo(a));

    if (mounted && sortedYears.isNotEmpty && !sortedYears.contains(_selectedYear)) {
      setState(() => _selectedYear = sortedYears.first);
    }
    return sortedYears;
  }

  // --- LOGIC CẬP NHẬT STATE ---
  void _onYearSelected(int year) {
    if (_selectedYear != year) {
      setState(() {
        _selectedYear = year;
        _selectedMonthId = null; // Reset tháng khi đổi năm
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

  // --- UI BUILD ---
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _YearSelector(
          idApartmentBuilding: widget.idApartmentBuilding,
          idServiceAll: widget.idServiceAll,
          availableYearsFuture: _availableYearsFuture,
          selectedYear: _selectedYear,
          onYearSelected: _onYearSelected,
          onYearsUpdated: () => setState(() {
            _availableYearsFuture = _fetchAvailableYears();
          }),
        ),
        const Divider(height: 1),
        _MonthSelector(
          idApartmentBuilding: widget.idApartmentBuilding,
          idServiceAll: widget.idServiceAll,
          selectedYear: _selectedYear,
          selectedMonthId: _selectedMonthId,
          onMonthSelected: _onMonthSelected,
        ),
        const Divider(height: 1),
        Expanded(
          child: _selectedMonthId == null
              ? Center(
                  child: Text("Chọn một tháng để xem chi tiết",
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600)))
              : _TenantStatusGrid(
                  key: ValueKey(_selectedMonthId), // Rất quan trọng để build lại khi đổi tháng
                  idApartmentBuilding: widget.idApartmentBuilding,
                  idServiceAll: widget.idServiceAll,
                  idServiceMonth: _selectedMonthId!,
                  idServiceName: widget.idServiceName,
                  monthNumber: _selectedMonthNumber!,
                ),
        ),
      ],
    );
  }
}

// Tối ưu 2: Tách Widget chọn năm
class _YearSelector extends StatelessWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final Future<List<int>> availableYearsFuture;
  final int selectedYear;
  final ValueChanged<int> onYearSelected;
  final VoidCallback onYearsUpdated;

  const _YearSelector({
    required this.idApartmentBuilding,
    required this.idServiceAll,
    required this.availableYearsFuture,
    required this.selectedYear,
    required this.onYearSelected,
    required this.onYearsUpdated,
  });

  Future<void> _showAddYearDialog(BuildContext context) async {
    final yearController = TextEditingController(text: DateTime.now().year.toString());
    final newYear = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Thêm Năm Mới'),
        content: TextField(
          controller: yearController,
          decoration: const InputDecoration(hintText: "Nhập năm (ví dụ: 2024)"),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(child: const Text('Hủy'), onPressed: () => Navigator.of(dialogContext).pop()),
          TextButton(child: const Text('Thêm'), onPressed: () => Navigator.of(dialogContext).pop(int.tryParse(yearController.text))),
        ],
      ),
    );

    if (newYear != null && newYear > 2000) {
      await _addYear(context, newYear);
    }
  }

  Future<void> _addYear(BuildContext context, int year) async {
    WriteBatch batch = FirebaseFirestore.instance.batch();
    CollectionReference monthCollection = FirebaseFirestore.instance
        .collection("ApartmentBuilding").doc(idApartmentBuilding)
        .collection("ServiceAll").doc(idServiceAll)
        .collection('Month');

    for (int i = 1; i <= 12; i++) {
      batch.set(monthCollection.doc(), {
        'Month': i, 'Year': year, 'TimeStamp': Timestamp.now(),
      });
    }
    try {
      await batch.commit();
      onYearsUpdated(); // Báo cho widget cha biết cần fetch lại danh sách năm
    } catch (e) {
      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi khi thêm năm: $e")));
    }
  }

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
              if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();
              return DropdownButton<int>(
                value: selectedYear,
                items: snapshot.data!.map((year) => DropdownMenuItem(value: year, child: Text(year.toString()))).toList(),
                onChanged: (value) {
                  if (value != null) onYearSelected(value);
                },
              );
            },
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.green, size: 30),
            onPressed: () => _showAddYearDialog(context),
          ),
        ],
      ),
    );
  }
}

// Tối ưu 2: Tách Widget chọn tháng
class _MonthSelector extends StatelessWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final int selectedYear;
  final String? selectedMonthId;
  final Function(String, int) onMonthSelected;

  const _MonthSelector({
    required this.idApartmentBuilding,
    required this.idServiceAll,
    required this.selectedYear,
    required this.selectedMonthId,
    required this.onMonthSelected,
  });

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
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("Không có tháng nào trong năm nay"));

          final docs = snapshot.data!.docs..sort((a, b) => (a['Month'] as int).compareTo(b['Month'] as int));

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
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

// Tối ưu 2: Tách Widget lưới trạng thái
class _TenantStatusGrid extends StatelessWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceMonth;
  final String idServiceName;
  final int monthNumber;

  const _TenantStatusGrid({
    super.key,
    required this.idApartmentBuilding,
    required this.idServiceAll,
    required this.idServiceMonth,
    required this.idServiceName,
    required this.monthNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              const Text("Trạng Thái Hóa Đơn", style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.add_box, color: Colors.blue, size: 30),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyAddMonthRoom(
                      idApartmentBuilding: idApartmentBuilding,
                      idServiceAll: idServiceAll,
                      idServiceMonth: idServiceMonth,
                      idServiceName: idServiceName,
                      Month: monthNumber,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: UnifiedServiceTenantList(
            idApartmentBuilding: idApartmentBuilding,
            idServiceAll: idServiceAll,
            idServiceMonth: idServiceMonth,
          ),
        ),
      ],
    );
  }
}

// Các widget con (UnifiedServiceTenantList, ServiceTenantStatusCard) giữ nguyên vì đã tối ưu
class UnifiedServiceTenantList extends StatelessWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceMonth;

  const UnifiedServiceTenantList({
    super.key,
    required this.idApartmentBuilding,
    required this.idServiceAll,
    required this.idServiceMonth,
  });

  Future<void> _updateStatus(BuildContext context, String docId, bool currentStatus) async {
    try {
      final docRef = FirebaseFirestore.instance
          .collection("ApartmentBuilding").doc(idApartmentBuilding)
          .collection("ServiceAll").doc(idServiceAll)
          .collection('Month').doc(idServiceMonth)
          .collection('Room').doc(docId);

      await docRef.update({'Status': !currentStatus});

      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cập nhật trạng thái thành công!"), backgroundColor: Colors.green),
      );
    } catch (e) {
      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("ApartmentBuilding").doc(idApartmentBuilding)
          .collection("ServiceAll").doc(idServiceAll)
          .collection('Month').doc(idServiceMonth)
          .collection('Room')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("Chưa có hóa đơn nào cho tháng này."));
        if (snapshot.hasError) return const Center(child: Text("Đã có lỗi xảy ra"));

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 15.0, crossAxisSpacing: 15.0, childAspectRatio: 0.8),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final bool status = data['Status'] ?? false;

            return ServiceTenantStatusCard(
              apartmentName: (data['ApartmentName'] ?? 0).toString(),
              status: status,
              onStatusTap: () => _updateStatus(context, doc.id, status),
            );
          },
        );
      },
    );
  }
}

class ServiceTenantStatusCard extends StatelessWidget {
  final String apartmentName;
  final bool status;
  final VoidCallback onStatusTap;

  const ServiceTenantStatusCard({super.key, required this.apartmentName, required this.status, required this.onStatusTap});

  @override
  Widget build(BuildContext context) {
    final Color color = status ? Colors.green : Colors.red;
    final IconData icon = status ? Icons.check_circle : Icons.cancel;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias, // Đảm bảo child-widget bo góc theo Card
      child: InkWell(
        onTap: onStatusTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Icon(Icons.home_work_outlined, size: 40, color: color),
            const SizedBox(height: 8),
            Text("Phòng $apartmentName", style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16), textAlign: TextAlign.center),
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                // Sử dụng màu đồng nhất, không trong suốt
                color: color,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            )
          ],
        ),
      ),
    );
  }
}
