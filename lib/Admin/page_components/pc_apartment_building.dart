import 'package:quanlychungcu/Admin/adminPage/floor_service/floor_service.dart';
import 'package:quanlychungcu/Admin/components/con_apartmentBuilding.dart';
import 'package:quanlychungcu/Admin/feature_page/add_apartment_building.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EApartmentBuilding extends StatefulWidget {
  const EApartmentBuilding({super.key});

  @override
  State<EApartmentBuilding> createState() => _EApartmentBuildingState();
}

class _EApartmentBuildingState extends State<EApartmentBuilding> {
  late Future<List<DocumentSnapshot>> _apartmentBuildingsFuture;
  bool _dialogShown = false; // Flag to ensure dialog is shown only once

  Future<List<DocumentSnapshot>> _fetchApartmentBuildings() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null || user.email == null) {
        return [];
      }

      final userCodeSnapshot = await FirebaseFirestore.instance
          .collection('Users')
          .doc(user.email!)
          .collection('CODE')
          .get();

      final userBuildingCodes = userCodeSnapshot.docs
          .map((doc) => doc['ApartmentBuildingCode'] as String)
          .toList();

      if (userBuildingCodes.isEmpty) {
        return [];
      }

      final apartmentBuildingSnapshot = await FirebaseFirestore.instance
          .collection('ApartmentBuilding')
          .where('CODE', whereIn: userBuildingCodes)
          .get();

      return apartmentBuildingSnapshot.docs;
    } catch (e) {
      print("Error in _fetchApartmentBuildings: $e");
      throw Exception('Failed to fetch apartment buildings: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _apartmentBuildingsFuture = _fetchApartmentBuildings();
  }

  void _navigateToDetailsPage(BuildContext context, String documentId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyFloorService(idApartmentBuilding: documentId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 3,
      child: FutureBuilder<List<DocumentSnapshot>>(
        future: _apartmentBuildingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.hasData) {
            if (snapshot.data!.isEmpty) {
              // Only show dialog if it hasn't been shown before
              if (!_dialogShown) {
                _dialogShown = true; // Set flag to true
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (BuildContext dialogContext) {
                        return AlertDialog(
                          content: const Text(
                            "Hãy thêm Toà Nhà Chung Cư hay Nhà Trọ để bắt đầu quản lý",
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          actions: <Widget>[
                            TextButton(
                              child: const Text("Đóng"),
                              onPressed: () {
                                // Only pop the dialog
                                Navigator.of(dialogContext).pop();
                              },
                            ),
                          ],
                        );
                      },
                    );
                  }
                });
              }
              // Return an empty container to show behind the dialog
              return const SizedBox.shrink();
            } else {
              final apartmentBuildings = snapshot.data!;
              return ListView.builder(
                itemCount: apartmentBuildings.length,
                itemExtent: 160.0,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  final apartmentBuilding = apartmentBuildings[index];
                  return MyContainerApartmentBuilding(
                    key: ValueKey(apartmentBuilding.id),
                    onTap: () =>
                        _navigateToDetailsPage(context, apartmentBuilding.id),
                    apartmentBuildingName:
                        apartmentBuilding['ApartmentBuildingName'],
                    own: apartmentBuilding['Own'],
                    phone: apartmentBuilding['Phone'],
                    address: apartmentBuilding['City'],
                    amount: (apartmentBuilding['Amount'] ?? 0).toString(),
                    amountFloor: (apartmentBuilding['AmountFloor'] ?? 0).toString(),
                    code: apartmentBuilding['CODE'],
                  );
                },
              );
            }
          }

          // Fallback case
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
