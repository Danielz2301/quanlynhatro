import 'package:quanlychungcu/Admin/adminPage/room_page.dart';
import 'package:quanlychungcu/Admin/components/con_floor_room.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SBFloor extends StatefulWidget {
  final String idApartmentBuilding;
  const SBFloor({super.key, required this.idApartmentBuilding});

  @override
  State<SBFloor> createState() => _SBFloorState();
}

class _SBFloorState extends State<SBFloor> {
  // Khi nhấp vào bất kỳ 1 trong các Apartment
  void _handleClickFloor(String documentIdApartmentBuilding,
      String documentIdFloor, int documentFloor) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => MyRoomPage(
                  idApartmentBuilding: documentIdApartmentBuilding,
                  idFloor: documentIdFloor,
                  Floor: documentFloor,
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
              .orderBy("Floor", descending: false)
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
                    return MyContainerFloorAndRoom(
                      key: ValueKey(indexOfA.id), // Unique key for optimization
                      onTap: () => _handleClickFloor(widget.idApartmentBuilding,
                          indexOfA.id, indexOfA['Floor']),
                      data: indexOfA['Floor'],
                      text: "Tầng ",
                      colorText: const Color.fromARGB(255, 163, 214, 184),
                      colorContainer: const Color.fromARGB(255, 163, 214, 184),
                      icon: const Icon(
                        Icons.elevator,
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
