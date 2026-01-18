import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Sign in with Google and add user data to Firestore
  Future<UserCredential?> signInWithGoogle({String? referralCode}) async {
    try {
      // 1. Bắt đầu luồng đăng nhập Google
      final GoogleSignInAccount? gUser = await _googleSignIn.signIn();
      if (gUser == null) return null; // Người dùng đã hủy

      // 2. Lấy thông tin xác thực
      final GoogleSignInAuthentication gAuth = await gUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );

      // 3. Đăng nhập vào Firebase
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        // Tối ưu 2: Sử dụng Transaction để tạo người dùng một cách an toàn
        await _firestore.runTransaction((transaction) async {
          final userDocRef = _firestore.collection("Users").doc(user.email);
          final userDoc = await transaction.get(userDocRef);

          if (!userDoc.exists) {
            // Nếu người dùng chưa tồn tại, tạo tài liệu mới
            transaction.set(userDocRef, {
              'email': user.email,
              'username': user.displayName ?? 'Người dùng',
              'idApartmentBuilding': "", // Để trống cho người dùng mới
              'idApartmentFloor': "",
              'idApartment': "",
              'idApartmentName': 0,
              'role': "2", // Vai trò mặc định là User
              'CODE': referralCode?.isNotEmpty == true ? referralCode : 'chuanhapcode',
              'Phone': user.phoneNumber ?? "",
              'CCCD': "",
              'Address': "",
              'Sex': "1", // Giá trị mặc định
            });
          } 
          // Không cần làm gì nếu người dùng đã tồn tại
        });

        // Gửi thông báo (giữ nguyên logic cũ nhưng có thể tối ưu hơn với Cloud Functions)
        if (referralCode != null && referralCode.isNotEmpty && referralCode != "chuanhapcode") {
          await _sendNotificationToAdminForReferral(user, referralCode);
        }
      }
      
      return userCredential;

    } on FirebaseAuthException catch (e) {
      // Tối ưu 3: Rethrow lỗi để UI có thể bắt và xử lý
      print('Lỗi FirebaseAuth khi đăng nhập Google: ${e.code}');
      rethrow;
    } catch (e) {
      print('Lỗi khác khi đăng nhập Google: $e');
      rethrow;
    }
  }

  // Tối ưu 1: Logic tìm admin này nên được tối ưu ở backend
  // Tạm thời giữ nguyên nhưng đánh dấu để cải thiện sau
  Future<void> _sendNotificationToAdminForReferral(User user, String referralCode) async {
    try {
      // Tìm admin sở hữu mã giới thiệu
      final querySnapshot = await _firestore
          .collection('Users')
          .where('role', isEqualTo: '1')
          .get();

      for (var adminDoc in querySnapshot.docs) {
        final codeSnapshot = await adminDoc.reference
            .collection('CODE')
            .where('ApartmentBuildingCode', isEqualTo: referralCode)
            .limit(1) // Thêm limit(1) để tối ưu
            .get();

        if (codeSnapshot.docs.isNotEmpty) {
          // Tìm thấy admin, gửi thông báo và thoát vòng lặp
          await adminDoc.reference.collection('Notifications').add({
            'Title': 'Người dùng mới đã đăng ký qua Google',
            'Content': 'Người dùng ${user.displayName ?? user.email} đã sử dụng mã giới thiệu của bạn.',
            'UserEmail': user.email,
            'Status': false,
            'Timestamp': FieldValue.serverTimestamp(),
            'Type': 'new_member_google',
          });
          break; // Thoát sau khi tìm thấy admin đầu tiên
        }
      }
    } catch (e) {
      print('Lỗi khi gửi thông báo cho admin: $e');
    }
  }
}
