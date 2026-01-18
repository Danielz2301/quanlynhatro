import 'package:quanlychungcu/Admin/components/con_floor_room.dart';
import 'package:quanlychungcu/Admin/adminPage/apartment_tenant.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SBApartment extends StatefulWidget {
  final String idApartmentBuilding;
  final String idApartmentFloor;
  const SBApartment(
      {super.key,
      required this.idApartmentBuilding,
      required this.idApartmentFloor});

  @override
  State<SBApartment> createState() => _SBApartmentState();
}

class _SBApartmentState extends State<SBApartment> {

  void _handleClickApartment(
      String documentIdApartmentBuilding,
      String documentIdApartmentFloor,
      String documentIdApartment,
      int apartmentName) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => MyApartmentDetails(
                  idApartmentBuilding: documentIdApartmentBuilding,
                  idApartmentFloor: documentIdApartmentFloor,
                  idApartment: documentIdApartment,
                  apartmentName: apartmentName,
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
              .collection("Floor")
              .doc(widget.idApartmentFloor)
              .collection("Apartment")
              .orderBy("ApartmentName", descending: false)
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
                    final indexOfA = snapshot.data!.docs[index];
                    final apartmentData = indexOfA.data();
                    final status = apartmentData['Status'] as bool? ?? false;

                    Color statusColor = status ? Colors.green : Colors.red;
                    return MyContainerFloorAndRoom(
                      key: ValueKey(indexOfA.id), // Unique key for optimization
                      onTap: () => _handleClickApartment(
                          widget.idApartmentBuilding,
                          widget.idApartmentFloor,
                          indexOfA.id,
                          indexOfA['ApartmentName']),
                      data: indexOfA['ApartmentName'],
                      text: "Phòng ",
                      colorText: statusColor,
                      colorContainer: statusColor.withOpacity(0.15),
                      icon: Icon(
                        Icons.home,
                        size: 30,
                        color: statusColor,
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
