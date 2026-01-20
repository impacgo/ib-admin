
import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'view_order_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}


class _OrdersScreenState extends State<OrdersScreen> {


  List<dynamic> _customers = [];
  bool _isLoading = true;
  String _errorMessage = '';

  String _searchQuery = '';
  int _page = 1;
  final int _limit = 10;
  int _totalCustomers = 0;
  @override
void dispose() {
  super.dispose();
}
  @override
  void initState() {
    super.initState();
    _fetchCustomerOrders();
  }
Future<void> _fetchCustomerOrders() async {
  if (!mounted) return;

  setState(() {
    _isLoading = true;
    _errorMessage = '';
  });

  try {
    String url = '${base.baseUrl}/admin/customers?page=$_page&limit=$_limit';
    if (_searchQuery.isNotEmpty) url += '&search=$_searchQuery';

    final response = await http.get(Uri.parse(url));

    if (!mounted) return; // 🔐 VERY IMPORTANT

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['success'] == true) {
        setState(() {
          _customers = data['customers'] ?? [];

          final totalCustomers = data['totalCustomers'];
          if (totalCustomers is String) {
            _totalCustomers =
                int.tryParse(totalCustomers) ?? _customers.length;
          } else if (totalCustomers is int) {
            _totalCustomers = totalCustomers;
          } else {
            _totalCustomers = _customers.length;
          }

          _isLoading = false;
        });
      } else {
        throw Exception(data['error']);
      }
    } else {
      throw Exception('HTTP ${response.statusCode}');
    }
  } catch (e) {
    if (!mounted) return; // 🔐 REQUIRED

    setState(() {
      _customers = [];
      _isLoading = false;
      _errorMessage = 'Failed to load customer data. Error: $e';
      _totalCustomers = 0;
    });
  }
}

  // Future<void> _fetchCustomerOrders() async {
  //   setState(() {
  //     _isLoading = true;
  //     _errorMessage = '';
  //   });

  //   try {
  //     String url = '${base.baseUrl}/admin/customers?page=$_page&limit=$_limit';
  //     if (_searchQuery.isNotEmpty) url += '&search=$_searchQuery';

  //     final response = await http.get(Uri.parse(url));

  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       if (data['success'] == true) {
  //         setState(() {
  //           _customers = data['customers'] ?? [];
            
  //           // Handle both string and int types for totalCustomers
  //           final totalCustomers = data['totalCustomers'];
  //           if (totalCustomers is String) {
  //             _totalCustomers = int.tryParse(totalCustomers) ?? _customers.length;
  //           } else if (totalCustomers is int) {
  //             _totalCustomers = totalCustomers;
  //           } else {
  //             _totalCustomers = _customers.length;
  //           }
            
  //           _isLoading = false;
  //         });
  //       } else {
  //         throw Exception('Invalid API response: ${data['error']}');
  //       }
  //     } else if (response.statusCode == 500) {
  //       throw Exception('Internal Server Error (500) - Please try again later');
  //     } else {
  //       throw Exception('HTTP error ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     setState(() {
  //       _customers = []; // Remove fallback data
  //       _isLoading = false;
  //       _errorMessage = 'Failed to load customer data. Error: $e';
  //       _totalCustomers = 0;
  //     });
  //   }
  // }

  void _handleSearch(String query) {
    setState(() {
      _searchQuery = query;
      _page = 1;
    });
    _fetchCustomerOrders();
  }

  void _goToPage(int p) {
    setState(() => _page = p);
    _fetchCustomerOrders();
  }

  int get totalPages => (_totalCustomers / _limit).ceil();

  // Format customer ID to show only first 8 characters without dots
  String _formatCustomerId(String customerId) {
    if (customerId.length <= 8) return customerId;
    return customerId.substring(0, 8);
  }

  @override
  Widget build(BuildContext context) {
    const double tableWidth = 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ---------------- HEADER ----------------
              const Text(
                'Orders',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Manage customer order records',
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),
              
              if (_errorMessage.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _errorMessage.contains('500') 
                        ? Colors.red[50] 
                        : Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _errorMessage.contains('500') 
                          ? Colors.red 
                          : Colors.orange,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _errorMessage.contains('500') 
                            ? Icons.error_outline 
                            : Icons.warning_amber,
                        color: _errorMessage.contains('500') 
                            ? Colors.red 
                            : Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: TextStyle(
                            color: _errorMessage.contains('500') 
                                ? Colors.red 
                                : Colors.orange,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 30),

              /// ---------------- SEARCH BAR ----------------
              Container(
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    Icon(Icons.search,
                        size: 20, color: Colors.grey.shade600),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        onChanged: _handleSearch,
                        decoration: const InputDecoration(
                          hintText: 'Search by customer ID or name...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// ---------------- TABLE WRAPPER ----------------
              Expanded(
                child: _isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: tableWidth,
                            child: Column(
                              children: [
                                /// ---------------- ENTERPRISE HEADER ----------------
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 16),
                                  color: const Color(0xFF1F2937),
                                  child: const Row(
                                    children: [
                                      _HeaderCell('CUSTOMER ID', 140),
                                      _HeaderCell('CUSTOMER NAME', 180),
                                      _HeaderCell('LATEST ORDER', 180),
                                      _HeaderCell('STATUS', 140),
                                    ],
                                  ),
                                ),

                                /// ---------------- ROWS ----------------
                                Expanded(
                                  child: _customers.isEmpty
                                    ? const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(40.0),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.inventory_2_outlined,
                                                size: 64,
                                                color: Colors.grey,
                                              ),
                                              SizedBox(height: 16),
                                              Text(
                                                'No customers found',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              SizedBox(height: 8),
                                              Text(
                                                'Try adjusting your search or filters',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    : ListView.builder(
                                        itemCount: _customers.length,
                                        itemBuilder: (context, index) {
                                          final customer = _customers[index];
                                          final latest = customer['latest_order'] ?? {};

                                          return GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => ViewOrderScreen(
                                                    customerId: customer['customer_id'] ?? 'N/A',
                                                    customerName: customer['customer_name'] ?? 'Unknown',
                                                    email: customer['email'] ?? 'N/A',
                                                    phone: customer['phone'] ?? 'N/A',
                                                  ),
                                                ),
                                              );
                                            },
                                            child: _CustomerOrderRow(
                                              customerId: _formatCustomerId(customer['customer_id'] ?? 'N/A'),
                                              customerName: customer['customer_name'] ?? 'Unknown',
                                              latestOrderId: latest['order_id'] ?? 'N/A',
                                              latestDate: latest['date'] ?? 'N/A',
                                              latestStatus: latest['status'] ?? 'N/A',
                                            ),
                                          );
                                        },
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
              ),

              const SizedBox(height: 20),

              /// ---------------- PAGINATION ----------------
              if (!_isLoading && _customers.isNotEmpty) _buildPagination(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPagination() {
    final start = ((_page - 1) * _limit) + 1;
    final end = (_page * _limit).clamp(1, _totalCustomers);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Showing $start to $end of $_totalCustomers customers',
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 12),

        /// PAGE NUMBERS - Made scrollable horizontally
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _pageButton('Previous', _page > 1, () => _goToPage(_page - 1)),
              const SizedBox(width: 6),
              for (int i = 1; i <= totalPages; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    onTap: () => _goToPage(i),
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _page == i
                            ? Colors.blue.shade700
                            : Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$i',
                        style: TextStyle(
                          color:
                              _page == i ? Colors.white : Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 6),
              _pageButton('Next', _page < totalPages, () => _goToPage(_page + 1)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pageButton(String text, bool enabled, VoidCallback onTap) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: enabled ? Colors.white : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: enabled ? Colors.black87 : Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// ---------------------- HEADER CELL ----------------------
class _HeaderCell extends StatelessWidget {
  final String text;
  final double width;
  const _HeaderCell(this.text, this.width);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 0.8,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// ---------------------- CUSTOMER ROW ----------------------
class _CustomerOrderRow extends StatelessWidget {
  final String customerId;
  final String customerName;
  final String latestOrderId;
  final String latestDate;
  final String latestStatus;

  const _CustomerOrderRow({
    required this.customerId,
    required this.customerName,
    required this.latestOrderId,
    required this.latestDate,
    required this.latestStatus,
  });

  Color _statusColor(String s) {
    final status = s.toUpperCase();
    if (status.contains('PICKED')) return Colors.blue;
    if (status.contains('EXPRESS')) return Colors.purple;
    if (status.contains('PRELAUNDRY')) return Colors.orange;
    if (status.contains('POSTLAUNDRY')) return Colors.deepOrange;
    if (status.contains('DELIVERY')) return Colors.green;
    if (status.contains('DROPPED')) return Colors.red;
    if (status.contains('COMPLETED')) return Colors.teal;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(latestStatus);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        border:
            Border(bottom: BorderSide(color: Colors.grey.shade200, width: 0.8)),
      ),
      child: Row(
        children: [
          _cell(customerId, 140, FontWeight.w600),
          _cell(customerName, 180),
          _cell('$latestOrderId\n$latestDate', 180),
          SizedBox(
            width: 140,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: color.withOpacity(0.35)),
              ),
              child: Text(
                latestStatus,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(String text, double width, [FontWeight weight = FontWeight.w500]) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: weight,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }
}