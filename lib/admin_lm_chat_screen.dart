
import 'dart:io';
import 'package:IBadmin/bussiness/notification_service.dart';
import 'package:IBadmin/firestoreservice.dart';
import 'package:IBadmin/vedioplayerscreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AdminChatScreen extends StatefulWidget {
  final String lmId;
  final String adminId;
  final String adminName;

  const AdminChatScreen({
    super.key,
    required this.lmId,
    required this.adminId,
    required this.adminName,
  });

  @override
  State<AdminChatScreen> createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<AdminChatScreen> {
  // ---------------- Controllers ----------------
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // ---------------- Upload ----------------
  UploadTask? _uploadTask;
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  static const int _pageSize = 50;

  // ---------------- Firestore ----------------
  CollectionReference get _messagesRef =>
      FirestoreService.db
          .collection('lm_chats')
          .doc(widget.lmId)
          .collection('messages');

  // ---------------- Dispose ----------------
  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _uploadTask?.cancel();
    super.dispose();
  }

  // ---------------- Pick & Send Media ----------------
  Future<void> _pickAndSendMedia(ImageSource source, bool isVideo) async {
    final picker = ImagePicker();
    final picked = isVideo
        ? await picker.pickVideo(source: source)
        : await picker.pickImage(source: source, imageQuality: 80);

    if (picked == null) return;

    final file = File(picked.path);
    final fileName = DateTime.now().millisecondsSinceEpoch.toString();

    final ref =
        FirebaseStorage.instance.ref('lm_chats/${widget.lmId}/$fileName');

    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
    });

    _uploadTask = ref.putFile(file);

    _uploadTask!.snapshotEvents.listen((event) {
      if (!mounted) return;
      setState(() {
        _uploadProgress =
            event.bytesTransferred / event.totalBytes;
      });
    });

    await _uploadTask;
    final url = await ref.getDownloadURL();

    await _messagesRef.add({
      'type': isVideo ? 'video' : 'image',
      'mediaUrl': url,
      'senderId': widget.adminId,
      'senderName': widget.adminName,
      'senderRole': 'ADMIN',
      'createdAt': FieldValue.serverTimestamp(),
    });
    // 🔔 SEND NOTIFICATION FOR MEDIA
final lmToken =
    await NotificationService.getLmFcmToken(widget.lmId);

if (lmToken != null) {
  await NotificationService.sendNotificationToUser(
    targetToken: lmToken,
    title: "New message from Admin",
    body: isVideo ? "📹 Video" : "🖼 Image",
    data: {
      "type": "admin_to_lm_chat",
      "lmId": widget.lmId,
    },
  );
}


    await FirestoreService.db
        .collection('lm_chats')
        .doc(widget.lmId)
        .update({
      'lastMessage': isVideo ? '📹 Video' : '🖼 Image',
      'lastMessageAt': FieldValue.serverTimestamp(),
    });

    if (mounted) {
      setState(() {
        _isUploading = false;
        _uploadTask = null;
      });
    }

    _scrollToBottom();
  }

  // ---------------- Send Text ----------------
  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();

    await _messagesRef.add({
      'text': text,
      'senderId': widget.adminId,
      'senderName': widget.adminName,
      'senderRole': 'ADMIN',
      'createdAt': FieldValue.serverTimestamp(),
    });
    final lmToken =
    await NotificationService.getLmFcmToken(widget.lmId);

if (lmToken != null) {
  await NotificationService.sendNotificationToUser(
    targetToken: lmToken,
    title: "New message from Admin",
    body: text,
    data: {
      "type": "admin_to_lm_chat",
      "lmId": widget.lmId,
    },
  );
}

    await FirestoreService.db
        .collection('lm_chats')
        .doc(widget.lmId)
        .update({
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
    });

    _scrollToBottom();
  }

  // ---------------- Scroll ----------------
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ---------------- Message UI ----------------
  Widget _buildMessageContent(
      DocumentSnapshot msg, bool isAdmin, double maxWidth) {
    final data = msg.data() as Map<String, dynamic>;
    final type = data['type'] ?? 'text';

    if (type == 'image') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          data['mediaUrl'],
          width: maxWidth,
          fit: BoxFit.cover,
          cacheWidth: 600,
        ),
      );
    }

    if (type == 'video') {
      return GestureDetector(
        onTap: () {
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  VideoPlayerScreen(videoUrl: data['mediaUrl']),
            ),
          );
        },
        child: Container(
          width: maxWidth,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: const [
              Icon(Icons.play_circle_fill,
                  size: 48, color: Colors.white),
              SizedBox(height: 6),
              Text(
                "Tap to play video",
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    return Text(
      data['text'] ?? '',
      style: TextStyle(
        color: isAdmin ? Colors.white : Colors.black,
        fontSize: 15,
      ),
    );
  }

  // ---------------- Build ----------------
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width >= 600;
    final maxBubbleWidth =
        isTablet ? size.width * 0.55 : size.width * 0.75;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        backgroundColor: const Color.fromARGB(255, 4, 158, 228),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _messagesRef
                  .orderBy('createdAt', descending: true)
                  .limit(_pageSize)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: true,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isAdmin =
                        msg['senderRole'] == 'ADMIN';
                    final senderName =
                        msg['senderName'] ?? 'Unknown';

                    return Align(
                      alignment: isAdmin
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: isAdmin
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          if (!isAdmin)
                            Padding(
                              padding: const EdgeInsets.only(
                                  left: 6, bottom: 2),
                              child: Text(
                                senderName,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                                maxWidth: maxBubbleWidth),
                            child: Container(
                              margin:
                                  const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isAdmin
                                    ? Colors.orange
                                    : Colors.grey.shade200,
                                borderRadius:
                                    BorderRadius.circular(14),
                              ),
                              child: _buildMessageContent(
                                  msg, isAdmin, maxBubbleWidth),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          if (_isUploading)
            LinearProgressIndicator(
              value: _uploadProgress,
              minHeight: 4,
            ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.image),
                    onPressed: _isUploading
                        ? null
                        : () => _pickAndSendMedia(
                            ImageSource.gallery, false),
                  ),
                  IconButton(
                    icon: const Icon(Icons.videocam),
                    onPressed: _isUploading
                        ? null
                        : () => _pickAndSendMedia(
                            ImageSource.gallery, true),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Message…",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send,
                        color: Colors.orange),
                    onPressed: _isUploading ? null : _sendMessage,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
