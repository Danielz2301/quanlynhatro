import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MyAddTenantApartment extends StatefulWidget {
  final String idApartmentBuilding;
  final String idApartmentFloor;
  final String idApartment;
  final int idApartmentName;

  const MyAddTenantApartment({
    super.key,
    required this.idApartmentBuilding,
    required this.idApartmentFloor,
    required this.idApartment,
    required this.idApartmentName,
  });

  @override
  State<MyAddTenantApartment> createState() => _MyAddTenantApartmentState();
}

class _MyAddTenantApartmentState extends State<MyAddTenantApartment> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  int? _sex; // 1 for Male, 0 for Female
  bool _isAdding = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _addTenant() async {
    if (!(_formKey.currentState?.validate() ?? false) || _sex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập email và chọn giới tính.')),
      );
      return;
    }

    setState(() => _isAdding = true);

    final email = _emailController.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final userDocRef = FirebaseFirestore.instance.collection('Users').doc(email);
      final userDoc = await userDocRef.get();

      if (!userDoc.exists) {
        messenger.showSnackBar(const SnackBar(content: Text('Lỗi: Người dùng với email này chưa đăng ký.')));
        return;
      }

      final userData = userDoc.data()!;
      final currentApartment = userData['idApartment'] as String?;

      if (userData['role'] == '2' && currentApartment != null && currentApartment.isNotEmpty) {
        messenger.showSnackBar(const SnackBar(content: Text('Lỗi: Người dùng này đã thuộc về một phòng khác.')));
        return;
      }

      final batch = FirebaseFirestore.instance.batch();

      // Reference to the apartment document
      final apartmentDocRef = FirebaseFirestore.instance
          .collection("ApartmentBuilding").doc(widget.idApartmentBuilding)
          .collection("Floor").doc(widget.idApartmentFloor)
          .collection("Apartment").doc(widget.idApartment);

      // Add user to the Tenant sub-collection
      final tenantDocRef = apartmentDocRef.collection("Tenant").doc(email);

      batch.set(tenantDocRef, {
        "Email": email,
        "Name": userData['username'] ?? 'Chưa cập nhật',
        "Phone": userData['Phone'] ?? 'Chưa cập nhật',
        "CCCD": userData['CCCD'] ?? 'Chưa cập nhật',
        "Sex": _sex,
      });

      // Update the main User document with apartment info
      batch.update(userDocRef, {
        'idApartmentBuilding': widget.idApartmentBuilding,
        'idApartmentFloor': widget.idApartmentFloor,
        'idApartment': widget.idApartment,
        'idApartmentName': widget.idApartmentName,
        'role': '2',
        'Sex': _sex.toString(),
      });

      // ***FIX: Update the apartment's status to true (occupied)***
      batch.update(apartmentDocRef, {'Status': true});

      await batch.commit();

      messenger.showSnackBar(const SnackBar(content: Text('Thêm cư dân thành công!'), backgroundColor: Colors.green));
      navigator.pop();

    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Đã xảy ra lỗi: $e')));
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Thêm cư dân cho phòng ${widget.idApartmentName}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email người dùng',
                  hintText: 'Nhập email đã đăng ký của cư dân',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  if (!RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(value)) {
                    return 'Vui lòng nhập email hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(
                  labelText: 'Giới tính',
                  border: OutlineInputBorder(),
                ),
                value: _sex,
                items: const [
                  DropdownMenuItem(value: 1, child: Text("Nam")),
                  DropdownMenuItem(value: 0, child: Text("Nữ")),
                ],
                onChanged: (value) => setState(() => _sex = value),
                validator: (value) => value == null ? 'Vui lòng chọn giới tính' : null,
              ),
              const Spacer(),
              _isAdding
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _addTenant,
                      icon: const Icon(Icons.person_add),
                      label: const Text("Thêm Cư Dân"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
