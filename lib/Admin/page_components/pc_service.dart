import 'package:quanlychungcu/Admin/adminPage/service_page.dart';
import 'package:quanlychungcu/Admin/components/con_service.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SBService extends StatefulWidget {
  final String idApartmentBuilding;
  const SBService({super.key, required this.idApartmentBuilding});

  @override
  State<SBService> createState() => _SBServiceState();
}

class _SBServiceState extends State<SBService> {
  // Khi nhấp vào bất kỳ 1 trong các ServiceAll
  void _handleClickServiceAll(String documentIdApartmentBuilding,
      String documentIdService, String documentIdServiceName) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => MyServicePage(
                  idApartmentBuilding: documentIdApartmentBuilding,
                  idServiceAll: documentIdService,
                  idServiceName: documentIdServiceName,
                )));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection("ApartmentBuilding")
              .doc(widget.idApartmentBuilding)
              .collection("ServiceAll")
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: snapshot.data!.docs.length,
                  itemExtent: 150.0, // Kích thước cố định cho horizontal list
                  physics: const BouncingScrollPhysics(), // Smooth scrolling
                  itemBuilder: (context, index) {
                    //get the list of ApartmentBuilding
                    final indexOfSA = snapshot.data!.docs[index];
                    return MyContainerService(
                      key:
                          ValueKey(indexOfSA.id), // Unique key for optimization
                      onTap: () => _handleClickServiceAll(
                          widget.idApartmentBuilding,
                          indexOfSA.id,
                          indexOfSA['ServiceName']),
                      data: indexOfSA['ServiceName'],
                      text: "",
                      colorText: const Color.fromARGB(255, 149, 208, 238),
                      colorContainer: const Color.fromARGB(255, 149, 208, 238),
                      icon: const Icon(
                        Icons.shop_2,
                        size: 30,
                        color: Colors.white,
                      ),
                    );
                  });
            } else if (snapshot.hasError) {
              return Center(
                child: Text('Error:${snapshot.error}'),
              );
            }
            return const Center(
              child: LottieLoadingIndicator(),
            );
          }),
    );
  }
}
