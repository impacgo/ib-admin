// mainScreen.dart
import 'package:IBadmin/admin_lm_chat_wrapper.dart';
import 'package:IBadmin/chatlist.dart';
import 'package:IBadmin/logout.dart';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'masters_screen.dart';
import 'report_screen.dart';
import 'order_screen.dart';
import 'user_screen.dart';
import 'settings_screen.dart';
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool _isDrawerOpen = false;

  static final List<Widget> _widgetOptions = <Widget>[
    const DashboardScreen(),
    const MastersScreen(),
  ManagerReportScreen(),
    const OrdersScreen(),
    const UsersScreen(),
    const AdminChatList(),
    const AdminLmChatWrapper(),
    const SettingsScreen(),
    const LogoutDialog(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _isDrawerOpen = false;
    });
  }

  void _toggleDrawer() {
    setState(() {
      _isDrawerOpen = !_isDrawerOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // 🔥 MODERATE CAPSULE APPBAR
                Container(
                  height: 75,
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18), // Capsule Shape
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Menu Icon
                      IconButton(
                        icon: const Icon(Icons.menu, size: 26, color: Colors.black87),
                        onPressed: _toggleDrawer,
                      ),

                      const SizedBox(width: 10),

                      // App Name
                      const Expanded(
                        child: Text(
                          "IB ADMIN",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // Notifications
                      IconButton(
                        icon: const Icon(Icons.notifications_none,
                            size: 24, color: Colors.black87),
                        onPressed: () {},
                      ),

                      const SizedBox(width: 6),

                      // Profile Avatar
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.grey.shade300,
                        child: const Icon(Icons.person, size: 18, color: Colors.white),
                      ),
                    ],
                  ),
                ),

                // MAIN SCREEN CONTENT
                Expanded(
                  child: _widgetOptions[_selectedIndex],
                ),
              ],
            ),

            // 🔥 SIDE DRAWER (UNCHANGED FUNCTION)
            if (_isDrawerOpen)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 260,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E293B),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 12,
                        offset: Offset(2, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 85,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey, width: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'Laundry Admin',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.white),
                              onPressed: _toggleDrawer,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          children: [
                            _buildDrawerItem(Icons.dashboard, 'Dashboard', 0),
                            const SizedBox(height: 8),
                            _buildDrawerItem(Icons.apps, 'Masters', 1),
                            const SizedBox(height: 8),
                            _buildDrawerItem(Icons.analytics, 'Reports', 2),
                            const SizedBox(height: 8),
                            _buildDrawerItem(Icons.shopping_bag, 'Orders', 3),
                            const SizedBox(height: 8),
                            _buildDrawerItem(Icons.people, 'Users', 4),
                            const SizedBox(height: 8),
                            _buildDrawerItem(Icons.settings, 'chat', 5),
                            const SizedBox(height: 8),
                             _buildDrawerItem(Icons.settings, 'LMchat', 6),
                            const SizedBox(height: 8),
                            _buildDrawerItem(Icons.settings, 'Settings', 7),
                            const SizedBox(height: 8),
                            _buildDrawerItem(Icons.settings, 'Log out', 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 🔵 Drawer List Item
  Widget _buildDrawerItem(IconData icon, String title, int index) {
    final isSelected = _selectedIndex == index;

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? Colors.white : Colors.grey[400],
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[400],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () => _onItemTapped(index),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minLeadingWidth: 0,
      ),
    );
  }
}
