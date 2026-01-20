import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
class ManagerReportScreen extends StatefulWidget {
  @override
  _ManagerReportScreenState createState() => _ManagerReportScreenState();
}
class _ManagerReportScreenState extends State<ManagerReportScreen> {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _isLoading = false;
  Map<String, dynamic>? _reportData;
  String _errorMessage = '';
  final Color _primaryBlue = Color(0xFF2196F3);
  final Color _darkBlue = Color(0xFF1976D2);
  final Color _lightBlue = Color(0xFFE3F2FD);
  final Color _accentBlue = Color(0xFF42A5F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sales Report',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: _primaryBlue,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Date Selection Card
          _buildDateSelector(),
          
          // Generate Report Button
          _buildGenerateButton(),
          
          // Loading Indicator or Content
          Expanded(
            child: _isLoading
                ? _buildLoadingIndicator()
                : _reportData == null
                    ? _buildPlaceholder()
                    : _buildReportContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Card(
      margin: EdgeInsets.all(16),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Select Date Range',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _darkBlue,
              ),
            ),
         const  SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDateField(
                    'From Date',
                    _fromDate,
                    () => _selectFromDate(),
                  ),
                ),
               const SizedBox(width: 16),
                Expanded(
                  child: _buildDateField(
                    'To Date',
                    _toDate,
                    () => _selectToDate(),
                  ),
                ),
              ],
            ),
            // Debug info
            if (_reportData != null) ...[
              SizedBox(height: 16),
              const Text(
                'Data loaded successfully!',
                style: TextStyle(color: Colors.green, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateField(String label, DateTime? date, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _darkBlue,
            fontWeight: FontWeight.w500,
          ),
        ),
       const  SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 20, color: _primaryBlue),
              const  SizedBox(width: 8),
                Text(
                  date != null ? _dateFormat.format(date) : 'Select Date',
                  style: TextStyle(
                    color: date != null ? Colors.black87 : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _fromDate != null && _toDate != null && !_isLoading
              ? _generateReport
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryBlue,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child:const  Text(
            'Generate Report',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(_primaryBlue)),
         const  SizedBox(height: 16),
          Text(
            'Generating Report...',
            style: TextStyle(color: _darkBlue, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bar_chart, size: 64, color: Colors.grey.shade300),
         const SizedBox(height: 16),
         const Text(
            'Select date range and generate report',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
          if (_errorMessage.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child:  Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          ]
        ],
      ),
    );
  }

 Widget _buildReportContent() {
  if (_reportData == null || 
      _reportData!['summary'] == null || 
      _reportData!['orders'] == null) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.orange),
          SizedBox(height: 16),
          Text(
            'Invalid data structure received',
            style: TextStyle(color: Colors.orange, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            'Expected: summary and orders fields',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  return ListView(
    padding: const EdgeInsets.all(16),
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      _buildSummaryCard(),
      const SizedBox(height: 16),
      _buildManagersBreakdown(),
      const SizedBox(height: 16),
      _buildOrdersList(),
    ],
  );
}


  Widget _buildSummaryCard() {
    final summary = _reportData!['summary'];
    final grandTotal = (summary['grandTotal'] ?? 0).toDouble();
    final totalOrders = (summary['totalOrders'] ?? 0).toInt();
    return Card(
      color: _lightBlue,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _darkBlue,
              ),
            ),
           const  SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  'Total Revenue',
                  '\£${grandTotal.toStringAsFixed(2)}',
                  Icons.attach_money,
                ),
                _buildSummaryItem(
                  'Total Orders',
                  totalOrders.toString(),
                  Icons.shopping_basket,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _primaryBlue.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: _primaryBlue, size: 24),
        ),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _darkBlue,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildManagersBreakdown() {
  final managerBreakdown = _reportData!['summary']['managerBreakdown'] ?? {};

  if (managerBreakdown.isEmpty) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Laundry service Breakdown',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _darkBlue,
              ),
            ),
           const  SizedBox(height: 12),
           const Text('No manager data available for the selected period',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  final managerList = managerBreakdown.entries.toList();

  return Card(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Laundry service Breakdown',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _darkBlue,
            ),
          ),
         const  SizedBox(height: 12),

          // ✅ Only horizontal scroll now
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              children: [
                Container(
                  width: 700,
                  decoration: BoxDecoration(
                    color: _primaryBlue.withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                            flex: 3,
                            child: Text('Laundry Service Name',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _darkBlue))),
                        Expanded(
                            flex: 2,
                            child: Text('Revenue',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _darkBlue))),
                        Expanded(
                            flex: 2,
                            child: Text('Orders',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _darkBlue))),
                        Expanded(
                            flex: 2,
                            child: Text('Percentage',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _darkBlue))),
                      ],
                    ),
                  ),
                ),

                // Table rows
                ...managerList.asMap().entries.map((entry) {
                  final index = entry.key;
                  final managerEntry = entry.value;
                  final manager = managerEntry.key;
                  final data = managerEntry.value;

                  final totalAmount = (data['totalAmount'] ?? 0).toDouble();
                  final totalOrders = (data['totalOrders'] ?? 0).toInt();
                  final percentage = (data['percentage'] ?? '0.00').toString();

                  return Container(
                    width: 700,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade200,
                          width: index == managerList.length - 1 ? 0 : 1,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      _primaryBlue.withOpacity(0.1),
                                  radius: 16,
                                  child: Icon(Icons.person,
                                      color: _primaryBlue, size: 16),
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    manager,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '\£${totalAmount.toStringAsFixed(2)}',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              totalOrders.toString(),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '$percentage%',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: _primaryBlue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}


Widget _buildOrdersList() {
  final orders = _reportData!['orders'] ?? [];

  if (orders.isEmpty) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invoice Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _darkBlue,
              ),
            ),
        const    SizedBox(height: 12),
            const Text(
              'No orders found for the selected period',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  return Card(
    elevation: 3,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Row(
            children: [
              Text(
                'Invoice Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _darkBlue,
                ),
              ),
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${orders.length} orders',
                  style: TextStyle(
                    color: _primaryBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),

          // Horizontal scroll only
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              width: 1000, // Increased width to accommodate new column
              child: Column(
                children: [
                  // Table Header
                  Container(
                    decoration: BoxDecoration(
                      color: _primaryBlue.withOpacity(0.1),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text('Order ID', style: _headerStyle()),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text('Customer', style: _headerStyle()),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Items',
                              textAlign: TextAlign.center,
                              style: _headerStyle(),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text('Manager', style: _headerStyle()),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Amount',
                              textAlign: TextAlign.right,
                              style: _headerStyle(),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Date',
                              textAlign: TextAlign.center,
                              style: _headerStyle(),
                            ),
                          ),
                          // New Status Column
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Status',
                              textAlign: TextAlign.center,
                              style: _headerStyle(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Table Rows
                  ...orders.asMap().entries.map((entry) {
                    final index = entry.key;
                    final order = entry.value;
                    final orderId = order['orderId'] ?? 'N/A';
                    final customerName = order['customerName'] ?? 'Unknown';
                    final orderAmount = (order['orderAmount'] ?? 0).toDouble();
                    final numberOfItems = (order['numberOfItems'] ?? 0).toInt();
                    final managerName = order['managerName'] ?? 'Unassigned';
                    final orderDate = order['orderDate'] != null
                        ? DateTime.parse(order['orderDate']).toLocal()
                        : DateTime.now();
                    final orderStatus = order['orderStatus'] ?? 'Unknown';

                    return Container(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.grey.shade200,
                            width: index == orders.length - 1 ? 0 : 1,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                '#$orderId',
                                style: _rowStyle(),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                customerName,
                                overflow: TextOverflow.ellipsis,
                                style: _rowStyle(),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                numberOfItems.toString(),
                                textAlign: TextAlign.center,
                                style: _rowStyle(),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                managerName,
                                overflow: TextOverflow.ellipsis,
                                style: _rowStyle(),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                '\$${orderAmount.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: _rowStyle().copyWith(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                DateFormat('MMM dd').format(orderDate),
                                textAlign: TextAlign.center,
                                style: _rowStyle().copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                            // New Status Column Data
                            Expanded(
                              flex: 2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(orderStatus),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _getStatusText(orderStatus),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// Helper method to get status color
Color _getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'completed':
    case 'delivered':
    case 'dropped':
      return Colors.green;
    case 'in progress':
    case 'picked':
      return Colors.orange;
    case 'pending':
    case 'new':
      return Colors.blue;
    case 'cancelled':
    case 'rejected':
      return Colors.red;
    default:
      return Colors.grey;
  }
}

// Helper method to format status text
String _getStatusText(String status) {
  // Convert to title case and remove underscores
  if (status.isEmpty || status.toLowerCase() == 'null') return 'pending';
  
  return status
      .toLowerCase()
      .split('_')
      .map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '')
      .join(' ');
}


TextStyle _headerStyle() => TextStyle(
  fontWeight: FontWeight.bold,
  color: _darkBlue,
);

TextStyle _rowStyle() => const TextStyle(
  fontWeight: FontWeight.w500,
  color: Colors.black87,
);


  Future<void> _selectFromDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _fromDate) {
      setState(() {
        _fromDate = picked;
        // Clear previous data when dates change
        _reportData = null;
        _errorMessage = '';
      });
    }
  }

  Future<void> _selectToDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _toDate) {
      setState(() {
        _toDate = picked;
        // Clear previous data when dates change
        _reportData = null;
        _errorMessage = '';
      });
    }
  }

  Future<void> _generateReport() async {
    if (_fromDate == null || _toDate == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _reportData = null; // Clear previous data
    });

    try {
      final fromDateStr = _dateFormat.format(_fromDate!);
      final toDateStr = _dateFormat.format(_toDate!);
      final url = '${base.baseUrl}/admin/managerReportSimple?fromDate=$fromDateStr&toDate=$toDateStr';
      print('Making API call to: $url');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(Duration(seconds: 30));
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Check if the API returned success
        if (data['success'] == true) {
          setState(() {
            _reportData = data;
          });
        } else {
          setState(() {
            _errorMessage = data['error'] ?? 'API returned unsuccessful response';
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to load report: ${response.statusCode} - ${response.reasonPhrase}';
        });
      }
    } catch (e) {
      print('Error details: $e');
      setState(() {
        _errorMessage = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}