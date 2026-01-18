import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/components/text_post.dart';
import 'package:quanlychungcu/User/page/drawer/message/item_message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyMessage extends StatefulWidget {
  const MyMessage({super.key});

  @override
  State<MyMessage> createState() => _MyMessageState();
}

class _MyMessageState extends State<MyMessage> {
  // Tối ưu 1: Sử dụng FutureBuilder để lấy dữ liệu ban đầu
  late final Future<Map<String, String>> _userDataFuture;

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData();
  }

  Future<Map<String, String>> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      throw Exception('Không tìm thấy người dùng.');
    }
    try {
      final userDoc = await FirebaseFirestore.instance.collection('Users').doc(user.email).get();
      final code = userDoc.data()?['CODE'] as String?;
      if (code == null || code.isEmpty) {
        throw Exception('Tài khoản của bạn chưa được liên kết với tòa nhà nào.');
      }
      return {'email': user.email!, 'code': code};
    } catch (e) {
      throw Exception('Lỗi khi lấy dữ liệu: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text("Kênh Chat Tòa Nhà"),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<Map<String, String>>(
        future: _userDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LottieLoadingIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(snapshot.error?.toString() ?? "Đã có lỗi xảy ra.", textAlign: TextAlign.center),
              ),
            );
          }

          final userData = snapshot.data!;
          final email = userData['email']!;
          final code = userData['code']!;

          return Column(
            children: [
              Expanded(
                child: _MessageList(code: code, currentUserEmail: email),
              ),
              _MessageComposer(code: code, currentUserEmail: email),
            ],
          );
        },
      ),
    );
  }
}

// --- TÁCH WIDGET ĐỂ DỄ QUẢN LÝ ---

class _MessageList extends StatelessWidget {
  final String code;
  final String currentUserEmail;
  const _MessageList({required this.code, required this.currentUserEmail});

  @override
  Widget build(BuildContext context) {
    final scrollController = ScrollController();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Message').doc(code)
          .collection('Post').orderBy('TimeStamp').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: LottieLoadingIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("Chưa có tin nhắn nào. Hãy là người đầu tiên!"));
        }

        // Tối ưu 2: Tự động cuộn khi có tin nhắn mới
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scrollController.hasClients) {
            scrollController.animateTo(
              scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });

        return ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final message = snapshot.data!.docs[index];
            final bool isCurrentUser = message['UserEmail'] == currentUserEmail;
            return itemPageMessage(
              content: message['Message'] ?? '',
              userEmail: message['UserEmail'] ?? '',
              timeStamp: message['TimeStamp'] ?? Timestamp.now(),
              isCurrentUser: isCurrentUser,
            );
          },
        );
      },
    );
  }
}

class _MessageComposer extends StatefulWidget {
  final String code;
  final String currentUserEmail;
  const _MessageComposer({required this.code, required this.currentUserEmail});

  @override
  State<_MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<_MessageComposer> {
  final _textController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _postMessage() async {
    final messageContent = _textController.text.trim();
    if (messageContent.isEmpty) return;

    setState(() => _isSending = true);
    FocusScope.of(context).unfocus();

    try {
      await FirebaseFirestore.instance
          .collection('Message').doc(widget.code)
          .collection('Post').add({
        'UserEmail': widget.currentUserEmail,
        'Message': messageContent,
        'TimeStamp': Timestamp.now(),
        'Likes': [],
      });
      _textController.clear();
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi khi gửi tin nhắn: $e")));
    } finally {
      if(mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.3), spreadRadius: 1, blurRadius: 5)],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: MyTextFieldPost(
                controller: _textController,
                hintText: "Nhập tin nhắn...",
                obscureText: false,
              ),
            ),
            const SizedBox(width: 12),
            _isSending
                ? const SizedBox(width: 40, height: 40, child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()))
                : FloatingActionButton(
                    onPressed: _postMessage,
                    mini: true,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: const Icon(Icons.send, color: Colors.white, size: 24),
                  ),
          ],
        ),
      ),
    );
  }
}
