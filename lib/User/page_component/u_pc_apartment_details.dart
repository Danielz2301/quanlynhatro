import 'package:quanlychungcu/User/components/u_con_apartment_details.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class User_SBApartmentDetails extends StatefulWidget {
  final String idApartmentFloor;
  final String idApartmentBuilding;
  final String idApartment;
  const User_SBApartmentDetails(
      {super.key,
      required this.idApartmentFloor,
      required this.idApartmentBuilding,
      required this.idApartment});

  @override
  State<User_SBApartmentDetails> createState() =>
      _User_SBApartmentDetailsState();
}

class _User_SBApartmentDetailsState extends State<User_SBApartmentDetails> {
  late final Stream<QuerySnapshot> _tenantStream;

  @override
  void initState() {
    super.initState();
    _tenantStream = FirebaseFirestore.instance
        .collection("ApartmentBuilding")
        .doc(widget.idApartmentBuilding)
        .collection("Floor")
        .doc(widget.idApartmentFloor)
        .collection("Apartment")
        .doc(widget.idApartment)
        .collection("Tenant")
        .orderBy("Email", descending: false)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: StreamBuilder<QuerySnapshot>(
          stream: _tenantStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text('Error:${snapshot.error}'),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasData && snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text("Không Có Dữ Liệu"),
              );
            }

            if (snapshot.hasData) {
              return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    //get the list of ApartmentBuilding
                    final indexOfAD = snapshot.data!.docs[index];
                    return ApartmentTenantInfoCard(
                      onTap: () {},
                      email: indexOfAD['Email'],
                      name: indexOfAD['Name'],
                      sex: indexOfAD['Sex'].toString(),
                      idApartmentBuilding: widget.idApartmentBuilding,
                      idApartmentFloor: widget.idApartmentFloor,
                      idApartment: widget.idApartment,
                      tenantId: indexOfAD.id,
                    );
                  });
            }

            return const Center(
              child: Text("Không Có Dữ Liệu"),
            );
          }),
    );
  }
}
