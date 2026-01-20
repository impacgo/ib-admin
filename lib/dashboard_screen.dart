import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _totalUsers = 0;
  int _totalOrders = 0;
  double _totalRevenue = 0.0;
  int _pendingDeliveries = 0;
  double _usersPercentageChange = 0.0;
  double _ordersPercentageChange = 0.0;
  double _revenuePercentageChange = 0.0;
  double _pendingPercentageChange = 0.0;
  bool _isLoading = true;
  bool _hasError = false;
  String _revenueMessage = '';
  
  // Additional customer data from new API response
  int _currentMonthCustomers = 0;
  int _lastMonthCustomers = 0;
  
  // Additional revenue data from new API response
  double _currentMonthRevenue = 0.0;
  double _previousMonthRevenue = 0.0;
  int _totalInvoices = 0;
  
  // Recent Orders State
  List<dynamic> _recentOrders = [];
  bool _isLoadingRecentOrders = true;
  List<dynamic> _allOrders = [];
  bool _showAllOrders = false;
  TextEditingController _searchController = TextEditingController();
  List<dynamic> _filteredOrders = [];
  List<dynamic> _newUsers = [];
  List<dynamic> _allNewUsers = [];
  bool _isLoadingNewUsers = true;
  bool _showAllNewUsers = false;
  final String _baseUrl = base.baseUrl;
  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
    _fetchRecentOrders();
    _fetchNewUsers();
  }

  Future<Map<String, dynamic>?> _makeApiCall(String endpoint) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      print('🌐 Making API call to: $uri');
      
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      
      print('📡 API Response Status for $endpoint: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print('✅ API Success for $endpoint: ${data['success']}');
        return data;
      } else {
        print('❌ API call failed with status: ${response.statusCode}');
        print('Response body: ${response.body}');
        return null;
      }
    } on TimeoutException {
      print('⏰ API call timeout for: $endpoint');
      return null;
    } on http.ClientException catch (e) {
      print('🔌 Client exception for $endpoint: $e');
      return null;
    } catch (e) {
      print('💥 Unexpected error for $endpoint: $e');
      return null;
    }
  }

  Future<void> _fetchDashboardData() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      // Define all API endpoints - UPDATED to match your actual endpoints
      final endpoints = [
        '/customers/count',
        '/admin/orders/count', 
        '/revenue/simple',
        '/pending-deliveries/count'
      ];

      // Make all API calls
      final List<Future<Map<String, dynamic>?>> apiFutures = 
          endpoints.map((endpoint) => _makeApiCall(endpoint)).toList();

      final List<Map<String, dynamic>?> responses = await Future.wait(apiFutures);

      if (responses[0] != null && responses[0]!['success'] == true) {
        final usersData = responses[0]!;
        setState(() {
          _totalUsers = (usersData['total_customers'] as num?)?.toInt() ?? 0;
          _usersPercentageChange = (usersData['percentage_change'] as num?)?.toDouble() ?? 0.0;
          _currentMonthCustomers = (usersData['current_month_customers'] as num?)?.toInt() ?? 0;
          _lastMonthCustomers = (usersData['last_month_customers'] as num?)?.toInt() ?? 0;
        });
        print('✅ Users data loaded successfully');
        print('👥 Customer Details:');
        print('   - Total Customers: $_totalUsers');
        print('   - Current Month: $_currentMonthCustomers');
        print('   - Last Month: $_lastMonthCustomers');
        print('   - Percentage Change: $_usersPercentageChange%');
      } else {
        print('❌ Failed to fetch users data: ${responses[0]}');
      }

      // Process orders response
      if (responses[1] != null && responses[1]!['success'] == true) {
        final ordersData = responses[1]!;
        setState(() {
          _totalOrders = (ordersData['total_orders'] as num?)?.toInt() ?? 0;
          _ordersPercentageChange = (ordersData['percentage_change'] as num?)?.toDouble() ?? 0.0;
        });
        print('✅ Orders data loaded successfully');
        print('📊 Orders Details - Total: $_totalOrders, Change: $_ordersPercentageChange%');
      } else {
        print('❌ Failed to fetch orders data: ${responses[1]}');
      }

      if (responses[2] != null && responses[2]!['success'] == true) {
        final revenueData = responses[2]!;
        setState(() {
          _totalRevenue = (revenueData['total_revenue'] as num?)?.toDouble() ?? 0.0;
          _revenuePercentageChange = (revenueData['percentage_change'] as num?)?.toDouble() ?? 0.0;
          _currentMonthRevenue = (revenueData['current_month_revenue'] as num?)?.toDouble() ?? 0.0;
          _previousMonthRevenue = (revenueData['previous_month_revenue'] as num?)?.toDouble() ?? 0.0;
          _totalInvoices = (revenueData['total_invoices'] as num?)?.toInt() ?? 0;
        });
        print('✅ Revenue data loaded successfully');
        print('💰 Revenue Details:');
        print('   - Total Revenue: $_totalRevenue');
        print('   - Current Month: $_currentMonthRevenue');
        print('   - Previous Month: $_previousMonthRevenue');
        print('   - Percentage Change: $_revenuePercentageChange%');
        print('   - Total Invoices: $_totalInvoices');
      } else {
        print('❌ Failed to fetch revenue data: ${responses[2]}');
      }

      // Process pending deliveries response
      if (responses[3] != null && responses[3]!['success'] == true) {
        final pendingData = responses[3]!;
        setState(() {
          _pendingDeliveries = (pendingData['pending_deliveries'] as num?)?.toInt() ?? 0;
          _pendingPercentageChange = (pendingData['percentage_change'] as num?)?.toDouble() ?? 0.0;
        });
        print('✅ Pending deliveries data loaded successfully');
      } else {
        print('❌ Failed to fetch pending deliveries data: ${responses[3]}');
      }

      // Check if any API call was successful
      final successfulCalls = responses.where((response) => response != null && response['success'] == true).length;
      
      print('📈 API Call Summary: $successfulCalls/${responses.length} successful');
      
      if (successfulCalls == 0) {
        setState(() {
          _hasError = true;
          // Set fallback data
          _totalUsers = 0;
          _totalOrders = 0;
          _totalRevenue = 0.0;
          _pendingDeliveries = 0;
          _usersPercentageChange = 0.0;
          _ordersPercentageChange = 0.0;
          _revenuePercentageChange = 0.0;
          _pendingPercentageChange = 0.0;
          _currentMonthCustomers = 0;
          _lastMonthCustomers = 0;
          _currentMonthRevenue = 0.0;
          _previousMonthRevenue = 0.0;
          _totalInvoices = 0;
        });
      }

    } catch (error) {
      print('💥 Error in _fetchDashboardData: $error');
      setState(() {
        _hasError = true;
        // Set fallback data
        _totalUsers = 0;
        _totalOrders = 0;
        _totalRevenue = 0.0;
        _pendingDeliveries = 0;
        _usersPercentageChange = 0.0;
        _ordersPercentageChange = 0.0;
        _revenuePercentageChange = 0.0;
        _pendingPercentageChange = 0.0;
        _currentMonthCustomers = 0;
        _lastMonthCustomers = 0;
        _currentMonthRevenue = 0.0;
        _previousMonthRevenue = 0.0;
        _totalInvoices = 0;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchRecentOrders() async {
    try {
      setState(() {
        _isLoadingRecentOrders = true;
      });

      final data = await _makeApiCall('/recent-orders');
      
      if (data != null && data['success'] == true) {
        setState(() {
          _allOrders = data['recentOrders'] ?? [];
          _recentOrders = _allOrders.take(5).toList();
          _filteredOrders = List.from(_allOrders);
        });
        print('✅ Successfully loaded ${_allOrders.length} recent orders');
      } else {
        print('❌ Failed to fetch recent orders or no data available');
        setState(() {
          _allOrders = [];
          _recentOrders = [];
          _filteredOrders = [];
        });
      }
    } catch (error) {
      print('💥 Error in _fetchRecentOrders: $error');
      setState(() {
        _allOrders = [];
        _recentOrders = [];
        _filteredOrders = [];
      });
    } finally {
      setState(() {
        _isLoadingRecentOrders = false;
      });
    }
  }

  Future<void> _fetchNewUsers() async {
    try {
      setState(() {
        _isLoadingNewUsers = true;
      });

      final data = await _makeApiCall('/new-users');
      
      if (data != null && data['success'] == true) {
        setState(() {
          _allNewUsers = data['new_users'] ?? [];
          _newUsers = _allNewUsers.take(4).toList();
        });
        print('✅ Successfully loaded ${_allNewUsers.length} new users');
      } else {
        print('❌ Failed to fetch new users or no data available');
        setState(() {
          _allNewUsers = [];
          _newUsers = [];
        });
      }
    } catch (error) {
      print('💥 Error in _fetchNewUsers: $error');
      setState(() {
        _allNewUsers = [];
        _newUsers = [];
      });
    } finally {
      setState(() {
        _isLoadingNewUsers = false;
      });
    }
  }

  void _toggleViewAll() {
    setState(() {
      _showAllOrders = !_showAllOrders;
      if (!_showAllOrders) {
        _searchController.clear();
        _filteredOrders = List.from(_allOrders);
      }
    });
  }

  void _toggleViewAllNewUsers() {
    setState(() {
      _showAllNewUsers = !_showAllNewUsers;
      _newUsers = _showAllNewUsers ? _allNewUsers : _allNewUsers.take(4).toList();
    });
  }

  void _searchOrders(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredOrders = List.from(_allOrders);
      } else {
        _filteredOrders = _allOrders.where((order) {
          final orderId = order['order_id']?.toString().toLowerCase() ?? '';
          final customerName = order['customer_name']?.toString().toLowerCase() ?? '';
          final status = order['order_status']?.toString().toLowerCase() ?? '';
          final amount = order['amount']?.toString().toLowerCase() ?? '';
          
          return orderId.contains(query.toLowerCase()) ||
                 customerName.contains(query.toLowerCase()) ||
                 status.contains(query.toLowerCase()) ||
                 amount.contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'DELIVERED':
      case 'COMPLETED':
        return Colors.green;
      case 'PROCESSING':
      case 'IN_PROGRESS':
        return Colors.orange;
      case 'PENDING':
      case 'NEW':
        return Colors.blue;
      case 'CANCELLED':
      case 'DROPPED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatNumber(int number) {
    if (number <= 0) return '0';
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  String _formatCurrency(double amount) {
    if (amount <= 0) return '\£0';
    final parts = amount.toStringAsFixed(2).split('.');
    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return '\£$integerPart.${parts[1]}';
  }

  String _formatPercentage(double percentage) {
    final isPositive = percentage >= 0;
    final formattedPercentage = percentage.abs().toStringAsFixed(1);
    return '${isPositive ? '+' : '-'}$formattedPercentage%';
  }

  Widget _buildLoadingCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Loading...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  SizedBox(
                    height: 28,
                    child: LinearProgressIndicator(),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(),
            ),
          ],
        ),
      ),
    );
  }

  // Enhanced stat card with monthly comparison - FOR USERS
  Widget _buildEnhancedUsersCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Users',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatNumber(_totalUsers),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _usersPercentageChange >= 0 ? Colors.green[50] : Colors.red[50],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _usersPercentageChange >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                              color: _usersPercentageChange >= 0 ? Colors.green : Colors.red,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatPercentage(_usersPercentageChange),
                              style: TextStyle(
                                fontSize: 12,
                                color: _usersPercentageChange >= 0 ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'from last month',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Monthly comparison
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'This month: ${_formatNumber(_currentMonthCustomers)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Last month: ${_formatNumber(_lastMonthCustomers)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.people_outlined, color: Colors.green, size: 30),
            ),
          ],
        ),
      ),
    );
  }

  // Enhanced stat card with monthly comparison - FOR REVENUE
  Widget _buildEnhancedRevenueCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Revenue',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatCurrency(_totalRevenue),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _revenuePercentageChange >= 0 ? Colors.green[50] : Colors.red[50],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _revenuePercentageChange >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                              color: _revenuePercentageChange >= 0 ? Colors.green : Colors.red,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatPercentage(_revenuePercentageChange),
                              style: TextStyle(
                                fontSize: 12,
                                color: _revenuePercentageChange >= 0 ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'from last month',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.currency_pound_outlined, color: Colors.purple, size: 30),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      // appBar: AppBar(
      //   backgroundColor: Colors.transparent,
      //   elevation: 0,
      //   // leading: Builder(
      //   //   builder: (context) => IconButton(
      //   //     icon: const Icon(Icons.menu, color: Colors.black),
      //   //     onPressed: () => Scaffold.of(context).openDrawer(),
      //   //   ),
      //   // ),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.refresh, color: Colors.black),
      //       onPressed: () {
      //         _fetchDashboardData();
      //         _fetchRecentOrders();
      //         _fetchNewUsers();
      //         ScaffoldMessenger.of(context).showSnackBar(
      //           const SnackBar(content: Text('Refreshing data...')),
      //         );
      //       },
      //     ),
      //   ],
      // ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _fetchDashboardData();
          await _fetchRecentOrders();
          await _fetchNewUsers();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Welcome back, Admin!',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              
              if (_revenueMessage.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Revenue Status: $_revenueMessage',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.orange,
                  ),
                ),
              ],
              
              const SizedBox(height: 32),
              
              // Stats Cards
              Column(
                children: [
                  if (_isLoading) ...[
                    _buildLoadingCard(),
                    const SizedBox(height: 20),
                    _buildLoadingCard(),
                    const SizedBox(height: 20),
                    _buildLoadingCard(),
                    const SizedBox(height: 20),
                    _buildLoadingCard(),
                  ] else if (_hasError) ...[
                    // Enhanced Total Users card with monthly data
                    _buildEnhancedUsersCard(),
                    const SizedBox(height: 20),
                    
                    _buildStatCard(
                      'Total Orders', '1,248', '+12.5%', true,
                      Icons.shopping_bag_outlined, Colors.blue,
                    ),
                    const SizedBox(height: 20),
                    
                    _buildEnhancedRevenueCard(),
                    const SizedBox(height: 20),
                    
                    _buildStatCard(
                      'Pending Deliveries', '24', '-2.5%', false,
                      Icons.local_shipping_outlined, Colors.orange,
                    ),
                    const SizedBox(height: 20),

                    // NEW CARD 1 — CANCELLED ORDERS
                    _buildStatCard(
                      'Cancelled Orders', '12', '-4.2%', false,
                      Icons.cancel_outlined, Colors.red,
                    ),
                    const SizedBox(height: 20),

                    // NEW CARD 2 — REFUNDED AMOUNT
                    _buildStatCard(
                      'Refunded Amount', '\£345.00', '+3.1%', true,
                      Icons.restart_alt, Colors.teal,
                    ),

                  ] else ...[
                    // ALWAYS use enhanced users card with actual monthly data
                    _buildEnhancedUsersCard(),
                    const SizedBox(height: 20),
                    _buildStatCard(
                      'Total Orders', 
                      _formatNumber(_totalOrders),
                      _formatPercentage(_ordersPercentageChange),
                      _ordersPercentageChange >= 0,
                      Icons.shopping_bag_outlined, 
                      Colors.blue,
                    ),
                    const SizedBox(height: 20),
                    _buildEnhancedRevenueCard(),
                    const SizedBox(height: 20),
                    _buildStatCard(
                      'Pending Deliveries', 
                      _formatNumber(_pendingDeliveries),
                      _formatPercentage(_pendingPercentageChange),
                      _pendingPercentageChange >= 0,
                      Icons.local_shipping_outlined, 
                      Colors.orange,
                    ),
                    const SizedBox(height: 20),
                    // _buildStatCard(
                    //   'Cancelled Orders', '12', '-4.2%', false,
                    //   Icons.cancel_outlined, Colors.red,
                    // ),
                    const SizedBox(height: 20),
                    // _buildStatCard(
                    //   'Refunded Amount', '\£345.00', '+3.1%', true,
                    //   Icons.restart_alt, Colors.teal,
                    // ),
                  ],
                ],
              ),

              const SizedBox(height: 32),

              // Recent Orders Section
              // _buildRecentOrders(),
              
              const SizedBox(height: 20),

              // New Users Section
              _buildNewUsers(),
            ],
          ),
        ),
      ),
      drawer: Drawer(
        child: Container(
          color: const Color(0xFF1E293B),
          child: Column(
            children: [
              Container(
                height: 80,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E293B),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Laundry Admin',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 24),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: [
                    _buildDrawerItem(Icons.dashboard, 'Dashboard', () => Navigator.pop(context), true),
                    const SizedBox(height: 8),
                    _buildDrawerItem(Icons.apps, 'Masters', () => Navigator.pop(context), false),
                    const SizedBox(height: 8),
                    _buildDrawerItem(Icons.analytics, 'Reports', () => Navigator.pop(context), false),
                    const SizedBox(height: 8),
                    _buildDrawerItem(Icons.shopping_bag, 'Orders', () => Navigator.pop(context), false),
                    const SizedBox(height: 8),
                    _buildDrawerItem(Icons.people, 'Users', () => Navigator.pop(context), false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ... (Keep all the other methods the same: _buildRecentOrders, _buildNewUsers, 
  // _formatTimeAgo, _buildDrawerItem, _buildStatCard, _buildUserItem)

  Widget _buildRecentOrders() {
    final displayOrders = _showAllOrders ? _filteredOrders : _recentOrders;
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Orders',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_allOrders.isNotEmpty)
                  GestureDetector(
                    onTap: _toggleViewAll,
                    child: Text(
                      _showAllOrders ? 'Show Less' : 'View All (${_allOrders.length})',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            
            if (_showAllOrders) ...[
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _searchOrders,
                  decoration: const InputDecoration(
                    hintText: 'Search by order ID, customer, status, amount...',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: Colors.grey),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            
            if (_isLoadingRecentOrders)
              const Center(child: CircularProgressIndicator())
            else if (_allOrders.isEmpty)
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'No orders found',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Orders will appear here when available',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 40,
                  horizontalMargin: 0,
                  columns: const [
                    DataColumn(label: Text('ORDER ID', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('CUSTOMER', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('STATUS', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('AMOUNT', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: displayOrders.map((order) {
                    return DataRow(cells: [
                      DataCell(Text(
                        order['order_id'] ?? '#ORD-0000',
                        style: const TextStyle(fontWeight: FontWeight.w500)
                      )),
                      DataCell(Text(order['customer_name'] ?? 'Unknown Customer')),
                      DataCell(
                        Chip(
                          label: Text(
                            order['order_status'] ?? 'UNKNOWN',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          backgroundColor: _getStatusColor(order['order_status'] ?? ''),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        ),
                      ),
                      DataCell(Text(
                        order['amount'] ?? '\£0.00',
                        style: const TextStyle(fontWeight: FontWeight.w500)
                      )),
                    ]);
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewUsers() {
    final displayUsers = _newUsers;
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'New Users',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_allNewUsers.isNotEmpty)
                  GestureDetector(
                    onTap: _toggleViewAllNewUsers,
                    child: Text(
                      _showAllNewUsers ? 'Show Less' : 'View All (${_allNewUsers.length})',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            if (_isLoadingNewUsers)
              const Center(child: CircularProgressIndicator())
            else if (_allNewUsers.isEmpty)
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.people_outline, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'No new users found',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'New users will appear here when available',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  ...displayUsers.map((user) => 
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: _buildUserItem(
                        user['initial'] ?? user['name']?.substring(0, 1).toUpperCase() ?? 'U',
                        user['name'] ?? 'Unknown User',
                        user['username'] ?? user['email'] ?? 'No email',
                        user['time_ago'] ?? _formatTimeAgo(user['created_at']),
                      ),
                    )
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _formatTimeAgo(String? createdAt) {
    if (createdAt == null) return 'Recently';
    
    try {
      final created = DateTime.parse(createdAt);
      final now = DateTime.now();
      final difference = now.difference(created);
      
      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inHours < 1) {
        final minutes = difference.inMinutes;
        return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
      } else if (difference.inHours < 24) {
        final hours = difference.inHours;
        return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
      } else {
        final days = difference.inDays;
        return '$days ${days == 1 ? 'day' : 'days'} ago';
      }
    } catch (e) {
      return 'Recently';
    }
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap, bool isSelected) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? Colors.white : Colors.grey[400]),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[400],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minLeadingWidth: 0,
      ),
    );
  }

  Widget _buildStatCard(String title, String value, String percentage, bool isPositive, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isPositive ? Colors.green[50] : Colors.red[50],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                              color: isPositive ? Colors.green : Colors.red,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              percentage,
                              style: TextStyle(
                                fontSize: 12,
                                color: isPositive ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'from last month',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserItem(String initial, String name, String email, String time) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                email,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Text(
          time,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}