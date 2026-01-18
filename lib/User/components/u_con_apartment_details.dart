import 'package:flutter/material.dart';

// Tối ưu: Đổi tên widget, sử dụng Card và layout rõ ràng hơn
class ApartmentTenantInfoCard extends StatelessWidget {
  // Giữ lại các tham số không dùng để tương thích API
  final String idApartmentFloor;
  final String idApartmentBuilding;
  final String idApartment;
  final String tenantId;
  final Function()? onTap;
  
  final String email;
  final String name;
  final String sex;

  const ApartmentTenantInfoCard({
    super.key,
    this.onTap,
    required this.email,
    required this.name,
    required this.sex,
    required this.tenantId,
    required this.idApartmentFloor,
    required this.idApartmentBuilding,
    required this.idApartment,
  });

  @override
  Widget build(BuildContext context) {
    // Tối ưu: Xác định các biến một lần để tránh lặp lại
    final bool isMale = sex.toString() == '1';
    final String avatarAsset =
        isMale ? 'assets/avatars/avatar_boy.png' : 'assets/avatars/avatar_female.png';
    final String genderText = isMale ? 'Nam' : 'Nữ';

    // Tối ưu: Sử dụng Card và InkWell thay vì GestureDetector và Container
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      clipBehavior: Clip.antiAlias,
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Tối ưu: Tăng kích thước avatar để dễ nhìn hơn
              CircleAvatar(
                radius: 30,
                backgroundImage: AssetImage(avatarAsset),
              ),
              const SizedBox(width: 16),
              // Tối ưu: Sử dụng Expanded để xử lý tên/email dài
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontFamily: "Urbanist",
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: TextStyle(
                        fontFamily: "Urbanist",
                        color: Colors.grey.shade700,
                        fontSize: 14,
                      ),
                       overflow: TextOverflow.ellipsis,
                    ),
                     const SizedBox(height: 4),
                     Text(
                      "Giới tính: $genderText",
                      style: TextStyle(
                        fontFamily: "Urbanist",
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
               // Tối ưu: Thêm icon để chỉ dẫn có thể nhấn vào
              if (onTap != null) 
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade600),
            ],
          ),
        ),
      ),
    );
  }
}