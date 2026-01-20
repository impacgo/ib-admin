// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;
// // import 'dart:convert';
// // import 'package:intl/intl.dart';

// // class ViewInvoiceScreen extends StatefulWidget {
// //   final String orderId;

// //   const ViewInvoiceScreen({super.key, required this.orderId});

// //   @override
// //   State<ViewInvoiceScreen> createState() => _ViewInvoiceScreenState();
// // }

// // class _ViewInvoiceScreenState extends State<ViewInvoiceScreen> {
// //   bool _isEditing = false;
// //   bool _isLoading = true;
// //   bool _isUpdating = false;
// //   String _errorMessage = '';

// //   final NumberFormat _currency = NumberFormat.currency(symbol: "£", decimalDigits: 2);

// //   Map<String, dynamic> _invoiceData = {};
// //   List<dynamic> _orderItems = [];

// //   // Controllers for editable fields
// //   late TextEditingController _serviceFeeController;
// //   late TextEditingController _taxController;
// //   late TextEditingController _deliveryFeeController;
// //   late TextEditingController _driverTipController;
// //   late TextEditingController _statusController;
// //   late TextEditingController _paymentLinkController;

// //   // Controllers for order items
// //   List<Map<String, TextEditingController>> _itemControllers = [];

// //   @override
// //   void initState() {
// //     super.initState();
// //     _initializeControllers();
// //     _fetchInvoiceDetails();
// //   }

// //   void _initializeControllers() {
// //     _serviceFeeController = TextEditingController();
// //     _taxController = TextEditingController();
// //     _deliveryFeeController = TextEditingController();
// //     _driverTipController = TextEditingController();
// //     _statusController = TextEditingController();
// //     _paymentLinkController = TextEditingController();
// //   }

// //   Future<void> _fetchInvoiceDetails() async {
// //     setState(() {
// //       _isLoading = true;
// //       _errorMessage = '';
// //     });

// //     try {
// //       final response = await http.get(
// //         Uri.parse('${base.baseUrl}/admin/invoice/${widget.orderId}'),
// //       );

// //       if (response.statusCode == 200) {
// //         final data = json.decode(response.body);
// //         if (data['success'] == true) {
// //           setState(() {
// //             _invoiceData = data['data'] ?? {};
// //             _orderItems = _invoiceData['order_items'] ?? [];
// //             _updateControllersWithApiData();
// //             _isLoading = false;
// //           });
// //         } else {
// //           throw Exception('Invalid API response: ${data['error']}');
// //         }
// //       } else {
// //         throw Exception('HTTP error ${response.statusCode}: ${response.body}');
// //       }
// //     } catch (e) {
// //       setState(() {
// //         _isLoading = false;
// //         _errorMessage = 'Failed to load invoice details. Error: $e';
// //       });
// //     }
// //   }

// //   void _updateControllersWithApiData() {
// //     // Handle null values by providing defaults
// //     _serviceFeeController.text = (_invoiceData['service_fee'] ?? 0).toString();
// //     _taxController.text = (_invoiceData['tax'] ?? 0).toString();
// //     _deliveryFeeController.text = (_invoiceData['delivery_fee'] ?? 0).toString();
// //     _driverTipController.text = (_invoiceData['driver_tip'] ?? 0).toString();
// //     _statusController.text = _invoiceData['status']?.toString() ?? 'pending';
// //     _paymentLinkController.text = _invoiceData['payment_link']?.toString() ?? '';

// //     // Initialize item controllers with null safety
// //     _itemControllers.clear();
// //     for (var item in _orderItems) {
// //       _itemControllers.add({
// //         'quantity': TextEditingController(text: (item['quantity'] ?? 1).toString()),
// //         'price_at_purchase': TextEditingController(text: (item['price_at_purchase'] ?? 0).toString()),
// //         'post_pass': TextEditingController(text: (item['post_pass'] ?? '').toString()),
// //         'pass': TextEditingController(text: (item['pass'] ?? '').toString()),
// //       });
// //     }
// //   }

// //   Future<void> _updateInvoice() async {
// //     setState(() {
// //       _isUpdating = true;
// //     });

// //     try {
// //       // Prepare order items data with null safety
// //       List<Map<String, dynamic>> updatedOrderItems = [];
// //       for (int i = 0; i < _orderItems.length; i++) {
// //         final item = _orderItems[i];
// //         final controllers = _itemControllers[i];
        
// //         updatedOrderItems.add({
// //           'order_item_id': item['order_item_id'],
// //           'quantity': int.tryParse(controllers['quantity']!.text) ?? item['quantity'] ?? 1,
// //           'price_at_purchase': double.tryParse(controllers['price_at_purchase']!.text) ?? item['price_at_purchase'] ?? 0.0,
// //           'post_pass': controllers['post_pass']!.text.isNotEmpty ? controllers['post_pass']!.text : null,
// //           'pass': controllers['pass']!.text.isNotEmpty ? controllers['pass']!.text : null,
// //         });
// //       }

// //       final response = await http.put(
// //         Uri.parse('${base.baseUrl}/admin/invoice/${widget.orderId}'),
// //         headers: {'Content-Type': 'application/json'},
// //         body: json.encode({
// //           'service_fee': double.tryParse(_serviceFeeController.text) ?? 0.0,
// //           'tax': double.tryParse(_taxController.text) ?? 0.0,
// //           'delivery_fee': double.tryParse(_deliveryFeeController.text) ?? 0.0,
// //           'driver_tip': double.tryParse(_driverTipController.text) ?? 0.0,
// //           'status': _statusController.text.isNotEmpty ? _statusController.text : 'pending',
// //           'payment_link': _paymentLinkController.text.isNotEmpty ? _paymentLinkController.text : null,
// //           'order_items': updatedOrderItems,
// //         }),
// //       );

// //       if (response.statusCode == 200) {
// //         final data = json.decode(response.body);
// //         if (data['success'] == true) {
// //           if (mounted) {
// //             ScaffoldMessenger.of(context).showSnackBar(
// //               const SnackBar(content: Text('Invoice updated successfully!')),
// //             );
// //             setState(() {
// //               _isEditing = false;
// //               _invoiceData = data['data'] ?? {};
// //               _orderItems = _invoiceData['order_items'] ?? [];
// //               _updateControllersWithApiData();
// //             });
// //           }
// //         } else {
// //           throw Exception('Failed to update invoice: ${data['error']}');
// //         }
// //       } else {
// //         throw Exception('HTTP error ${response.statusCode}: ${response.body}');
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('Failed to update invoice: $e')),
// //         );
// //       }
// //     } finally {
// //       setState(() {
// //         _isUpdating = false;
// //       });
// //     }
// //   }

// //   double get _subtotal {
// //     double subtotal = 0;
// //     for (int i = 0; i < _orderItems.length; i++) {
// //       final item = _orderItems[i];
// //       final controllers = _itemControllers[i];
      
// //       final quantity = int.tryParse(controllers['quantity']!.text) ?? item['quantity'] ?? 1;
// //       final price = double.tryParse(controllers['price_at_purchase']!.text) ?? item['price_at_purchase'] ?? 0.0;
// //       subtotal += quantity * price;
// //     }
// //     return subtotal;
// //   }

// //   double get _totalAmount {
// //     final serviceFee = double.tryParse(_serviceFeeController.text) ?? 0.0;
// //     final tax = double.tryParse(_taxController.text) ?? 0.0;
// //     final deliveryFee = double.tryParse(_deliveryFeeController.text) ?? 0.0;
// //     final driverTip = double.tryParse(_driverTipController.text) ?? 0.0;
// //     return _subtotal + serviceFee + tax + deliveryFee + driverTip;
// //   }

// //   String _formatDate(String? dateString) {
// //     if (dateString == null) return 'N/A';
// //     try {
// //       final date = DateTime.parse(dateString);
// //       return DateFormat('MMM dd, yyyy').format(date);
// //     } catch (e) {
// //       return 'Invalid Date';
// //     }
// //   }

// //   Widget _buildEditableField(String label, TextEditingController controller, {bool isNumber = false}) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey)),
// //         const SizedBox(height: 6),
// //         TextField(
// //           controller: controller,
// //           readOnly: !_isEditing,
// //           keyboardType: isNumber ? TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
// //           decoration: InputDecoration(
// //             isDense: true,
// //             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
// //             filled: true,
// //             fillColor: _isEditing ? Colors.white : Colors.grey.shade100,
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildItemCard(int index) {
// //     final item = _orderItems[index];
// //     final controllers = _itemControllers[index];

// //     return Card(
// //       margin: const EdgeInsets.only(bottom: 12),
// //       child: Padding(
// //         padding: const EdgeInsets.all(16),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Row(
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     item['product_name']?.toString() ?? 'Unknown Product',
// //                     style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
// //                   ),
// //                 ),
// //                 if (item['emoji'] != null) ...[
// //                   const SizedBox(width: 8),
// //                   Text(item['emoji'].toString()),
// //                 ],
// //               ],
// //             ),
// //             if (item['size'] != null || item['material'] != null) ...[
// //               const SizedBox(height: 4),
// //               Text(
// //                 [item['size'], item['material'], item['treatment']].where((e) => e != null).join(' • '),
// //                 style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
// //               ),
// //             ],
// //             const SizedBox(height: 12),
// //             Row(
// //               children: [
// //                 Expanded(
// //                   child: _buildEditableField('Quantity', controllers['quantity']!, isNumber: true),
// //                 ),
// //                 const SizedBox(width: 12),
// //                 Expanded(
// //                   child: _buildEditableField('Price', controllers['price_at_purchase']!, isNumber: true),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 12),
// //             Row(
// //               children: [
// //                 Expanded(
// //                   child: _buildEditableField('Post Pass', controllers['post_pass']!),
// //                 ),
// //                 const SizedBox(width: 12),
// //                 Expanded(
// //                   child: _buildEditableField('Pass', controllers['pass']!),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 8),
// //             Align(
// //               alignment: Alignment.centerRight,
// //               child: Text(
// //                 'Item Total: £${((int.tryParse(controllers['quantity']!.text) ?? 1) * (double.tryParse(controllers['price_at_purchase']!.text) ?? 0.0)).toStringAsFixed(2)}',
// //                 style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF6F8FA),
// //       appBar: AppBar(
// //         backgroundColor: const Color(0xFF1F2937),
// //         elevation: 0,
// //         title: const Text("Invoice Details", style: TextStyle(color: Colors.white)),
// //         leading: IconButton(
// //           icon: const Icon(Icons.arrow_back, color: Colors.white),
// //           onPressed: () => Navigator.pop(context),
// //         ),
// //         actions: [
// //           if (!_isLoading) ...[
// //             IconButton(
// //               icon: Icon(_isEditing ? Icons.close : Icons.edit, color: Colors.white),
// //               onPressed: _isUpdating ? null : () {
// //                 setState(() {
// //                   _isEditing = !_isEditing;
// //                   if (!_isEditing) {
// //                     // Reset controllers if canceling edit
// //                     _updateControllersWithApiData();
// //                   }
// //                 });
// //               },
// //             ),
// //             if (_isEditing) ...[
// //               IconButton(
// //                 icon: _isUpdating 
// //                     ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
// //                     : const Icon(Icons.save, color: Colors.white),
// //                 onPressed: _isUpdating ? null : _updateInvoice,
// //               ),
// //             ],
// //           ],
// //         ],
// //       ),
// //       body: _isLoading
// //           ? const Center(child: CircularProgressIndicator())
// //           : SingleChildScrollView(
// //               padding: const EdgeInsets.all(20),
// //               child: Column(
// //                 children: [
// //                   if (_errorMessage.isNotEmpty) ...[
// //                     Container(
// //                       padding: const EdgeInsets.all(12),
// //                       margin: const EdgeInsets.only(bottom: 16),
// //                       decoration: BoxDecoration(
// //                         color: Colors.orange[50],
// //                         borderRadius: BorderRadius.circular(8),
// //                         border: Border.all(color: Colors.orange),
// //                       ),
// //                       child: Text(
// //                         _errorMessage,
// //                         style: const TextStyle(color: Colors.orange),
// //                       ),
// //                     ),
// //                   ],

// //                   // Invoice Header
// //                   Card(
// //                     child: Padding(
// //                       padding: const EdgeInsets.all(20),
// //                       child: Column(
// //                         children: [
// //                           Row(
// //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                             children: [
// //                               Column(
// //                                 crossAxisAlignment: CrossAxisAlignment.start,
// //                                 children: [
// //                                   const Text("INVOICE", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
// //                                   Text("Order #${_invoiceData['order_id'] ?? 'N/A'}", style: const TextStyle(fontSize: 14, color: Colors.grey)),
// //                                 ],
// //                               ),
// //                               Column(
// //                                 crossAxisAlignment: CrossAxisAlignment.end,
// //                                 children: [
// //                                   Text(_formatDate(_invoiceData['invoice_date']?.toString()), style: const TextStyle(fontSize: 14)),
// //                                   Text("Invoice #${_invoiceData['invoice_id'] ?? 'N/A'}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
// //                                 ],
// //                               ),
// //                             ],
// //                           ),
// //                           const SizedBox(height: 16),
// //                           Row(
// //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                             children: [
// //                               const Text("Status:", style: TextStyle(fontWeight: FontWeight.w500)),
// //                               Container(
// //                                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
// //                                 decoration: BoxDecoration(
// //                                   color: _getStatusColor(_invoiceData['status']?.toString()),
// //                                   borderRadius: BorderRadius.circular(12),
// //                                 ),
// //                                 child: _isEditing
// //                                     ? SizedBox(
// //                                         width: 120,
// //                                         child: TextField(
// //                                           controller: _statusController,
// //                                           decoration: const InputDecoration(
// //                                             isDense: true,
// //                                             border: InputBorder.none,
// //                                             contentPadding: EdgeInsets.zero,
// //                                           ),
// //                                           style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
// //                                         ),
// //                                       )
// //                                     : Text(
// //                                         (_invoiceData['status']?.toString().toUpperCase() ?? 'PENDING'),
// //                                         style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
// //                                       ),
// //                               ),
// //                             ],
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),

// //                   const SizedBox(height: 20),

// //                   // Order Items
// //                   Card(
// //                     child: Padding(
// //                       padding: const EdgeInsets.all(20),
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           const Text("Order Items", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                           const SizedBox(height: 16),
// //                           if (_orderItems.isEmpty)
// //                             const Padding(
// //                               padding: EdgeInsets.all(16.0),
// //                               child: Text('No items found', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
// //                             )
// //                           else
// //                             ...List.generate(_orderItems.length, _buildItemCard),
// //                         ],
// //                       ),
// //                     ),
// //                   ),

// //                   const SizedBox(height: 20),

// //                   // Charges Section
// //                   Card(
// //                     child: Padding(
// //                       padding: const EdgeInsets.all(20),
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           const Text("Charges", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                           const SizedBox(height: 16),
// //                           Row(
// //                             children: [
// //                               Expanded(child: _buildEditableField('Service Fee', _serviceFeeController, isNumber: true)),
// //                               const SizedBox(width: 12),
// //                               Expanded(child: _buildEditableField('Tax', _taxController, isNumber: true)),
// //                             ],
// //                           ),
// //                           const SizedBox(height: 12),
// //                           Row(
// //                             children: [
// //                               Expanded(child: _buildEditableField('Delivery Fee', _deliveryFeeController, isNumber: true)),
// //                               const SizedBox(width: 12),
// //                               Expanded(child: _buildEditableField('Driver Tip', _driverTipController, isNumber: true)),
// //                             ],
// //                           ),
// //                           const SizedBox(height: 12),
// //                           _buildEditableField('Payment Link', _paymentLinkController),
// //                         ],
// //                       ),
// //                     ),
// //                   ),

// //                   const SizedBox(height: 20),

// //                   // Invoice Summary
// //                   Card(
// //                     child: Padding(
// //                       padding: const EdgeInsets.all(20),
// //                       child: Column(
// //                         children: [
// //                           const Text("Invoice Summary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                           const SizedBox(height: 16),
// //                           _buildSummaryRow("Subtotal", _subtotal),
// //                           _buildSummaryRow("Service Fee", double.tryParse(_serviceFeeController.text) ?? 0.0),
// //                           _buildSummaryRow("Tax", double.tryParse(_taxController.text) ?? 0.0),
// //                           _buildSummaryRow("Delivery Fee", double.tryParse(_deliveryFeeController.text) ?? 0.0),
// //                           _buildSummaryRow("Driver Tip", double.tryParse(_driverTipController.text) ?? 0.0),
// //                           const Divider(height: 20),
// //                           _buildSummaryRow("TOTAL", _totalAmount, isTotal: true),
// //                         ],
// //                       ),
// //                     ),
// //                   ),

// //                   const SizedBox(height: 30),
// //                 ],
// //               ),
// //             ),
// //     );
// //   }

// //   Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 6),
// //       child: Row(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         children: [
// //           Text(
// //             label,
// //             style: TextStyle(
// //               fontSize: isTotal ? 16 : 14,
// //               fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
// //               color: isTotal ? Colors.black : Colors.grey.shade700,
// //             ),
// //           ),
// //           Text(
// //             _currency.format(amount),
// //             style: TextStyle(
// //               fontSize: isTotal ? 18 : 14,
// //               fontWeight: FontWeight.bold,
// //               color: isTotal ? Colors.green.shade700 : Colors.black,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Color _getStatusColor(String? status) {
// //     final statusLower = status?.toLowerCase() ?? 'pending';
// //     switch (statusLower) {
// //       case 'paid':
// //         return Colors.green;
// //       case 'pending':
// //         return Colors.orange;
// //       case 'overdue':
// //         return Colors.red;
// //       case 'cancelled':
// //         return Colors.grey;
// //       default:
// //         return Colors.blue;
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     _serviceFeeController.dispose();
// //     _taxController.dispose();
// //     _deliveryFeeController.dispose();
// //     _driverTipController.dispose();
// //     _statusController.dispose();
// //     _paymentLinkController.dispose();
    
// //     for (var controllers in _itemControllers) {
// //       controllers.values.forEach((controller) => controller.dispose());
// //     }
    
// //     super.dispose();
// //   }
// // }
// import 'package:IBadmin/bussiness/commonbaseurl.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:intl/intl.dart';

// class ViewInvoiceScreen extends StatefulWidget {
//   final String orderId;

//   const ViewInvoiceScreen({super.key, required this.orderId});

//   @override
//   State<ViewInvoiceScreen> createState() => _ViewInvoiceScreenState();
// }

// class _ViewInvoiceScreenState extends State<ViewInvoiceScreen> {
//   bool _isEditing = false;
//   bool _isLoading = true;
//   bool _isUpdating = false;
//   String _errorMessage = '';

//   final NumberFormat _currency = NumberFormat.currency(symbol: "₹", decimalDigits: 2);

//   Map<String, dynamic> _invoiceData = {};
//   List<dynamic> _orderItems = [];

//   late TextEditingController _serviceFeeController;
//   late TextEditingController _taxController;
//   late TextEditingController _deliveryFeeController;
//   late TextEditingController _driverTipController;
//   late TextEditingController _statusController;
//   late TextEditingController _paymentLinkController;

//   List<Map<String, TextEditingController>> _itemControllers = [];

//   @override
//   void initState() {
//     super.initState();
//     _initializeControllers();
//     _fetchInvoiceDetails();
//   }

//   void _initializeControllers() {
//     _serviceFeeController = TextEditingController();
//     _taxController = TextEditingController();
//     _deliveryFeeController = TextEditingController();
//     _driverTipController = TextEditingController();
//     _statusController = TextEditingController();
//     _paymentLinkController = TextEditingController();
//   }

//   Future<void> _fetchInvoiceDetails() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = '';
//     });

//     try {
//       final response = await http.get(
//         Uri.parse('${base.baseUrl}/admin/invoice/${widget.orderId}'),
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['success'] == true) {
//           setState(() {
//             _invoiceData = data['data'] ?? {};
//             _orderItems = _invoiceData['order_items'] ?? [];
//             _updateControllersWithApiData();
//             _isLoading = false;
//           });
//         } else {
//           throw Exception('Invalid API response: ${data['error']}');
//         }
//       } else {
//         throw Exception('HTTP error ${response.statusCode}: ${response.body}');
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = 'Failed to load invoice details. Error: $e';
//       });
//     }
//   }

//   void _updateControllersWithApiData() {
//     _serviceFeeController.text = (_invoiceData['service_fee'] ?? 0).toString();
//     _taxController.text = (_invoiceData['tax'] ?? 0).toString();
//     _deliveryFeeController.text = (_invoiceData['delivery_fee'] ?? 0).toString();
//     _driverTipController.text = (_invoiceData['driver_tip'] ?? 0).toString();
//     _statusController.text = _invoiceData['status']?.toString() ?? 'pending';
//     _paymentLinkController.text = _invoiceData['payment_link']?.toString() ?? '';

//     _itemControllers.clear();
//     for (var item in _orderItems) {
//       _itemControllers.add({
//         'quantity': TextEditingController(text: (item['quantity'] ?? 1).toString()),
//         'price_at_purchase': TextEditingController(text: (item['price_at_purchase'] ?? 0).toString()),
//         'post_pass': TextEditingController(text: (item['post_pass'] ?? '').toString()),
//         'pass': TextEditingController(text: (item['pass'] ?? '').toString()),
//       });
//     }
//   }

//   Future<void> _updateInvoice() async {
//     setState(() {
//       _isUpdating = true;
//     });

//     try {
//       List<Map<String, dynamic>> updatedOrderItems = [];
//       for (int i = 0; i < _orderItems.length; i++) {
//         final item = _orderItems[i];
//         final controllers = _itemControllers[i];

//         updatedOrderItems.add({
//           'order_item_id': item['order_item_id'],
//           'quantity': int.tryParse(controllers['quantity']!.text) ?? item['quantity'] ?? 1,
//           'price_at_purchase': double.tryParse(controllers['price_at_purchase']!.text) ??
//               item['price_at_purchase'] ??
//               0.0,
//           'post_pass': controllers['post_pass']!.text.isNotEmpty
//               ? controllers['post_pass']!.text
//               : null,
//           'pass': controllers['pass']!.text.isNotEmpty ? controllers['pass']!.text : null,
//         });
//       }

//       final response = await http.put(
//         Uri.parse('${base.baseUrl}/admin/invoice/${widget.orderId}'),
//         headers: {'Content-Type': 'application/json'},
//         body: json.encode({
//           'service_fee': double.tryParse(_serviceFeeController.text) ?? 0.0,
//           'tax': double.tryParse(_taxController.text) ?? 0.0,
//           'delivery_fee': double.tryParse(_deliveryFeeController.text) ?? 0.0,
//           'driver_tip': double.tryParse(_driverTipController.text) ?? 0.0,
//           'status': _statusController.text,
//           'payment_link': _paymentLinkController.text,
//           'order_items': updatedOrderItems,
//         }),
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);

//         if (data['success'] == true) {
//           // 🔥 AUTO-SEND INVOICE TO CUSTOMER
//           try {
//             final sendResponse = await http.post(
//               Uri.parse("${base.baseUrl}/send_invoice_to_customer"),
//               headers: {"Content-Type": "application/json"},
//               body: jsonEncode({"order_id": widget.orderId}),
//             );

//             if (sendResponse.statusCode == 200) {
//               print("Invoice sent to customer successfully");
//             } else {
//               print("Failed to send invoice: ${sendResponse.body}");
//             }
//           } catch (e) {
//             print("Error calling send invoice API: $e");
//           }

//           if (mounted) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('Invoice updated and sent!')),
//             );
//             setState(() {
//               _isEditing = false;
//               _invoiceData = data['data'] ?? {};
//               _orderItems = _invoiceData['order_items'] ?? [];
//               _updateControllersWithApiData();
//             });
//           }
//         } else {
//           throw Exception('Failed to update invoice: ${data['error']}');
//         }
//       } else {
//         throw Exception('HTTP error ${response.statusCode}: ${response.body}');
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to update invoice: $e')),
//         );
//       }
//     } finally {
//       setState(() {
//         _isUpdating = false;
//       });
//     }
//   }

//   double get _subtotal {
//     double subtotal = 0;
//     for (int i = 0; i < _orderItems.length; i++) {
//       final item = _orderItems[i];
//       final controllers = _itemControllers[i];

//       final quantity = int.tryParse(controllers['quantity']!.text) ?? item['quantity'] ?? 1;
//       final price = double.tryParse(controllers['price_at_purchase']!.text) ??
//           item['price_at_purchase'] ??
//           0.0;
//       subtotal += quantity * price;
//     }
//     return subtotal;
//   }

//   double get _totalAmount {
//     final serviceFee = double.tryParse(_serviceFeeController.text) ?? 0.0;
//     final tax = double.tryParse(_taxController.text) ?? 0.0;
//     final deliveryFee = double.tryParse(_deliveryFeeController.text) ?? 0.0;
//     final driverTip = double.tryParse(_driverTipController.text) ?? 0.0;
//     return _subtotal + serviceFee + tax + deliveryFee + driverTip;
//   }

//   String _formatDate(String? dateString) {
//     if (dateString == null) return 'N/A';
//     try {
//       final date = DateTime.parse(dateString);
//       return DateFormat('MMM dd, yyyy').format(date);
//     } catch (e) {
//       return 'Invalid Date';
//     }
//   }

//   Widget _buildEditableField(String label, TextEditingController controller,
//       {bool isNumber = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label,
//             style: const TextStyle(
//                 fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey)),
//         const SizedBox(height: 6),
//         TextField(
//           controller: controller,
//           readOnly: !_isEditing,
//           keyboardType:
//               isNumber ? TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
//           decoration: InputDecoration(
//             isDense: true,
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             filled: true,
//             fillColor: _isEditing ? Colors.white : Colors.grey.shade100,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildItemCard(int index) {
//     final item = _orderItems[index];
//     final controllers = _itemControllers[index];

//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     item['product_name']?.toString() ?? 'Unknown Product',
//                     style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 if (item['emoji'] != null) ...[
//                   const SizedBox(width: 8),
//                   Text(item['emoji'].toString()),
//                 ],
//               ],
//             ),
//             if (item['size'] != null || item['material'] != null) ...[
//               const SizedBox(height: 4),
//               Text(
//                 [item['size'], item['material'], item['treatment']]
//                     .where((e) => e != null)
//                     .join(' • '),
//                 style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//               ),
//             ],
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//                   child: _buildEditableField('Quantity', controllers['quantity']!,
//                       isNumber: true),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: _buildEditableField('Price', controllers['price_at_purchase']!,
//                       isNumber: true),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(child: _buildEditableField('Post Pass', controllers['post_pass']!)),
//                 const SizedBox(width: 12),
//                 Expanded(child: _buildEditableField('Pass', controllers['pass']!)),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Align(
//               alignment: Alignment.centerRight,
//               child: Text(
//                 'Item Total: ₹${((int.tryParse(controllers['quantity']!.text) ?? 1) *
//                         (double.tryParse(controllers['price_at_purchase']!.text) ?? 0.0))
//                     .toStringAsFixed(2)}',
//                 style: const TextStyle(
//                     fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF6F8FA),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF1F2937),
//         elevation: 0,
//         title: const Text("Invoice Details", style: TextStyle(color: Colors.white)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           if (!_isLoading) ...[
//             IconButton(
//               icon: Icon(_isEditing ? Icons.close : Icons.edit, color: Colors.white),
//               onPressed: _isUpdating
//                   ? null
//                   : () {
//                       setState(() {
//                         _isEditing = !_isEditing;
//                         if (!_isEditing) {
//                           _updateControllersWithApiData();
//                         }
//                       });
//                     },
//             ),
//             if (_isEditing) ...[
//               IconButton(
//                 icon: _isUpdating
//                     ? const SizedBox(
//                         width: 18,
//                         height: 18,
//                         child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
//                       )
//                     : const Icon(Icons.save, color: Colors.white),
//                 onPressed: _isUpdating ? null : _updateInvoice,
//               ),
//             ],
//           ],
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 children: [
//                   if (_errorMessage.isNotEmpty) ...[
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       margin: const EdgeInsets.only(bottom: 16),
//                       decoration: BoxDecoration(
//                         color: Colors.orange[50],
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.orange),
//                       ),
//                       child: Text(
//                         _errorMessage,
//                         style: const TextStyle(color: Colors.orange),
//                       ),
//                     ),
//                   ],

//                   Card(
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const Text("INVOICE",
//                                       style: TextStyle(
//                                           fontSize: 24, fontWeight: FontWeight.bold)),
//                                   Text("Order #${_invoiceData['order_id'] ?? 'N/A'}",
//                                       style: const TextStyle(fontSize: 14, color: Colors.grey)),
//                                 ],
//                               ),
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.end,
//                                 children: [
//                                   Text(_formatDate(_invoiceData['invoice_date']?.toString()),
//                                       style: const TextStyle(fontSize: 14)),
//                                   Text("Invoice #${_invoiceData['invoice_id'] ?? 'N/A'}",
//                                       style:
//                                           const TextStyle(fontSize: 12, color: Colors.grey)),
//                                 ],
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               const Text("Status:",
//                                   style: TextStyle(fontWeight: FontWeight.w500)),
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                     horizontal: 12, vertical: 4),
//                                 decoration: BoxDecoration(
//                                   color:
//                                       _getStatusColor(_invoiceData['status']?.toString()),
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: Text(
//                                   (_invoiceData['status']?.toString().toUpperCase() ??
//                                       'PENDING'),
//                                   style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 12,
//                                       fontWeight: FontWeight.bold),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 20),

//                   Card(
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text("Order Items",
//                               style:
//                                   TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                           const SizedBox(height: 16),
//                           if (_orderItems.isEmpty)
//                             const Padding(
//                               padding: EdgeInsets.all(16.0),
//                               child: Text('No items found',
//                                   style: TextStyle(
//                                       color: Colors.grey,
//                                       fontStyle: FontStyle.italic)),
//                             )
//                           else
//                             ...List.generate(_orderItems.length, _buildItemCard),
//                         ],
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 20),

//                   Card(
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text("Charges",
//                               style:
//                                   TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                           const SizedBox(height: 16),
//                           Row(
//                             children: [
//                               Expanded(
//                                   child: _buildEditableField(
//                                       'Service Fee', _serviceFeeController,
//                                       isNumber: true)),
//                               const SizedBox(width: 12),
//                               Expanded(
//                                   child: _buildEditableField(
//                                       'Tax', _taxController,
//                                       isNumber: true)),
//                             ],
//                           ),
//                           const SizedBox(height: 12),
//                           Row(
//                             children: [
//                               Expanded(
//                                   child: _buildEditableField(
//                                       'Delivery Fee', _deliveryFeeController,
//                                       isNumber: true)),
//                               const SizedBox(width: 12),
//                               Expanded(
//                                   child: _buildEditableField(
//                                       'Driver Tip', _driverTipController,
//                                       isNumber: true)),
//                             ],
//                           ),
//                           const SizedBox(height: 12),
//                           _buildEditableField('Payment Link', _paymentLinkController),
//                         ],
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 20),

//                   Card(
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         children: [
//                           const Text("Invoice Summary",
//                               style:
//                                   TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                           const SizedBox(height: 16),
//                           _buildSummaryRow("Subtotal", _subtotal),
//                           _buildSummaryRow("Service Fee",
//                               double.tryParse(_serviceFeeController.text) ?? 0.0),
//                           _buildSummaryRow(
//                               "Tax", double.tryParse(_taxController.text) ?? 0.0),
//                           _buildSummaryRow("Delivery Fee",
//                               double.tryParse(_deliveryFeeController.text) ?? 0.0),
//                           _buildSummaryRow("Driver Tip",
//                               double.tryParse(_driverTipController.text) ?? 0.0),
//                           const Divider(height: 20),
//                           _buildSummaryRow("TOTAL", _totalAmount, isTotal: true),
//                         ],
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 30),
//                 ],
//               ),
//             ),
//     );
//   }

//   Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: isTotal ? 16 : 14,
//               fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//               color: isTotal ? Colors.black : Colors.grey.shade700,
//             ),
//           ),
//           Text(
//             _currency.format(amount),
//             style: TextStyle(
//               fontSize: isTotal ? 18 : 14,
//               fontWeight: FontWeight.bold,
//               color: isTotal ? Colors.green.shade700 : Colors.black,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Color _getStatusColor(String? status) {
//     final statusLower = status?.toLowerCase() ?? 'pending';
//     switch (statusLower) {
//       case 'paid':
//         return Colors.green;
//       case 'pending':
//         return Colors.orange;
//       case 'overdue':
//         return Colors.red;
//       case 'cancelled':
//         return Colors.grey;
//       default:
//         return Colors.blue;
//     }
//   }

//   @override
//   void dispose() {
//     _serviceFeeController.dispose();
//     _taxController.dispose();
//     _deliveryFeeController.dispose();
//     _driverTipController.dispose();
//     _statusController.dispose();
//     _paymentLinkController.dispose();

//     for (var controllers in _itemControllers) {
//       controllers.values.forEach((controller) => controller.dispose());
//     }

//     super.dispose();
//   }
// }
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

class ViewInvoiceScreen extends StatefulWidget {
  final String orderId;
  const ViewInvoiceScreen({super.key, required this.orderId});

  @override
  State<ViewInvoiceScreen> createState() => _ViewInvoiceScreenState();
}

class _ViewInvoiceScreenState extends State<ViewInvoiceScreen> {
  bool _isLoading = true;
  bool _isLoadingDiscount = false;
  bool _isEditing = false;
  bool _isSaving = false;

  String _errorMessage = '';

  Map<String, dynamic> _invoiceData = {};
  List<dynamic> _orderItems = [];
  final List<Map<String, TextEditingController>> _itemControllers = [];

  double _subtotal = 0.0;
  double _discountPercent = 0.0;
  double _discountAmount = 0.0;
  double _serviceCharge = 0.0;
  double _topupAmount = 0.0;
  double _minimumOrderAmount = 0.0;
  double _finalTotal = 0.0;
  bool _minTopupApplied = false;
  String _discountMessage = '';

  final NumberFormat _currency =
      NumberFormat.currency(locale: 'en_GB', symbol: '£', decimalDigits: 2);

  int get _safeItemCount =>
      _orderItems.length < _itemControllers.length
          ? _orderItems.length
          : _itemControllers.length;

  @override
  void initState() {
    super.initState();
    _fetchInvoice();
  }
Future<void> _downloadInvoice() async {
  try {
    final url =
        '${base.baseUrl}/download_invoice/${widget.orderId}';

    final res = await http.get(Uri.parse(url));

    if (res.statusCode != 200) {
      throw "Failed to download invoice";
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/invoice_${widget.orderId}.pdf',
    );

    await file.writeAsBytes(res.bodyBytes);

    await OpenFilex.open(file.path);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Download failed: $e')),
    );
  }
}

  // ================= FETCH (OPTIMISED, SAME UI) =================
  Future<void> _fetchInvoice() async {
    try {
      final res = await http.get(
        Uri.parse('${base.baseUrl}/admin/invoice/${widget.orderId}'),
      );

      final body = jsonDecode(res.body);

      if (body['success'] != true || body['data'] == null) {
        setState(() {
          _errorMessage = 'Invoice not created yet';
          _isLoading = false;
        });
        return;
      }

      _invoiceData = body['data'];
      _orderItems = _invoiceData['order_items'] ?? [];

      _syncControllers();
      _recalculateSubtotal();

      // discount AFTER invoice exists
      await _fetchDiscountFromAPI();

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load invoice';
        _isLoading = false;
      });
    }
  }

  void _syncControllers() {
    _itemControllers.clear();
    for (final item in _orderItems) {
      _itemControllers.add({
        'quantity':
            TextEditingController(text: '${item['quantity'] ?? 1}'),
        'price_at_purchase':
            TextEditingController(text: '${item['price_at_purchase'] ?? 0}'),
      });
    }
  }

  void _recalculateSubtotal() {
    double sum = 0;
    for (int i = 0; i < _safeItemCount; i++) {
      final q = int.tryParse(_itemControllers[i]['quantity']!.text) ?? 1;
      final p =
          double.tryParse(_itemControllers[i]['price_at_purchase']!.text) ?? 0;
      sum += q * p;
    }
    _subtotal = sum;
  }

  double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  // ================= DISCOUNT (UNCHANGED UI) =================
  Future<void> _fetchDiscountFromAPI() async {
    _isLoadingDiscount = true;

    try {
      final uri = Uri.parse(
        '${base.baseUrl}/api/calculate-discount'
        '?amount=${_subtotal.toStringAsFixed(2)}'
        '&orderId=${widget.orderId}',
      );

      final res = await http.get(uri);
      if (res.statusCode != 200) return;

      final data = jsonDecode(res.body);

      _discountPercent = _toDouble(data['discountPercent']);
      _discountAmount = _toDouble(data['discountAmount']);
      _serviceCharge = _toDouble(data['serviceCharge']);
      _topupAmount = _toDouble(data['topupAmount']);
      _minimumOrderAmount = _toDouble(data['minimumOrderAmount']);
      _minTopupApplied = data['minTopupApplied'] == true;

      _finalTotal = _toDouble(data['finalTotal']) > 0
          ? _toDouble(data['finalTotal'])
          : _subtotal + _serviceCharge + _topupAmount - _discountAmount;

      _discountMessage = data['message'] ?? '';
    } catch (_) {}
    _isLoadingDiscount = false;
  }

  // ================= SAVE (OLD BEHAVIOUR) =================
  Future<void> _saveInvoice() async {
    setState(() => _isSaving = true);

    try {
      await http.post(
        Uri.parse('${base.baseUrl}/invoices'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "order_id": int.parse(widget.orderId),
          "subtotal": _subtotal,
          "minimum_order_amount": _minimumOrderAmount,
          "topup_amount": _topupAmount,
          "service_fee": _serviceCharge,
          "discount_percent": _discountPercent,
          "discount_amount": _discountAmount,
          "total_amount": _finalTotal,
          "min_topup_applied": _minTopupApplied,
        }),
      );

      final items = List.generate(_safeItemCount, (i) => {
            'order_item_id': _orderItems[i]['order_item_id'],
            'quantity':
                int.tryParse(_itemControllers[i]['quantity']!.text) ?? 1,
            'price_at_purchase':
                double.tryParse(
                        _itemControllers[i]['price_at_purchase']!.text) ??
                    0,
          });

      await http.put(
        Uri.parse('${base.baseUrl}/admin/invoice/${widget.orderId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'order_items': items}),
      );

      await http.post(
        Uri.parse('${base.baseUrl}/send_invoice_to_customer'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'order_id': widget.orderId}),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invoice saved & emailed successfully'),
          backgroundColor: Colors.green,
        ),
      );

      await _fetchInvoice();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      setState(() {
        _isSaving = false;
        _isEditing = false;
      });
    }
  }

  // ================= UI (UNCHANGED) =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text("Invoice Details",
            style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
               icon: const Icon(Icons.download, color: Colors.white),
                   onPressed: _downloadInvoice,
                 ),
          IconButton(
            icon:
                Icon(_isEditing ? Icons.close : Icons.edit, color: Colors.white),
            onPressed:
                _isSaving ? null : () => setState(() => _isEditing = !_isEditing),
          ),
          if (_isEditing)
            IconButton(
              icon: _isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Icon(Icons.save, color: Colors.white),
              onPressed: _isSaving ? null : _saveInvoice,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildHeaderCard(),
                      const SizedBox(height: 20),
                      _buildItemsCard(),
                      const SizedBox(height: 20),
                      _buildSummaryCard(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderCard() {
    String invoiceDateText = 'N/A';
    final rawDate = _invoiceData['invoice_date'];

    if (rawDate != null && rawDate.toString().isNotEmpty) {
      try {
        invoiceDateText =
            DateFormat('MMM dd, yyyy').format(DateTime.parse(rawDate));
      } catch (_) {}
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("INVOICE",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text("Order #${_invoiceData['order_id'] ?? 'N/A'}",
                  style: const TextStyle(color: Colors.grey)),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(invoiceDateText),
              Text("Invoice #${_invoiceData['invoice_id'] ?? 'N/A'}",
                  style:
                      const TextStyle(fontSize: 12, color: Colors.grey)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: List.generate(_safeItemCount, (i) {
            final c = _itemControllers[i];
            return Row(children: [
              Expanded(
                child: TextField(
                  controller: c['quantity'],
                  enabled: _isEditing,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: c['price_at_purchase'],
                  enabled: _isEditing,
                  keyboardType: TextInputType.number,
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          _summaryRow("Subtotal", _subtotal),
          if (_discountPercent > 0)
            _summaryRow("Discount", -_discountAmount),
          _summaryRow("TOTAL", _finalTotal, isTotal: true),
        ]),
      ),
    );
  }

  Widget _summaryRow(String label, double value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight:
                      isTotal ? FontWeight.bold : FontWeight.normal)),
          Text(
            _currency.format(value),
            style: TextStyle(
                fontSize: isTotal ? 18 : 14,
                fontWeight: FontWeight.bold,
                color: isTotal ? Colors.green : Colors.black),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (final m in _itemControllers) {
      for (final c in m.values) {
        c.dispose();
      }
    }
    super.dispose();
  }
}