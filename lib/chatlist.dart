
// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:firebase_core/firebase_core.dart';
// // import '../shared_preferences.dart';
// // import 'singlechatscreen.dart';

// // class AdminChatList extends StatefulWidget {
// //   const AdminChatList({super.key});

// //   @override
// //   State<AdminChatList> createState() => _AdminChatListState();
// // }

// // class _AdminChatListState extends State<AdminChatList> {
// //   final FirebaseFirestore _firestore =
// //       FirebaseFirestore.instanceFor(
// //         app: Firebase.app(),
// //         databaseId: 'ironingboy',
// //       );

// //   String? _adminEmail;
// //   bool _loading = true;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadAdmin();
// //   }

// //   Future<void> _loadAdmin() async {
// //     _adminEmail = await SharedPrefService.getEmail();
// //     setState(() => _loading = false);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (_loading) {
// //       return const Scaffold(
// //         body: Center(child: CircularProgressIndicator()),
// //       );
// //     }

// //     return DefaultTabController(
// //       length: 2,
// //       child: Scaffold(
// //         appBar: AppBar(
// //           title: const Text(
// //             "Customer Chats",
// //             style: TextStyle(fontWeight: FontWeight.bold),
// //           ),
// //           bottom: const TabBar(
// //             tabs: [
// //               Tab(text: "Unassigned"),
// //               Tab(text: "My Chats"),
// //             ],
// //           ),
// //         ),
// //         body: TabBarView(
// //           children: [
// //             // ================= UNASSIGNED =================
// //             _buildUnassignedChats(),

// //             // ================= MY CHATS =================
// //             _buildMyChats(),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // =====================================================
// //   // UNASSIGNED CHATS
// //   // =====================================================
// //   Widget _buildUnassignedChats() {
// //     return StreamBuilder<QuerySnapshot>(
// //       stream: _firestore.collection('conversations').snapshots(),
// //       builder: (context, snapshot) {
// //         if (!snapshot.hasData) {
// //           return const Center(child: CircularProgressIndicator());
// //         }

// //         final docs = snapshot.data!.docs;

// //         final chats = docs.where((d) {
// //           final data = d.data() as Map<String, dynamic>? ?? {};
// //           final adminId = (data['admin_id'] ?? '').toString();
// //           return adminId.isEmpty;
// //         }).toList();

// //         if (chats.isEmpty) {
// //           return const Center(child: Text("🎉 No unassigned chats"));
// //         }

// //         return _buildList(chats);
// //       },
// //     );
// //   }

// //   // =====================================================
// //   // MY CHATS (HANDLED BY ME)
// //   // =====================================================
// //   Widget _buildMyChats() {
// //     return StreamBuilder<QuerySnapshot>(
// //       stream: _firestore.collection('conversations').snapshots(),
// //       builder: (context, snapshot) {
// //         if (!snapshot.hasData) {
// //           return const Center(child: CircularProgressIndicator());
// //         }

// //         final docs = snapshot.data!.docs;

// //         final chats = docs.where((d) {
// //           final data = d.data() as Map<String, dynamic>? ?? {};
// //           final adminId = (data['admin_id'] ?? '').toString();
// //           return adminId == _adminEmail;
// //         }).toList();

// //         if (chats.isEmpty) {
// //           return const Center(
// //             child: Text("💬 No chats handled by you"),
// //           );
// //         }

// //         return _buildList(chats);
// //       },
// //     );
// //   }

// //   // =====================================================
// //   // COMMON LIST UI
// //   // =====================================================
// //   Widget _buildList(List<QueryDocumentSnapshot> chats) {
// //     return ListView.builder(
// //       itemCount: chats.length,
// //       itemBuilder: (context, index) {
// //         final chat = chats[index];
// //         final data = chat.data() as Map<String, dynamic>? ?? {};

// //         final customerName = data['customer_name'] ?? 'Unknown';
// //         final lastMessage = data['last_message'] ?? '';

// //         final lockedBy = (data['locked_by'] ?? '').toString();
// //         final lockedByOther =
// //             lockedBy.isNotEmpty && lockedBy != _adminEmail;

// //         return ListTile(
// //           leading: Icon(
// //             lockedByOther ? Icons.lock : Icons.chat_bubble_outline,
// //             color: lockedByOther ? Colors.red : Colors.indigo,
// //           ),
// //           title: Text(customerName),
// //           subtitle: Text(
// //             lastMessage.isEmpty ? 'No messages yet' : lastMessage,
// //             maxLines: 1,
// //             overflow: TextOverflow.ellipsis,
// //           ),
// //           trailing: lockedByOther
// //               ? const Icon(Icons.lock, color: Colors.red)
// //               : const Icon(Icons.chat),
// //           onTap: lockedByOther
// //               ? null
// //               : () => _openChat(chat.id, customerName),
// //         );
// //       },
// //     );
// //   }

// //   // =====================================================
// //   // OPEN CHAT WITH LOCK CHECK
// //   // =====================================================
// //   Future<void> _openChat(String chatId, String customerName) async {
// //     final ref = _firestore.collection('conversations').doc(chatId);

// //     try {
// //       await _firestore.runTransaction((t) async {
// //         final snap = await t.get(ref);
// //         if (!snap.exists) throw Exception("NOT_FOUND");

// //         final data = snap.data() as Map<String, dynamic>;
// //         final lockedBy = (data['locked_by'] ?? '').toString();

// //         if (lockedBy.isNotEmpty && lockedBy != _adminEmail) {
// //           throw Exception("LOCKED_BY:$lockedBy");
// //         }

// //         t.update(ref, {
// //           'locked_by': _adminEmail,
// //           'locked_at': FieldValue.serverTimestamp(),
// //         });
// //       });

// //       if (!mounted) return;

// //       Navigator.push(
// //         context,
// //         MaterialPageRoute(
// //           builder: (_) => AdminChatScreen(
// //             conversationId: chatId,
// //             customerName: customerName,
// //           ),
// //         ),
// //       );
// //     } catch (e) {
// //       final msg = e.toString();
// //       if (msg.contains("LOCKED_BY:")) {
// //         final owner = msg.split("LOCKED_BY:").last;
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text("Chat locked by $owner")),
// //         );
// //       } else {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text("Unable to open chat")),
// //         );
// //       }
// //     }
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_core/firebase_core.dart';
// import '../shared_preferences.dart';
// import 'singlechatscreen.dart';

// class AdminChatList extends StatefulWidget {
//   const AdminChatList({super.key});

//   @override
//   State<AdminChatList> createState() => _AdminChatListState();
// }

// class _AdminChatListState extends State<AdminChatList> {
//   final FirebaseFirestore _firestore =
//       FirebaseFirestore.instanceFor(
//         app: Firebase.app(),
//         databaseId: 'ironingboy',
//       );

//   String? _adminEmail;
//   bool _loading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadAdmin();
//   }

//   Future<void> _loadAdmin() async {
//     _adminEmail = await SharedPrefService.getEmail();
//     setState(() => _loading = false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return const Scaffold(
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }

//     return DefaultTabController(
//       length: 2,
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text(
//             "Customer Chats",
//             style: TextStyle(fontWeight: FontWeight.bold),
//           ),
//           bottom: const TabBar(
//             tabs: [
//               Tab(text: "Unassigned"),
//               Tab(text: "My Chats"),
//             ],
//           ),
//         ),
//         body: TabBarView(
//           children: [
//             _buildUnassignedChats(),
//             _buildMyChats(),
//           ],
//         ),
//       ),
//     );
//   }

//   // ================= UNASSIGNED =================
//   Widget _buildUnassignedChats() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('conversations').snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

//         final chats = snapshot.data!.docs.where((d) {
//           final data = d.data() as Map<String, dynamic>;
//           return (data['admin_id'] ?? '').toString().isEmpty;
//         }).toList();

//         if (chats.isEmpty) {
//           return const Center(child: Text("🎉 No unassigned chats"));
//         }

//         return _buildList(chats);
//       },
//     );
//   }

//   // ================= MY CHATS =================
//   Widget _buildMyChats() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('conversations').snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

//         final chats = snapshot.data!.docs.where((d) {
//           final data = d.data() as Map<String, dynamic>;
//           return (data['admin_id'] ?? '').toString() == _adminEmail;
//         }).toList();

//         if (chats.isEmpty) {
//           return const Center(child: Text("💬 No chats handled by you"));
//         }

//         return _buildList(chats);
//       },
//     );
//   }

//   // ================= COMMON LIST =================
//   Widget _buildList(List<QueryDocumentSnapshot> chats) {
//     return ListView.builder(
//       itemCount: chats.length,
//       itemBuilder: (context, index) {
//         final chat = chats[index];
//         final data = chat.data() as Map<String, dynamic>? ?? {};

//         final customerName = data['customer_name'] ?? 'Unknown';
//         final lastMessage = data['last_message'] ?? '';
//         final lockedBy = (data['locked_by'] ?? '').toString();
//         final lockedByOther = lockedBy.isNotEmpty && lockedBy != _adminEmail;

//         return StreamBuilder<QuerySnapshot>(
//           stream: _firestore
//               .collection('conversations')
//               .doc(chat.id)
//               .collection('messages')
//               .where('seen', isEqualTo: false)
//               .where('sender_type', isNotEqualTo: 'admin')
//               .limit(1)
//               .snapshots(),
//           builder: (context, msgSnap) {
//             final hasUnread = msgSnap.hasData && msgSnap.data!.docs.isNotEmpty;

//             return ListTile(
//               leading: Icon(
//                 lockedByOther ? Icons.lock : Icons.chat_bubble_outline,
//                 color: lockedByOther ? Colors.red : Colors.indigo,
//               ),
//               title: Text(
//                 customerName,
//                 style: TextStyle(
//                   fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
//                   color: hasUnread ? Colors.black : Colors.grey[800],
//                 ),
//               ),
//               subtitle: Text(
//                 lastMessage.isEmpty ? 'No messages yet' : lastMessage,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(
//                   fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
//                   color: hasUnread ? Colors.black : Colors.grey,
//                 ),
//               ),
//               trailing: hasUnread
//                   ? const CircleAvatar(
//                       radius: 5,
//                       backgroundColor: Colors.black,
//                     )
//                   : lockedByOther
//                       ? const Icon(Icons.lock, color: Colors.red)
//                       : const Icon(Icons.chat),
//               onTap: lockedByOther
//                   ? null
//                   : () => _openChat(chat.id, customerName),
//             );
//           },
//         );
//       },
//     );
//   }

//   // ================= OPEN CHAT =================
//   Future<void> _openChat(String chatId, String customerName) async {
//     final ref = _firestore.collection('conversations').doc(chatId);

//     try {
//       await _firestore.runTransaction((t) async {
//         final snap = await t.get(ref);
//         final data = snap.data() as Map<String, dynamic>;
//         final lockedBy = (data['locked_by'] ?? '').toString();

//         if (lockedBy.isNotEmpty && lockedBy != _adminEmail) {
//           throw Exception("LOCKED_BY:$lockedBy");
//         }

//         t.update(ref, {
//           'locked_by': _adminEmail,
//           'locked_at': FieldValue.serverTimestamp(),
//         });
//       });

//       if (!mounted) return;

//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => AdminChatScreen(
//             conversationId: chatId,
//             customerName: customerName,
//           ),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Unable to open chat")),
//       );
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../shared_preferences.dart';
import 'singlechatscreen.dart';

class AdminChatList extends StatefulWidget {
  const AdminChatList({super.key});

  @override
  State<AdminChatList> createState() => _AdminChatListState();
}

class _AdminChatListState extends State<AdminChatList> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: 'ironingboy',
      );

  String? _adminEmail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAdmin();
  }

  Future<void> _loadAdmin() async {
    _adminEmail = await SharedPrefService.getEmail();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("Customer Chats"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Unassigned"),
              Tab(text: "My Chats"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(unassigned: true),
            _buildList(unassigned: false),
          ],
        ),
      ),
    );
  }

  Widget _buildList({required bool unassigned}) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('conversations')
          .orderBy('updated_at', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final chats = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final adminId = (data['admin_id'] ?? '').toString();

          return unassigned
              ? adminId.isEmpty
              : adminId == _adminEmail;
        }).toList();

        if (chats.isEmpty) {
          return const Center(child: Text("No chats"));
        }

        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final doc = chats[index];
            final data = doc.data() as Map<String, dynamic>;

            final unread = (data['unread_for_admin'] ?? 0) as int;
            final customer = data['customer_name'] ?? 'Unknown';
            final last = data['last_message'] ?? '';
            final lockedBy = (data['locked_by'] ?? '').toString();
            final lockedByOther =
                lockedBy.isNotEmpty && lockedBy != _adminEmail;

            return ListTile(
              leading: lockedByOther
                  ? const Icon(Icons.lock, color: Colors.red)
                  : const Icon(Icons.chat_bubble_outline),
              title: Text(
                customer,
                style: TextStyle(
                  fontWeight:
                      unread > 0 ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              subtitle: Text(
                last,
                style: TextStyle(
                  fontWeight:
                      unread > 0 ? FontWeight.bold : FontWeight.normal,
                  color: unread > 0 ? Colors.black : Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: unread > 0
                  ? const CircleAvatar(
                      radius: 5,
                      backgroundColor: Colors.black,
                    )
                  : const Icon(Icons.chat),
              onTap: lockedByOther
                  ? null
                  : () => _openChat(doc.id, customer),
            );
          },
        );
      },
    );
  }

  Future<void> _openChat(String chatId, String name) async {
    final ref = _firestore.collection('conversations').doc(chatId);

    try {
      await _firestore.runTransaction((t) async {
        final snap = await t.get(ref);
        if (!snap.exists) throw Exception();

        final lockedBy = (snap['locked_by'] ?? '').toString();
        if (lockedBy.isNotEmpty && lockedBy != _adminEmail) {
          throw Exception('LOCKED');
        }

        t.update(ref, {
          'locked_by': _adminEmail,
          'locked_at': FieldValue.serverTimestamp(),
        });
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdminChatScreen(
            conversationId: chatId,
            customerName: name,
          ),
        ),
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Chat locked by another admin")),
      );
    }
  }
}


