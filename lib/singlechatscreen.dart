
import 'package:IBadmin/bussiness/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../shared_preferences.dart';

class AdminChatScreen extends StatefulWidget {
  final String conversationId;
  final String customerName;

  const AdminChatScreen({
    super.key,
    required this.conversationId,
    required this.customerName,
  });

  @override
  State<AdminChatScreen> createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<AdminChatScreen> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: 'ironingboy',
      );

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _adminEmail;
  bool _loading = true;
  String? admin_id;
  String? admin_name;
  /// 🔒 lock owner
  String? _lockedBy;

  @override
  void initState() {
    super.initState();
    _init();
  }
Future<void> _markRead() async {
  await _firestore
      .collection('conversations')
      .doc(widget.conversationId)
      .update({
    'unread_for_admin': 0,
  });
}

  // ================= INIT =================

  Future<void> _init() async {
    _adminEmail = await SharedPrefService.getEmail();

    await _acquireLock();
    await _markRead();
    await _loadLockState();

    setState(() => _loading = false);
  }

  // ================= LOCK =================

  /// Acquire lock when opening chat
  Future<void> _acquireLock() async {
    final ref =
        _firestore.collection('conversations').doc(widget.conversationId);

    try {
      await _firestore.runTransaction((t) async {
        final snap = await t.get(ref);
        if (!snap.exists) throw Exception('NOT_FOUND');

        final data = snap.data() as Map<String, dynamic>;
        final lockedBy = (data['locked_by'] ?? '').toString();

        if (lockedBy.isNotEmpty && lockedBy != _adminEmail) {
          throw Exception('LOCKED_BY:$lockedBy');
        }

        t.update(ref, {
          'admin_id': await SharedPrefService.getUserId(),
          'admin_name': await SharedPrefService.getName(),
          'locked_by': _adminEmail,
          'locked_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('LOCKED_BY:')) {
        final owner = msg.split('LOCKED_BY:').last;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Chat locked by $owner')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open chat')),
        );
      }
      Navigator.pop(context);
    }
  }

  /// 🔓 Release lock ONLY via tooltip
  Future<void> _releaseLock() async {
    await _firestore
        .collection('conversations')
        .doc(widget.conversationId)
        .update({
          'admin_id':null,
          'admin_name':null,
      'locked_by': null,
      'locked_at': null,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  // ================= LOAD =================

  Future<void> _loadLockState() async {
    final snap = await _firestore
        .collection('conversations')
        .doc(widget.conversationId)
        .get();

    if (!snap.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conversation not found')),
      );
      Navigator.pop(context);
      return;
    }

    final data = snap.data()!;
    _lockedBy = (data['locked_by'] ?? '').toString();
  }

  // ================= SEND =================

  Future<void> _sendMessage() async {
    if (_lockedBy != _adminEmail) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chat locked by another admin')),
      );
      return;
    }

    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();
final adminId = await SharedPrefService.getUserId();
final adminName = await SharedPrefService.getName();

await _firestore
    .collection('conversations')
    .doc(widget.conversationId)
    .update({
  'admin_id': adminId,
  'admin_name': adminName,
  'status': 'assigned',
  'updated_at': FieldValue.serverTimestamp(),
});

    await _firestore
        .collection('conversations')
        .doc(widget.conversationId)
        .collection('messages')
        .add({
      'sender_email': _adminEmail,
      'sender_type': 'admin',
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'seen': false,
    });
// 🔔 SEND NOTIFICATION TO CUSTOMER
final convoSnap = await _firestore
    .collection('conversations')
    .doc(widget.conversationId)
    .get();

final customerId = convoSnap.data()?['customer_id'];

if (customerId != null) {
  final customerToken =
      await NotificationService.getCustomerFcmToken(customerId);

  if (customerToken != null) {
    await NotificationService.sendNotificationToUser(
      targetToken: customerToken,
      title: "New message from Support",
      body: text,
      data: {
        "type": "admin_to_customer_chat",
        "conversationId": widget.conversationId,
      },
    );
  }
}

    await _firestore
        .collection('conversations')
        .doc(widget.conversationId)
        .update({
      'last_message': text,
      'updated_at': FieldValue.serverTimestamp(),
    });

    await Future.delayed(const Duration(milliseconds: 100));
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(
        _scrollController.position.maxScrollExtent,
      );
    }
  }

  // ================= UI =================

  String _formatTime(Timestamp? ts) {
    if (ts == null) return '';
    return DateFormat('hh:mm a').format(ts.toDate());
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isLockedByMe = _lockedBy == _adminEmail;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: Text(widget.customerName),
        actions: [
          // 🔓 Release lock (ONLY manual)
          if (isLockedByMe)
            IconButton(
              icon: const Icon(Icons.lock_open),
              tooltip: 'Release chat lock',
              onPressed: () async {
                await _releaseLock();
                if (mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // ================= MESSAGES =================
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('conversations')
                  .doc(widget.conversationId)
                  .collection('messages')
                  .orderBy('timestamp')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                if (messages.isEmpty) {
                  return const Center(child: Text('No messages yet'));
                }

                return ListView.builder(
                  controller: _scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isAdmin =
                        (msg['sender_type'] ?? '') == 'admin';

                    return Align(
                      alignment: isAdmin
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            vertical: 6, horizontal: 8),
                        padding: const EdgeInsets.all(10),
                        constraints: BoxConstraints(
                          maxWidth:
                              MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: isAdmin
                              ? Colors.blue.shade100
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              msg['text'] ?? '',
                              style:
                                  const TextStyle(fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatTime(msg['timestamp']),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // ================= INPUT =================
          if (isLockedByMe)
            SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Type your message…',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send,
                        color: Colors.indigo),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey.shade200,
              width: double.infinity,
              child: Center(
                child: Text('Locked by $_lockedBy'),
              ),
            ),
        ],
      ),
    );
  }
}
