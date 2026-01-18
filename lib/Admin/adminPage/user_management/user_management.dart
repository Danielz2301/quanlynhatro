import 'dart:async';
import 'dart:ui';
import 'package:quanlychungcu/Admin/adminPage/user_management/item_user_management.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  bool _isSearching = false;
  late final Future<String?> _adminCodeFuture;

  @override
  void initState() {
    super.initState();
    _adminCodeFuture = _fetchAdminCode();
  }

  // SỬA LỖI: Viết lại hàm để cú pháp rõ ràng và an toàn hơn
  Future<String?> _fetchAdminCode() async {
    try {
      final email = FirebaseAuth.instance.currentUser?.email;
      if (email == null) {
        return null;
      }
      final userDoc = await FirebaseFirestore.instance.collection('Users').doc(email).get();
      if (userDoc.exists) {
        final data = userDoc.data();
        // An toàn lấy CODE và chuyển đổi sang String
        if (data != null) {
          return data['CODE']?.toString();
        }
      }
      return null; // Trả về null nếu tài liệu không tồn tại hoặc không có dữ liệu
    } catch (e) {
      print('Error fetching admin CODE: $e');
      return null;
    }
  }

  void _toggleSearch(bool isSearching) {
    setState(() => _isSearching = isSearching);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý người dùng"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _toggleSearch(true),
          ),
        ],
      ),
      body: Stack(
        children: [
          FutureBuilder<String?>(
            future: _adminCodeFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: LottieLoadingIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
                return const Center(child: Text("Không thể tải dữ liệu người dùng."));
              }

              final adminCode = snapshot.data!;
              
              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('Users')
                    .where('CODE', isEqualTo: adminCode)
                    .where('role', isNotEqualTo: '1') 
                    .snapshots(),
                builder: (context, streamSnapshot) {
                  if (streamSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: LottieLoadingIndicator());
                  }
                  if (!streamSnapshot.hasData || streamSnapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("Không tìm thấy người dùng nào."));
                  }
                  final users = streamSnapshot.data!.docs;
                  return ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index].data() as Map<String, dynamic>;
                      return ItemUserManagement(
                        role: user['role'] ?? '',
                        email: user['email'] ?? '',
                        CCCD: user['CCCD'] ?? '',
                        address: user['Address'] ?? '',
                        name: user['username'] ?? '',
                        phone: user['Phone'] ?? '',
                        sex: user['Sex'] ?? '',
                        CODE: user['CODE'] ?? '',
                      );
                    },
                  );
                },
              );
            },
          ),
          if (_isSearching)
            _SearchOverlay(
              onStopSearching: () => _toggleSearch(false),
            ),
        ],
      ),
    );
  }
}

class _SearchOverlay extends StatefulWidget {
  final VoidCallback onStopSearching;
  const _SearchOverlay({required this.onStopSearching});

  @override
  State<_SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends State<_SearchOverlay> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoading = false;
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _searchUsers(String emailQuery) async {
    if (emailQuery.isEmpty) {
      if (mounted) setState(() => _searchResults.clear());
      return;
    }
    if (mounted) setState(() => _isLoading = true);
    try {
      final userDoc = await FirebaseFirestore.instance.collection('Users').doc(emailQuery).get();
      if (userDoc.exists) {
        final userData = userDoc.data()!;
        if (mounted) setState(() => _searchResults = [userData]);
      } else {
        if (mounted) setState(() => _searchResults.clear());
      }
    } catch (e) {
      print(e);
      if (mounted) setState(() => _searchResults.clear());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchUsers(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30.0)),
                  child: Row(
                    children: [
                      IconButton(icon: const Icon(Icons.close), onPressed: widget.onStopSearching),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          decoration: const InputDecoration.collapsed(hintText: "Nhập chính xác email người dùng..."),
                          keyboardType: TextInputType.emailAddress,
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0),
                        child: _isLoading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3)) : const Icon(Icons.search, size: 28),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20.0),
                Expanded(
                  child: _buildSearchResults(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_searchController.text.isEmpty) {
        return const Center(child: Text("Bắt đầu tìm kiếm bằng cách nhập email.", style: TextStyle(color: Colors.white70)));
    }
    if (_isLoading) {
      return const SizedBox.shrink();
    }
    if (_searchResults.isEmpty) {
      return const Center(child: Text("Không tìm thấy người dùng này", style: TextStyle(color: Colors.white, fontSize: 18)));
    }
    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final user = _searchResults[index];
        return ItemUserManagement(
            role: user['role'] ?? '',
            email: user['email'] ?? '',
            CCCD: user['CCCD'] ?? '',
            address: user['Address'] ?? '',
            name: user['username'] ?? '',
            phone: user['Phone'] ?? '',
            sex: user['Sex'] ?? '',
            CODE: user['CODE'] ?? '',
        );
      },
    );
  }
}
