
import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'view_single_order_screen.dart';

class ViewOrderScreen extends StatefulWidget {
  final String customerId;
  final String customerName;
  final String email;
  final String phone;

  const ViewOrderScreen({
    super.key,
    required this.customerId,
    required this.customerName,
    required this.email,
    required this.phone,
  });

  @override
  State<ViewOrderScreen> createState() => _ViewOrderScreenState();
}

class _ViewOrderScreenState extends State<ViewOrderScreen> {
  List<dynamic> _orderHistory = [];
  Map<String, dynamic> _customerDetails = {};
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchCustomerOrderHistory();
  }

  Future<void> _fetchCustomerOrderHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await http.get(
        Uri.parse('${base.baseUrl}/admin/customer/${widget.customerId}/orders'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            _customerDetails = data['customer'] ?? {};
            _orderHistory = data['order_history'] ?? [];
            _isLoading = false;
          });
        } else {
          throw Exception('Invalid API response: ${data['error']}');
        }
      } else {
        throw Exception('HTTP error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load order history. Error: $e';
        // Set fallback data
        _customerDetails = {
          'customer_id': widget.customerId,
          'customer_name': widget.customerName,
          'email': widget.email,
          'phone': widget.phone,
          'total_orders': 0,
        };
        _orderHistory = _getFallbackOrderHistory();
      });
    }
  }

  List<Map<String, dynamic>> _getFallbackOrderHistory() => [
        {
          'order_id': '#ORD-7245',
          'date': 'Oct 16, 2023',
          'items': '4 items',
          'total': '\£45.00',
          'status': 'Delivered',
        },
        {
          'order_id': '#ORD-7244',
          'date': 'Oct 10, 2023',
          'items': '3 items',
          'total': '\£32.50',
          'status': 'Processing',
        },
        {
          'order_id': '#ORD-7243',
          'date': 'Oct 05, 2023',
          'items': '5 items',
          'total': '\£57.25',
          'status': 'Pending',
        },
      ];

  Color _statusColor(String status) {
    final statusUpper = status.toUpperCase();
    if (statusUpper.contains('DELIVERED')) return Colors.green;
    if (statusUpper.contains('PROCESSING')) return Colors.orange;
    if (statusUpper.contains('PENDING')) return Colors.blue;
    if (statusUpper.contains('CANCELLED')) return Colors.red;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    // FIX: Handle null safety for totalOrders
    final totalOrders = _customerDetails['total_orders'] is int 
        ? _customerDetails['total_orders'] 
        : int.tryParse(_customerDetails['total_orders']?.toString() ?? '0') ?? _orderHistory.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2937),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Customer Order Details",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1F2937)),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_errorMessage.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange[700], size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage,
                              style: TextStyle(
                                color: Colors.orange[700],
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // ---------------- CUSTOMER DETAILS CARD ----------------
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: Colors.grey.shade100,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with icon
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1F2937).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.person_outline,
                                color: Color(0xFF1F2937),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              "Customer Information",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Customer Name with clear heading
                        _buildDetailRow(
                          icon: Icons.badge_outlined,
                          label: "CUSTOMER NAME",
                          value: _customerDetails['customer_name']?.toString() ?? 'Unknown Customer',
                          isPrimary: true,
                        ),

                        const SizedBox(height: 20),

                        // Customer ID
                        _buildDetailRow(
                          icon: Icons.fingerprint_outlined,
                          label: "CUSTOMER ID",
                          value: _customerDetails['customer_id']?.toString() ?? 'N/A',
                        ),

                        const SizedBox(height: 20),

                        // Contact Information
                        _buildDetailRow(
                          icon: Icons.email_outlined,
                          label: "EMAIL ADDRESS",
                          value: _customerDetails['email']?.toString() ?? "N/A",
                        ),

                        const SizedBox(height: 20),

                        _buildDetailRow(
                          icon: Icons.phone_outlined,
                          label: "PHONE NUMBER",
                          value: _customerDetails['phone']?.toString() ?? "N/A",
                        ),

                        const SizedBox(height: 20),

                        _buildDetailRow(
                          icon: Icons.shopping_bag_outlined,
                          label: "TOTAL ORDERS",
                          value: "$totalOrders",
                        ),

                        const SizedBox(height: 24),

                        // Latest Status Badge
                        if (_orderHistory.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: _statusColor(_orderHistory.first['status']?.toString() ?? 'N/A'),
                                  size: 18,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "LATEST ORDER STATUS",
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: _statusColor(_orderHistory.first['status']?.toString() ?? 'N/A').withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: _statusColor(_orderHistory.first['status']?.toString() ?? 'N/A').withOpacity(0.3),
                                          ),
                                        ),
                                        child: Text(
                                          _orderHistory.first['status']?.toString() ?? 'N/A',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: _statusColor(_orderHistory.first['status']?.toString() ?? 'N/A'),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ---------------- ORDER HISTORY SECTION ----------------
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: Colors.grey.shade100,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section Header
                        Container(
                          padding: const EdgeInsets.all(24),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1F2937).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.history_outlined,
                                  color: Color(0xFF1F2937),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                "Order History",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "$totalOrders orders",
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ---------------- TABLE ----------------
                        if (_orderHistory.isNotEmpty) ...[
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Container(
                              constraints: BoxConstraints(
                                minWidth: MediaQuery.of(context).size.width - 40,
                              ),
                              child: Column(
                                children: [
                                  // TABLE HEADER
                                  Container(
                                    color: const Color(0xFF1F2937),
                                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                                    child: const Row(
                                      children: [
                                        _HeaderCell("ORDER ID", 140),
                                        _HeaderCell("DATE", 120),
                                        _HeaderCell("ITEMS", 100),
                                        _HeaderCell("TOTAL", 120),
                                        _HeaderCell("STATUS", 140),
                                        _HeaderCell("", 40), // Action column
                                      ],
                                    ),
                                  ),

                                  // TABLE ROWS
                                  Column(
                                    children: _orderHistory.asMap().entries.map((entry) {
                                      final index = entry.key;
                                      final order = entry.value;
                                      final status = order["status"]?.toString() ?? 'N/A';
                                      final rowColor = _statusColor(status);

                                      return Container(
                                        decoration: BoxDecoration(
                                          color: index.isEven ? Colors.white : Colors.grey.shade50,
                                        ),
                                        child: GestureDetector(
                                          onTap: () {
                                            final orderId = order["order_id"]?.toString().replaceAll('#ORD-', '') ?? '';
                                            if (orderId.isNotEmpty) {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => ViewSingleOrderScreen(
                                                    orderId: orderId,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                                            child: Row(
                                              children: [
                                                _Cell(
                                                  order["order_id"]?.toString() ?? 'N/A', 
                                                  140,
                                                  FontWeight.w600,
                                                  Colors.blue.shade700,
                                                ),
                                                _Cell(order["date"]?.toString() ?? 'N/A', 120),
                                                _Cell(order["items"]?.toString() ?? 'N/A', 100),
                                                _Cell(
                                                  order["total"]?.toString() ?? 'N/A', 
                                                  120, 
                                                  FontWeight.w700,
                                                  Colors.green.shade700,
                                                ),

                                                // STATUS BADGE
                                                SizedBox(
                                                  width: 140,
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                    decoration: BoxDecoration(
                                                      color: rowColor.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(
                                                        color: rowColor.withOpacity(0.3),
                                                      ),
                                                    ),
                                                    alignment: Alignment.center,
                                                    child: Text(
                                                      status,
                                                      style: TextStyle(
                                                        color: rowColor,
                                                        fontWeight: FontWeight.w600,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ),

                                                // Action Icon
                                                SizedBox(
                                                  width: 40,
                                                  child: Icon(
                                                    Icons.arrow_forward_ios_rounded,
                                                    size: 14,
                                                    color: Colors.grey.shade400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          // Empty State
                          Container(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 64,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'No Order History',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'This customer has no previous orders',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  // ---------------- DETAIL ROW WIDGET ----------------
  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    bool isPrimary = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: isPrimary ? const Color(0xFF1F2937) : Colors.grey.shade600,
          size: 18,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: isPrimary ? 18 : 15,
                  fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w600,
                  color: isPrimary ? const Color(0xFF1F2937) : Colors.black87,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------- TABLE HEADER CELL ----------------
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
          color: Colors.white,
          letterSpacing: 0.7,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}

// ---------------- TABLE CONTENT CELL ----------------
class _Cell extends StatelessWidget {
  final String text;
  final double width;
  final FontWeight weight;
  final Color? color;

  const _Cell(this.text, this.width, [this.weight = FontWeight.w500, this.color]);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: weight,
          color: color ?? Colors.grey.shade800,
        ),
      ),
    );
  }
}