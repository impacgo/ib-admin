import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'user_details_screen.dart';
import 'new_user_screen.dart';
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> filteredUsers = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  bool _isError = false;
  final String baseUrl = base.baseUrl;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }
  
  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _isError = false;
    });

    try {
      // Fetch both drivers and managers
      final [driversResponse, managersResponse] = await Future.wait([
        http.get(Uri.parse("$baseUrl/api/drivers")),
        http.get(Uri.parse("$baseUrl/api/availableManagers")),
      ]);

      if (driversResponse.statusCode == 200 && managersResponse.statusCode == 200) {
        final List<dynamic> driversData = json.decode(driversResponse.body);
        final List<dynamic> managersData = json.decode(managersResponse.body);  
        List<Map<String, dynamic>> allUsers = [];

        // Process drivers - show only first 8 characters of user_id
        allUsers.addAll(driversData.map((user) {
          String formattedDate = _formatDate(user['created_at']);
          String fullUserId = user['driver_id'] ?? user['user_id'] ?? '';
          String shortUserId = fullUserId.length > 8 ? fullUserId.substring(0, 8) : fullUserId;  
          return {
            'id': shortUserId,
            'full_id': fullUserId,
            'name': user['name'] ?? 'Unknown',
            'username': user['username'] ?? 'No username',
            'manager_name': user['manager_name'] ?? 'No manager',
            'manager_id': user['manager_id'] ?? 'No manager ID',
            'status': user['assigned'] == true ? 'Active' : 'Inactive',
            'joined': formattedDate,
            'role': 'Driver',
            'assigned': user['assigned'] ?? false,
            'type': 'driver',
            'phone_number': user['phone_number'] ?? 'N/A',
          };
        }).toList());

        // Process managers - include laundry service name
        allUsers.addAll(managersData.map((user) {
          String fullUserId = user['user_id'] ?? '';
          String shortUserId = fullUserId.length > 8 ? fullUserId.substring(0, 8) : fullUserId;
          String formattedDate = _formatDate(user['created_at'] ?? '');
          
          return {
            'id': shortUserId,
            'full_id': fullUserId,
            'name': user['name'] ?? 'Unknown',
            'username': user['username'] ?? 'No username',
            'manager_name': user['name'] ?? 'Unknown',
            'manager_id': fullUserId,
            'status': 'Active',
            'joined': formattedDate,
            'role': 'LSP',
            'assigned': true,
            'type': 'manager',
            'laundryservicename': user['laundryservicename'] ?? 'Not specified',
            'phone_number': user['phone_number'] ?? 'N/A',
            'original_data': user,
            
          };
        }).toList());

        setState(() {
          users = allUsers;
          filteredUsers = List.from(users);
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load users: Drivers: ${driversResponse.statusCode}, Managers: ${managersResponse.statusCode}');
      }
    } catch (error) {
      setState(() {
        _isError = true;
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load users: $error'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatDate(dynamic dateValue) {
    try {
      if (dateValue == null) return 'Unknown date';
      
      String dateString = dateValue.toString();
      if (dateString.isEmpty) return 'Unknown date';
      
      if (dateString.contains('T')) {
        dateString = dateString.split('T')[0];
      }
      
      DateTime date = DateTime.parse(dateString);
      List<String> months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (e) {
      return 'Unknown date';
    }
  }

  void _filterUsers(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredUsers = List.from(users);
      } else {
        query = query.toLowerCase();
        filteredUsers = users.where((user) {
          return user['name']!.toLowerCase().contains(query) ||
              user['username']!.toLowerCase().contains(query) ||
              user['manager_name']!.toLowerCase().contains(query) ||
              user['role']!.toLowerCase().contains(query) ||
              user['id']!.toLowerCase().contains(query) ||
              (user['laundryservicename'] != null && user['laundryservicename']!.toLowerCase().contains(query));
        }).toList();
      }
    });
  }

  Future<void> _refreshData() async {
    await _fetchUsers();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final bool isMobile = screenSize.width < 600;
    final bool isTablet = screenSize.width < 900;
    final Color primaryColor = Colors.blue.shade700;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12.0 : 20.0,
            vertical: isMobile ? 8.0 : 16.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ---------------- RESPONSIVE HEADER ----------------
              _buildResponsiveHeader(isMobile, screenSize),

              const SizedBox(height: 20),

              /// ---------------- RESPONSIVE SEARCH AND ACTIONS ----------------
              _buildResponsiveSearchAndActions(isMobile, screenSize),

              const SizedBox(height: 20),

              /// ---------------- RESPONSIVE STATS CARDS ----------------
              if (!isMobile && !_isLoading && !_isError)
                _buildResponsiveStatsCards(screenSize),

              if (!isMobile && !_isLoading && !_isError) const SizedBox(height: 16),

              /// ---------------- RESPONSIVE CONTENT AREA ----------------
              Expanded(
                child: _buildResponsiveContent(isMobile, isTablet, screenSize),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveHeader(bool isMobile, Size screenSize) {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User Management',
                  style: TextStyle(
                    fontSize: isMobile ? screenSize.width * 0.06 : 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage laundry managers & drivers efficiently',
                  style: TextStyle(
                    fontSize: isMobile ? screenSize.width * 0.035 : 15,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          if (!isMobile)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.group, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${users.length} Users',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResponsiveSearchAndActions(bool isMobile, Size screenSize) {
    if (isMobile) {
      return Column(
        children: [
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterUsers,
                    decoration: InputDecoration(
                      hintText: 'Search users...',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: Icon(Icons.clear, color: Colors.grey.shade500, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      _filterUsers('');
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NewUserScreen()),
                ).then((_) => _fetchUsers());
              },
              icon: const Icon(Icons.add, size: 20),
              label: const Text(
                'Add User',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: _filterUsers,
                        decoration: InputDecoration(
                          hintText: 'Search users by name, username, role, laundry service, or ID...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: Icon(Icons.clear, color: Colors.grey.shade500, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _filterUsers('');
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NewUserScreen()),
                  ).then((_) => _fetchUsers());
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Add User',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildResponsiveStatsCards(Size screenSize) {
    final double cardWidth = (screenSize.width - 80) / 3;
    
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: screenSize.width,
      ),
      child: Row(
        children: [
          _buildStatCard(
            title: 'Total Users',
            value: users.length.toString(),
            icon: Icons.people_outline,
            color: Colors.blue,
            width: cardWidth,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            title: 'Drivers',
            value: users.where((u) => u['type'] == 'driver').length.toString(),
            icon: Icons.directions_car,
            color: Colors.green,
            width: cardWidth,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            title: 'LSP',
            value: users.where((u) => u['type'] == 'manager').length.toString(),
            icon: Icons.manage_accounts,
            color: Colors.purple,
            width: cardWidth,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required double width,
  }) {
    return Flexible(
      child: Container(
        width: width,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResponsiveContent(bool isMobile, bool isTablet, Size screenSize) {
    if (_isLoading) {
      return _buildLoadingState();
    } else if (_isError) {
      return _buildErrorState();
    } else {
      return Column(
        children: [
          /// ---------------- USER COUNT INFO ----------------
          if (!isMobile)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Showing ${filteredUsers.length} of ${users.length} users',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade500,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${users.where((u) => u['type'] == 'driver').length} Drivers',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.purple.shade500,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${users.where((u) => u['type'] == 'manager').length} LSP',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          if (!isMobile) const SizedBox(height: 12),

          /// ---------------- USERS LIST/TABLE ----------------
          Expanded(
            child: RefreshIndicator(
              backgroundColor: Colors.white,
              color: Colors.blue.shade700,
              onRefresh: _refreshData,
              child: isMobile 
                ? _buildMobileListView()
                : _buildDesktopTableView(screenSize),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.shade100,
                  blurRadius: 10,
                ),
              ],
            ),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Loading Users...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Fetching user data from server',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red.shade400,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Connection Error',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Unable to load user data',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileListView() {
    return ListView.builder(
      itemCount: filteredUsers.length,
      itemBuilder: (context, index) {
        final user = filteredUsers[index];
        return _MobileUserCard(user: user);
      },
    );
  }

  Widget _buildDesktopTableView(Size screenSize) {
    final double availableWidth = screenSize.width - 40;
    final double columnBaseWidth = availableWidth / 9; // Adjusted for new column

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          /// ---------------- RESPONSIVE TABLE HEADER ----------------
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.grey.shade900, Colors.grey.shade800],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            padding: EdgeInsets.symmetric(
              vertical: 16,
              horizontal: screenSize.width < 1200 ? 12 : 20,
            ),
            child: Row(
              children: [
                _ResponsiveHeaderCell('ROLE', columnBaseWidth * 0.8),
                _ResponsiveHeaderCell('NAME', columnBaseWidth * 1.2),
                _ResponsiveHeaderCell('USERNAME', columnBaseWidth),
                _ResponsiveHeaderCell('PHONE NUMBER', columnBaseWidth * 0.9),
                _ResponsiveHeaderCell('LAUNDRY SERVICE', columnBaseWidth * 1.1), // New column
                _ResponsiveHeaderCell('MANAGER', columnBaseWidth * 0.9),
                _ResponsiveHeaderCell('MANAGER ID', columnBaseWidth * 0.9),
                _ResponsiveHeaderCell('USER ID', columnBaseWidth * 0.8),
                _ResponsiveHeaderCell('STATUS', columnBaseWidth * 0.8),
                _ResponsiveHeaderCell('JOINED DATE', columnBaseWidth),
              ],
            ),
          ),

          /// ---------------- TABLE ROWS ----------------
          Expanded(
            child: filteredUsers.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      return _ResponsiveDesktopUserRow(
                        user: user,
                        index: index,
                        columnBaseWidth: columnBaseWidth,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.people_outline,
                size: 48,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Users Found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search criteria or add a new user',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NewUserScreen()),
                ).then((_) => _fetchUsers());
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add New User'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// -------------------------------------------------------
/// RESPONSIVE MOBILE USER CARD
/// -------------------------------------------------------
class _MobileUserCard extends StatelessWidget {
  final Map<String, dynamic> user;

  const _MobileUserCard({required this.user});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Color _roleColor(String role) {
    switch (role.toLowerCase()) {
      case 'lsp':  // Updated to include LSP
        return Colors.purple;
      case 'manager':  // Keep manager for consistency
        return Colors.purple;
      case 'driver':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _initials(String name) {
    return name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').join();
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(user['status']);
    final roleColor = _roleColor(user['role']);
    final bool isManager = user['type'] == 'manager';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserDetailsScreen(user: user),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: roleColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: roleColor.withOpacity(0.3), width: 2),
                  ),
                  child: Center(
                    child: Text(
                      _initials(user['name']),
                      style: TextStyle(
                        color: roleColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              user['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                            decoration: BoxDecoration(
                              color: roleColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: roleColor.withOpacity(0.3)),
                            ),
                            child: Text(
                              user['role'],
                              style: TextStyle(
                                color: roleColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '@${user['username']}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (isManager && user['laundryservicename'] != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_outlined, size: 12, color: Colors.grey.shade500),
                                const SizedBox(width: 4),
                                Text(
                                  'Owner Name: ${user['laundryservicename']}',
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                ),
                              ],
                            ),

                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.business, size: 12, color: Colors.grey.shade500),
                              const SizedBox(width: 4),
                              Text(
                                'Company name: ${user['manager_name']}',
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Icon(Icons.phone, size: 12, color: Colors.grey.shade500),
    const SizedBox(width: 4),
    Text(
      'Phone: ${user['phone_number']}',
      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
    ),
  ],
),

                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today, size: 12, color: Colors.grey.shade500),
                              const SizedBox(width: 4),
                              Text(
                                'Joined: ${user['joined']}',
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: statusColor.withOpacity(0.35)),
                          ),
                          child: Text(
                            user['status'],
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// -------------------------------------------------------
/// RESPONSIVE DESKTOP USER ROW
/// -------------------------------------------------------
class _ResponsiveDesktopUserRow extends StatelessWidget {
  final Map<String, dynamic> user;
  final int index;
  final double columnBaseWidth;

  const _ResponsiveDesktopUserRow({
    required this.user,
    required this.index,
    required this.columnBaseWidth,
  });
  

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Color _roleColor(String role) {
    switch (role.toLowerCase()) {
      case 'lsp':  // Updated to include LSP
        return Colors.purple;
      case 'manager':  // Keep manager for consistency
        return Colors.purple;
      case 'driver':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _initials(String name) {
    return name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').join();
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(user['status']);
    final roleColor = _roleColor(user['role']);
    final bool isEvenRow = index % 2 == 0;
    final bool isManager = user['type'] == 'manager';

    return Container(
      decoration: BoxDecoration(
        color: isEvenRow ? Colors.white : Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade100, width: 1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserDetailsScreen(user: user),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Row(
                children: [
                  _ResponsiveCell(
                    width: columnBaseWidth * 0.8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      decoration: BoxDecoration(
                        color: roleColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: roleColor.withOpacity(0.2)),
                      ),
                      child: Text(
                        user['role'],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: roleColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),

                  _ResponsiveCell(
                    width: columnBaseWidth * 1.2,
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: roleColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(color: roleColor.withOpacity(0.3)),
                          ),
                          child: Center(
                            child: Text(
                              _initials(user['name']),
                              style: TextStyle(
                                color: roleColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user['name'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                              ),
                              Text(
                                '@${user['username']}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _ResponsiveCell(
                    width: columnBaseWidth,
                    child: Text(
                      user['username'],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade700,
                      ),
                      maxLines: 1,
                    ),
                  ),
                  _ResponsiveCell(
                    width: columnBaseWidth * 1.1,
                    child: Text(
                      isManager ? (user['laundryservicename'] ?? 'Not specified') : '-',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isManager ? Colors.grey.shade700 : Colors.grey.shade400,
                        fontStyle: isManager ? FontStyle.normal : FontStyle.italic,
                      ),
                      maxLines: 1,
                    ),
                  ),
                  _ResponsiveCell(
                    width: columnBaseWidth * 0.9,
                    child: Text(
                      user['manager_name'],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade700,
                      ),
                      maxLines: 1,
                    ),
                  ),
                  
                  _ResponsiveCell(
                    width: columnBaseWidth * 0.9,
                    child: Text(
                      user['manager_id'],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                    ),
                  ),
                  _ResponsiveCell(
                    width: columnBaseWidth * 0.8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.blue.shade100),
                      ),
                      child: Text(
                        user['id'],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade700,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ),
                  _ResponsiveCell(
                    width: columnBaseWidth * 0.8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: statusColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        user['status'],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ),
                  _ResponsiveCell(
  width: columnBaseWidth,
  child: Text(
    user['phone_number'] ?? 'N/A',
    style: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: Colors.grey.shade700,
    ),
    maxLines: 1,
  ),
),

                  _ResponsiveCell(
                    width: columnBaseWidth,
                    child: Text(
                      user['joined'],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade700,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// -------------------------------------------------------
/// RESPONSIVE CELL WIDGETS
/// -------------------------------------------------------
class _ResponsiveHeaderCell extends StatelessWidget {
  final String text;
  final double width;

  const _ResponsiveHeaderCell(this.text, this.width );
  

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          maxLines: 1,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ResponsiveCell extends StatelessWidget {
  final double width;
  final Widget child;

  const _ResponsiveCell({required this.width, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: child,
      ),
    );
  }
}