import 'package:flutter/material.dart';

class MyContainerApartmentDetails extends StatelessWidget {
  final Function()? onTapDelete;
  final String Email;
  final String Name;
  final String Sex;
  final String idApartmentBuilding;
  final String idApartmentFloor;
  final String idApartment;
  final String tenantId;
  const MyContainerApartmentDetails(
      {super.key,
      this.onTapDelete,
      required this.Email,
      required this.Name,
      required this.Sex,
      required this.idApartmentBuilding,
      required this.idApartmentFloor,
      required this.idApartment,
      required this.tenantId});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.shade100.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: Sex == "1"
                  ? const AssetImage('assets/avatars/avatar_boy.png')
                  : const AssetImage('assets/avatars/avatar_female.png'),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Email,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
              onPressed: onTapDelete,
            ),
          ],
        ),
      ),
    );
  }
}
