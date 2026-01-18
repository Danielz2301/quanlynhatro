import 'package:quanlychungcu/Admin/components/deleteIcon.dart';
import 'package:quanlychungcu/Admin/components/updateIcon.dart';
import 'package:flutter/material.dart';

class MyContainerServiceMonthTenant extends StatelessWidget {
  final Function() onTapDelete;
  final Function() onTapUpdate;
  final int idApartmentName;
  final String tenantEmail;
  final bool Status;
  MyContainerServiceMonthTenant(
      {super.key,
      required this.idApartmentName,
      required this.tenantEmail,
      required this.onTapDelete,
      required this.Status,
      required this.onTapUpdate});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        child: SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Status == true ? Colors.green : Colors.red,
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromARGB(255, 149, 208, 238)
                            .withOpacity(0.5),
                        spreadRadius: 5,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  margin: const EdgeInsets.only(top: 25, left: 20, right: 5),
                  child: const Icon(
                    Icons.home,
                    size: 30,
                  )),
              Column(
                children: [
                  const SizedBox(
                    height: 25,
                  ),
                  IconDelete(
                    ontap: onTapDelete,
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  IconUpdate(
                    ontap: onTapUpdate,
                    colorContainer: Colors.black,
                  )
                ],
              )
            ],
          ),
          const SizedBox(height: 5), // Add some space
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  "Căn Hộ " + idApartmentName.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Status == true ? Colors.green : Colors.red,
                    fontSize: 20,
                    fontFamily: "Urbanist",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          // Display the tenant's email
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  tenantEmail.split('@')[0],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Status == true ? Colors.green : Colors.red,
                    fontSize: 20,
                    fontFamily: "Urbanist",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ));
  }
}
