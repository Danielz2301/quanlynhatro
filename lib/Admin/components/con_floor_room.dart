import 'package:flutter/material.dart';

class MyContainerFloorAndRoom extends StatelessWidget {
  final Function()? onTap;
  final Icon? icon;
  final Color? colorText;
  final int? data;
  final String text;
  final Color? colorContainer;
  const MyContainerFloorAndRoom(
      {super.key,
      this.onTap,
      this.icon,
      this.colorText,
      this.data,
      required this.text,
      this.colorContainer});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: colorContainer),
                margin: const EdgeInsets.only(top: 25, left: 25, right: 5),
                child: icon),
            const SizedBox(height: 8),
            Text(
              text + (data?.toString() ?? ''),
              style: TextStyle(
                  color: colorText,
                  fontSize: 20,
                  fontFamily: "Urbanist",
                  fontWeight: FontWeight.bold),
            ),
          ],
        ));
  }
}
