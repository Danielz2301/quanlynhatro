import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class RevenuePage extends StatefulWidget {
  final String idApartmentBuilding;
  const RevenuePage({super.key, required this.idApartmentBuilding});

  @override
  State<RevenuePage> createState() => _RevenuePageState();
}

class _RevenuePageState extends State<RevenuePage> {
  int _selectedYear = DateTime.now().year;
  // Sử dụng FutureBuilder để quản lý state tốt hơn
  late Future<List<int>> _availableYearsFuture;

  @override
  void initState() {
    super.initState();
    _availableYearsFuture = _fetchAvailableYears();
  }

  Future<List<int>> _fetchAvailableYears() async {
    try {
      final servicesSnapshot = await FirebaseFirestore.instance
          .collection('ApartmentBuilding')
          .doc(widget.idApartmentBuilding)
          .collection('ServiceAll')
          .get();

      Set<int> years = {};
      for (var serviceDoc in servicesSnapshot.docs) {
        final monthQuery = await serviceDoc.reference.collection('Month').get();
        for (var monthDoc in monthQuery.docs) {
          if (monthDoc.exists && monthDoc.data().containsKey('Year')) {
            years.add(monthDoc.data()['Year'] as int);
          }
        }
      }
      final sortedYears = years.toList()..sort((a, b) => b.compareTo(a));

      // Nếu năm hiện tại không có trong ds, chọn năm đầu tiên
      if (mounted && sortedYears.isNotEmpty && !sortedYears.contains(_selectedYear)) {
        setState(() {
          _selectedYear = sortedYears.first;
        });
      }
      return sortedYears;
    } catch (e) {
      print("Error fetching available years: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>> _calculateRevenueForYear(int year) async {
    Map<int, double> tempMonthlyRevenue = Map.fromIterables(List.generate(12, (i) => i + 1), List.filled(12, 0.0));
    double tempTotalRevenue = 0;

    try {
      final servicesSnapshot = await FirebaseFirestore.instance
          .collection('ApartmentBuilding')
          .doc(widget.idApartmentBuilding)
          .collection('ServiceAll')
          .get();

      for (var serviceDoc in servicesSnapshot.docs) {
        final monthQuery = await serviceDoc.reference.collection('Month').where('Year', isEqualTo: year).get();

        for (var monthDoc in monthQuery.docs) {
          final roomQuery = await monthDoc.reference.collection('Room').where('Status', isEqualTo: true).get();
          double monthTotal = 0;
          for (var roomDoc in roomQuery.docs) {
            final moneyString = roomDoc.data()['Money']?.toString() ?? '0';
            monthTotal += double.tryParse(moneyString) ?? 0.0;
          }

          int month = monthDoc.data()['Month'];
          tempMonthlyRevenue[month] = (tempMonthlyRevenue[month] ?? 0) + monthTotal;
        }
      }

      tempTotalRevenue = tempMonthlyRevenue.values.fold(0.0, (sum, val) => sum + val);

      return {
        'total': tempTotalRevenue,
        'monthly': tempMonthlyRevenue,
      };
    } catch (e) {
      print("Error calculating revenue: $e");
      return {'total': 0.0, 'monthly': tempMonthlyRevenue};
    }
  }

  void _onYearSelected(int year) {
    if (_selectedYear != year) {
      setState(() {
        _selectedYear = year;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Doanh thu"),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<List<int>>(
        future: _availableYearsFuture,
        builder: (context, yearsSnapshot) {
          if (yearsSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (yearsSnapshot.hasError || !yearsSnapshot.hasData || yearsSnapshot.data!.isEmpty) {
            return const Center(child: Text("Không có dữ liệu doanh thu."));
          }

          final availableYears = yearsSnapshot.data!;

          return FutureBuilder<Map<String, dynamic>>(
            future: _calculateRevenueForYear(_selectedYear),
            builder: (context, revenueSnapshot) {
              if (revenueSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (revenueSnapshot.hasError || !revenueSnapshot.hasData) {
                 return const Center(child: Text("Lỗi khi tính toán doanh thu."));
              }

              final totalRevenue = revenueSnapshot.data!['total'] as double;
              final monthlyRevenue = revenueSnapshot.data!['monthly'] as Map<int, double>;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _YearSelector(
                      availableYears: availableYears,
                      selectedYear: _selectedYear,
                      onYearSelected: _onYearSelected,
                    ),
                    const SizedBox(height: 24),
                    _TotalRevenueCard(
                      selectedYear: _selectedYear,
                      totalRevenue: totalRevenue,
                    ),
                    const SizedBox(height: 24),
                    _LineChartCard(monthlyRevenue: monthlyRevenue),
                    const SizedBox(height: 24),
                    _MonthlyDetailsCard(monthlyRevenue: monthlyRevenue),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// --- Tách Widgets để tối ưu ---

class _YearSelector extends StatelessWidget {
  final List<int> availableYears;
  final int selectedYear;
  final ValueChanged<int> onYearSelected;

  const _YearSelector({
    required this.availableYears,
    required this.selectedYear,
    required this.onYearSelected,
  });

  @override
  Widget build(BuildContext context) {
     return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Chọn năm:",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 45,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: availableYears.length,
            itemBuilder: (context, index) {
              final year = availableYears[index];
              final isSelected = year == selectedYear;
              return Padding(
                padding: const EdgeInsets.only(right: 10.0),
                child: ChoiceChip(
                  label: Text(year.toString(), style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                  selected: isSelected,
                  onSelected: (bool selected) {
                    if (selected) onYearSelected(year);
                  },
                  backgroundColor: Colors.white,
                  selectedColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: isSelected ? Theme.of(context).primaryColor : Colors.grey[300]!)
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TotalRevenueCard extends StatelessWidget {
  final int selectedYear;
  final double totalRevenue;

  const _TotalRevenueCard({required this.selectedYear, required this.totalRevenue});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.blue[800],
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Tổng doanh thu năm $selectedYear",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatCurrency(totalRevenue),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
            const Icon(Icons.show_chart_rounded, color: Colors.white54, size: 40),
          ],
        ),
      ),
    );
  }
}

class _LineChartCard extends StatelessWidget {
  final Map<int, double> monthlyRevenue;

  const _LineChartCard({required this.monthlyRevenue});

  @override
  Widget build(BuildContext context) {
    final spots = List.generate(12, (i) => FlSpot(i.toDouble(), monthlyRevenue[i + 1] ?? 0));

    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Biểu đồ doanh thu hàng tháng",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[200]!, strokeWidth: 1),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        getTitlesWidget: (value, meta) => Padding(
                          padding: const EdgeInsets.only(top: 10.0),
                          child: Text('T${value.toInt() + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 60,
                        getTitlesWidget: (value, meta) => Text(_formatShortCurrency(value), style: const TextStyle(fontSize: 10)),
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      gradient: LinearGradient(colors: [Colors.blue.shade300, Colors.blue.shade800]),
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [Colors.blue.withOpacity(0.3), Colors.blue.withOpacity(0.0)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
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

class _MonthlyDetailsCard extends StatelessWidget {
  final Map<int, double> monthlyRevenue;

  const _MonthlyDetailsCard({required this.monthlyRevenue});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Chi tiết doanh thu theo tháng",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 12,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final month = index + 1;
                final revenue = monthlyRevenue[month] ?? 0;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: revenue > 0 ? Colors.green[100] : Colors.grey[200],
                    child: Text("T$month", style: TextStyle(fontWeight: FontWeight.bold, color: revenue > 0 ? Colors.green[800] : Colors.grey[600])),
                  ),
                  title: Text("Tháng $month", style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text(
                    _formatCurrency(revenue),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: revenue > 0 ? Colors.green[800] : Colors.grey[600],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// --- Helper Functions (không đổi) ---

String _formatCurrency(double amount) {
  final formatter = NumberFormat('#,###');
  return '${formatter.format(amount)} VNĐ';
}

String _formatShortCurrency(double amount) {
  if (amount >= 1000000) {
    return '${(amount / 1000000).toStringAsFixed(1)}M';
  } else if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(0)}K';
  } else {
    return amount.toStringAsFixed(0);
  }
}
