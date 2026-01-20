import 'package:IBadmin/admin_lm_chat_list.dart';
import 'package:IBadmin/shared_preferences.dart';
import 'package:flutter/material.dart';

class AdminLmChatWrapper extends StatefulWidget {
  const AdminLmChatWrapper({super.key});

  @override
  State<AdminLmChatWrapper> createState() => _AdminLmChatWrapperState();
}

class _AdminLmChatWrapperState extends State<AdminLmChatWrapper> {
  String? adminId;
  String? adminName;
  String ? email;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAdmin();
  }

  Future<void> _loadAdmin() async {
    final id = await SharedPrefService.getEmail();
    final name = await SharedPrefService.getName();
    final userId = await SharedPrefService.getUserId(); 
    if (!mounted) return;

    setState(() {
      adminId = userId;
      email = id;
      adminName = name ?? "Admin";
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (adminId == null) {
      return const Center(child: Text("Admin not logged in"));
    }

    return AdminChatList(
      adminId: adminId!,
      adminName: adminName!,
    );
  }
}
