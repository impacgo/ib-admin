// import 'package:IBadmin/admin_lm_chat_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:IBadmin/firestoreservice.dart';

// class AdminChatList extends StatelessWidget {
//   final String adminId;
//   final String adminName;

//   const AdminChatList({
//     super.key,
//     required this.adminId,
//     required this.adminName,
//   });

//   @override
//   Widget build(BuildContext context) {
    
//     return Scaffold(
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirestoreService.db
//             .collection('lm_chats')
//             .orderBy('lastMessageAt', descending: true)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final chats = snapshot.data!.docs;
          

//           return ListView.builder(
//             itemCount: chats.length,
//             itemBuilder: (context, index) {
//               final chat = chats[index];
//               final assigned = chat['assignedAdminId'];

//               final locked =
//                   assigned != null && assigned != adminId;

//               return ListTile(
//                 title: Text("LM: ${chat.id}"),
//                 subtitle: Text(chat['lastMessage'] ?? ''),
//                 trailing: locked
//                     ? const Icon(Icons.lock, color: Colors.red)
//                     : const Icon(Icons.chat),
//                 onTap: locked
//                     ? null
//                     : () async {
//                         await chat.reference.set({
//                           'assignedAdminId': adminId,
//                           'status': 'OPEN',
//                         }, SetOptions(merge: true));
//                            await chat.reference.update({
//           'unreadForAdmin': 0,
//         });
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => AdminChatScreen(
//                               lmId: chat.id,
//                               adminId: adminId,
//                               adminName: adminName,
//                             ),
//                           ),
//                         );
//                       },
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
import 'package:IBadmin/admin_lm_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:IBadmin/firestoreservice.dart';

class AdminChatList extends StatelessWidget {
  final String adminId;
  final String adminName;

  const AdminChatList({
    super.key,
    required this.adminId,
    required this.adminName,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("LM Chats"),
        backgroundColor: const Color.fromARGB(255, 4, 158, 228),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService.db
            .collection('lm_chats')
            .orderBy('lastMessageAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final chats = snapshot.data!.docs;

          if (chats.isEmpty) {
            return const Center(child: Text("No chats available"));
          }

          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];

              final assignedAdmin = chat['assignedAdminId'];
              final locked =
                  assignedAdmin != null && assignedAdmin != adminId;

              // 🔥 UNREAD LOGIC
              final int unread =
                  (chat.data() as Map<String, dynamic>)
                          .containsKey('unreadForAdmin')
                      ? (chat['unreadForAdmin'] ?? 0)
                      : 0;

              final bool hasUnread = unread > 0;

              return ListTile(
                leading: locked
                    ? const Icon(Icons.lock, color: Colors.red)
                    : const Icon(Icons.support_agent,
                        color: Colors.blue),

                // 🔥 BOLD TITLE WHEN UNREAD
                title: Text(
                  "LM: ${chat.id}",
                  style: TextStyle(
                    fontWeight:
                        hasUnread ? FontWeight.bold : FontWeight.normal,
                  ),
                ),

                // 🔥 BOLD + BLACK SUBTITLE WHEN UNREAD
                subtitle: Text(
                  chat['lastMessage'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight:
                        hasUnread ? FontWeight.bold : FontWeight.normal,
                    color: hasUnread ? Colors.black : Colors.grey,
                  ),
                ),

                // 🔥 INSTAGRAM-STYLE DOT
                trailing: hasUnread
                    ? const Icon(
                        Icons.circle,
                        size: 10,
                        color: Colors.black,
                      )
                    : locked
                        ? const Icon(Icons.lock, color: Colors.red)
                        : const Icon(Icons.chat, color: Colors.grey),

                onTap: locked
                    ? null
                    : () async {
                        // 🔒 ASSIGN LOCK (UNCHANGED)
                        await chat.reference.set({
                          'assignedAdminId': adminId,
                          'status': 'OPEN',
                        }, SetOptions(merge: true));

                        // 🔥 RESET UNREAD COUNT
                        await chat.reference.update({
                          'unreadForAdmin': 0,
                        });

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AdminChatScreen(
                              lmId: chat.id,
                              adminId: adminId,
                              adminName: adminName,
                            ),
                          ),
                        );
                      },
              );
            },
          );
        },
      ),
    );
  }
}
