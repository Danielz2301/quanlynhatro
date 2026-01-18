import 'dart:async';
import 'dart:ui';
import 'package:quanlychungcu/Admin/adminPage/floor_service/child_fs.dart';
import 'package:quanlychungcu/Admin/adminPage/floor_service/containerAnh.dart';
import 'package:quanlychungcu/Admin/adminPage/floor_service/handleToSearchDetailsPage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyFloorService extends StatefulWidget {
  final String idApartmentBuilding;
  const MyFloorService({super.key, required this.idApartmentBuilding});

  @override
  State<MyFloorService> createState() => _MyFloorServiceState();
}

class _MyFloorServiceState extends State<MyFloorService> {
  bool _isSearching = false;

  void _startSearch() {
    setState(() => _isSearching = true);
  }

  void _stopSearch() {
    setState(() => _isSearching = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          _MainContent(idApartmentBuilding: widget.idApartmentBuilding, onSearchTap: _startSearch),
          if (_isSearching)
            _SearchOverlay(idApartmentBuilding: widget.idApartmentBuilding, onStopSearching: _stopSearch),
        ],
      ),
    );
  }
}

// --- WIDGETS ĐƯỢC TÁCH RA ---

class _MainContent extends StatelessWidget {
  final String idApartmentBuilding;
  final VoidCallback onSearchTap;

  const _MainContent({required this.idApartmentBuilding, required this.onSearchTap});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ContainerAnh(onSearchTap: onSearchTap),
          ChildFloorService(idApartmentBuilding: idApartmentBuilding),
        ],
      ),
    );
  }
}

class _SearchOverlay extends StatefulWidget {
  final String idApartmentBuilding;
  final VoidCallback onStopSearching;

  const _SearchOverlay({required this.idApartmentBuilding, required this.onStopSearching});

  @override
  State<_SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends State<_SearchOverlay> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoading = false;
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _searchApartments(String query) async {
    if (query.isEmpty) {
      if (mounted) setState(() => _searchResults.clear());
      return;
    }

    if (mounted) setState(() => _isLoading = true);

    try {
      final int apartmentName = int.parse(query);
      final snapshot = await FirebaseFirestore.instance
          .collectionGroup('Apartment')
          .where('ApartmentName', isEqualTo: apartmentName)
          .get();

      final results = <Map<String, dynamic>>[];
      for (final doc in snapshot.docs) {
        final path = doc.reference.path;
        // Ví dụ path: ApartmentBuilding/building_id/Floor/floor_id/Apartment/apartment_id
        final pathSegments = path.split('/');
        if (pathSegments.length >= 2 && pathSegments[0] == 'ApartmentBuilding' && pathSegments[1] == widget.idApartmentBuilding) {
            results.add({
                'idApartment': doc.id, // Lấy ID của phòng
                'idFloor': pathSegments[3], // Lấy ID của tầng
                'idApartmentBuilding': widget.idApartmentBuilding,
                'ApartmentName': doc['ApartmentName'],
            });
        }
      }
      if (mounted) {
        setState(() {
          _searchResults = results;
        });
      }
    } catch (e) {
      // Bỏ qua lỗi parse
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchApartments(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Text("Tìm Kiếm Phòng",
                    style: TextStyle(
                        color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, fontFamily: "Urbanist")),
                const SizedBox(height: 20),
                Container(
                  height: 55,
                  decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(30.0)),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.black54),
                        onPressed: widget.onStopSearching,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          decoration: const InputDecoration.collapsed(hintText: "Nhập số phòng..."),
                          keyboardType: TextInputType.number,
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 15.0),
                        child: Icon(Icons.search, color: Colors.black54, size: 28),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20.0),
                Expanded(
                  child: _buildSearchResults(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    if (_searchController.text.isNotEmpty && _searchResults.isEmpty) {
      return const Center(
          child: Text("Không tìm thấy phòng này",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 25, fontFamily: "Urbanist")));
    }
    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final apartment = _searchResults[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: MyButtonSearchToApartmentDetails(
            idApartmentBuilding: apartment['idApartmentBuilding'],
            idFloor: apartment['idFloor'],
            idApartment: apartment['idApartment'], // Truyền ID phòng vào
            ApartmentName: apartment['ApartmentName'],
          ),
        );
      },
    );
  }
}
