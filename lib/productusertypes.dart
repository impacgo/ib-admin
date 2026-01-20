
import 'package:flutter/material.dart';
import 'package:IBadmin/services.dart';

class ProductUserTypesScreen extends StatefulWidget {
  const ProductUserTypesScreen({super.key});

  @override
  State<ProductUserTypesScreen> createState() => _ProductUserTypesScreenState();
}

class _ProductUserTypesScreenState extends State<ProductUserTypesScreen> {
  List<dynamic> productUserTypes = [];
  List<dynamic> products = [];
  bool isLoading = true;
  String errorMessage = '';
  String searchQuery = '';

  // Performance optimization: Memoize filtered results
  late List<dynamic> _filteredProductUserTypes;
  bool _needsFilterUpdate = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  // Debounce search to avoid frequent rebuilds
  void _updateSearchQuery(String value) {
    if (searchQuery != value) {
      setState(() {
        searchQuery = value;
        _needsFilterUpdate = true;
      });
    }
  }

  List<dynamic> get filteredProductUserTypes {
    if (_needsFilterUpdate) {
      if (searchQuery.isEmpty) {
        _filteredProductUserTypes = productUserTypes;
      } else {
        final query = searchQuery.toLowerCase();
        _filteredProductUserTypes = productUserTypes.where((pricing) {
          final productName = pricing['product_name'].toString().toLowerCase();
          final userTypeName = pricing['user_type_name'].toString().toLowerCase();
          return productName.contains(query) || userTypeName.contains(query);
        }).toList();
      }
      _needsFilterUpdate = false;
    }
    return _filteredProductUserTypes;
  }

  Future<void> _fetchData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = '';
        _needsFilterUpdate = true;
      });
      
      final [pricingData, productsData] = await Future.wait([
        ApiService.getProductUserTypes(),
        ApiService.getProducts(),
      ]);
      
      setState(() {
        productUserTypes = pricingData;
        products = productsData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
        _needsFilterUpdate = true;
      });
      _showErrorSnackbar('Failed to load data: $e');
    }
  }

  void _showAddPricingDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true, // Prevents overflow with keyboard
      builder: (context) => PricingBottomSheet(
        products: products,
        onSave: _createProductUserType,
      ),
    );
  }

  Future<void> _createProductUserType(Map<String, dynamic> pricingData) async {
    try {
      final newPricing = await ApiService.createProductUserType(pricingData);
      setState(() {
        productUserTypes.add(newPricing);
        _needsFilterUpdate = true;
      });
      _showSuccessSnackbar('Pricing created successfully');
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      _showErrorSnackbar('Failed to create pricing: $e');
    }
  }

  void _showEditPricingDialog(Map<String, dynamic> pricing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true, // Prevents overflow with keyboard
      builder: (context) => PricingBottomSheet(
        pricing: pricing,
        products: products,
        onSave: (updatedData) => _updateProductUserType(
          pricing['product_id'], 
          pricing['user_type_id'], 
          updatedData
        ),
      ),
    );
  }

  Future<void> _updateProductUserType(int productId, int userTypeId, Map<String, dynamic> data) async {
    try {
      final updatedPricing = await ApiService.updateProductUserType(productId, userTypeId, data);
      setState(() {
        final index = productUserTypes.indexWhere((put) => 
          put['product_id'] == productId && put['user_type_id'] == userTypeId);
        if (index != -1) {
          productUserTypes[index] = updatedPricing;
          _needsFilterUpdate = true;
        }
      });
      _showSuccessSnackbar('Pricing updated successfully');
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      _showErrorSnackbar('Failed to update pricing: $e');
    }
  }

  Future<void> _deleteProductUserType(int productId, int userTypeId) async {
    try {
      await ApiService.deleteProductUserType(productId, userTypeId);
      setState(() {
        productUserTypes.removeWhere((put) => 
          put['product_id'] == productId && put['user_type_id'] == userTypeId);
        _needsFilterUpdate = true;
      });
      _showSuccessSnackbar('Pricing deleted successfully');
    } catch (e) {
      _showErrorSnackbar('Failed to delete pricing: $e');
    }
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Color _getUserTypeColor(String userTypeName) {
    switch (userTypeName.toLowerCase()) {
      case 'regular':
        return Colors.blue.shade600;
      case 'hotel':
        return Colors.blue.shade800;
      default:
        return Colors.blue.shade400;
    }
  }

  IconData _getUserTypeIcon(String userTypeName) {
    switch (userTypeName.toLowerCase()) {
      case 'regular':
        return Icons.person;
      case 'hotel':
        return Icons.business;
      default:
        return Icons.person_outline;
    }
  }

  // Helper method to format price safely
  String _formatPrice(dynamic price) {
    if (price == null) return '0.00';
    
    try {
      if (price is String) {
        return double.parse(price).toStringAsFixed(2);
      } else if (price is int) {
        return price.toDouble().toStringAsFixed(2);
      } else if (price is double) {
        return price.toStringAsFixed(2);
      } else {
        return '0.00';
      }
    } catch (e) {
      return '0.00';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Product Pricing',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.refresh, size: 20),
            ),
            onPressed: _fetchData,
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade600,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.add, size: 20, color: Colors.white),
            ),
            onPressed: _showAddPricingDialog,
          ),
        ],
      ),
      body: isLoading
          ? _buildLoadingState()
          : errorMessage.isNotEmpty
              ? _buildErrorState()
              : _buildContent(),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Loading Pricing Data',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please wait...',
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
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 60,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Unable to Load Pricing',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _fetchData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by product or user type...',
                hintStyle: TextStyle(color: Colors.grey.shade500),
                prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
              onChanged: _updateSearchQuery,
            ),
          ),
          const SizedBox(height: 20),
          
          // Statistics Card
          _buildStatisticsCard(),
          const SizedBox(height: 16),
          
          // Pricing Count
          if (productUserTypes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: [
                  Text(
                    '${filteredProductUserTypes.length} ${filteredProductUserTypes.length == 1 ? 'price' : 'prices'}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const Spacer(),
                  if (searchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          searchQuery = '';
                          _needsFilterUpdate = true;
                        });
                      },
                      child: Text(
                        'Clear search',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          
          // Pricing List with performance optimization
          Expanded(
            child: _buildPricingList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingList() {
    if (filteredProductUserTypes.isEmpty && searchQuery.isNotEmpty) {
      return _buildEmptyState('No pricing found for "$searchQuery"');
    } else if (filteredProductUserTypes.isEmpty && productUserTypes.isEmpty) {
      return _buildEmptyState('No pricing data available');
    } else {
      return RefreshIndicator(
        onRefresh: _fetchData,
        backgroundColor: Colors.white,
        color: Colors.blue.shade600,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: filteredProductUserTypes.length,
          itemBuilder: (context, index) {
            final pricing = filteredProductUserTypes[index];
            return _PricingCard(
              key: ValueKey('pricing_${pricing['product_id']}_${pricing['user_type_id']}'), // Performance: Use keys
              pricing: pricing,
              onEdit: _showEditPricingDialog,
              onDelete: _showDeleteConfirmation,
              getUserTypeColor: _getUserTypeColor,
              getUserTypeIcon: _getUserTypeIcon,
              formatPrice: _formatPrice,
            );
          },
        ),
      );
    }
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.attach_money_outlined,
              size: 40,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          if (productUserTypes.isEmpty)
            TextButton(
              onPressed: _showAddPricingDialog,
              child: Text(
                'Create your first pricing',
                style: TextStyle(
                  color: Colors.blue.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    final regularCount = productUserTypes.where((put) => put['user_type_name'] == 'Regular').length;
    final hotelCount = productUserTypes.where((put) => put['user_type_name'] == 'Hotel').length;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade50, Colors.blue.shade100],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Total', productUserTypes.length, Icons.attach_money, Colors.blue.shade700),
            _buildStatItem('Regular', regularCount, Icons.person, Colors.blue.shade600),
            _buildStatItem('Hotel', hotelCount, Icons.business, Colors.blue.shade800),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int count, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(int productId, int userTypeId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Pricing',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to delete this pricing? This action cannot be undone.',
          style: TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey.shade600,
            ),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteProductUserType(productId, userTypeId);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red.shade600,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// Performance optimization: Extract pricing card to separate widget with const constructor
class _PricingCard extends StatelessWidget {
  final Map<String, dynamic> pricing;
  final Function(Map<String, dynamic>) onEdit;
  final Function(int, int) onDelete;
  final Color Function(String) getUserTypeColor;
  final IconData Function(String) getUserTypeIcon;
  final String Function(dynamic) formatPrice;

  const _PricingCard({
    super.key,
    required this.pricing,
    required this.onEdit,
    required this.onDelete,
    required this.getUserTypeColor,
    required this.getUserTypeIcon,
    required this.formatPrice,
  });

  @override
  Widget build(BuildContext context) {
    final userTypeColor = getUserTypeColor(pricing['user_type_name']);
    final userTypeIcon = getUserTypeIcon(pricing['user_type_name']);
    final hasOffer = pricing['offer_price'] != null && 
                    pricing['offer_price'] != 0.0 &&
                    pricing['offer_price'] != pricing['standard_price'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Product Icon
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.shopping_bag, 
                      color: Colors.blue.shade700, 
                      size: 24
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Product Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pricing['product_name'] ?? 'Unknown Product',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: userTypeColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(userTypeIcon, size: 12, color: userTypeColor),
                              const SizedBox(width: 4),
                              Text(
                                pricing['user_type_name'] ?? 'Unknown Type',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: userTypeColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Action Buttons
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.edit,
                            size: 18,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        onPressed: () => onEdit(pricing),
                      ),
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: Colors.red.shade600,
                          ),
                        ),
                        onPressed: () => onDelete(
                          pricing['product_id'], 
                          pricing['user_type_id']
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Pricing Details
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Standard Price
                  Expanded(
                    child: _buildPriceItem(
                      'Standard Price',
                      formatPrice(pricing['standard_price']),
                      Icons.price_check,
                      Colors.blue.shade700,
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Offer Price
                  Expanded(
                    child: _buildPriceItem(
                      'Offer Price',
                      formatPrice(pricing['offer_price']),
                      Icons.local_offer,
                      hasOffer ? Colors.green : Colors.grey.shade500,
                      isStriked: !hasOffer,
                    ),
                  ),
                ],
              ),
              
              // Discount Badge
              if (hasOffer)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.green.shade100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.discount, size: 12, color: Colors.green.shade700),
                        const SizedBox(width: 4),
                        Text(
                          'Special offer available',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceItem(String label, String price, IconData icon, Color color, {bool isStriked = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '\£$price',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
              decoration: isStriked ? TextDecoration.lineThrough : TextDecoration.none,
              decorationColor: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
class PricingBottomSheet extends StatefulWidget {
  final Map<String, dynamic>? pricing;
  final List<dynamic> products;
  final Function(Map<String, dynamic>) onSave;

  const PricingBottomSheet({
    super.key,
    this.pricing,
    required this.products,
    required this.onSave,
  });

  @override
  State<PricingBottomSheet> createState() => _PricingBottomSheetState();
}

class _PricingBottomSheetState extends State<PricingBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _standardPriceController = TextEditingController();
  final _offerPriceController = TextEditingController();
  String? _selectedProductId;
  String? _selectedUserType;

  @override
  void initState() {
    super.initState();
    if (widget.pricing != null) {
      _selectedProductId = widget.pricing!['product_id']?.toString();
      _selectedUserType = widget.pricing!['user_type_id']?.toString();
      _standardPriceController.text = widget.pricing!['standard_price']?.toString() ?? '';
      _offerPriceController.text = widget.pricing!['offer_price']?.toString() ?? '0.00';
    } else {
      _offerPriceController.text = '0.00';
    }
  }

  @override
  void dispose() {
    _standardPriceController.dispose();
    _offerPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.pricing != null;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                height: 70,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                   Expanded(
  child: Text(
    isEditing ? 'Edit Pricing' : 'Add Pricing',
    style: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
    overflow: TextOverflow.ellipsis,
    maxLines: 1,
  ),
),

                    const Spacer(),
                    ElevatedButton(
                      onPressed: _savePricing,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: 'Product *',
                            labelStyle: TextStyle(color: Colors.grey.shade600),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          value: _selectedProductId,
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('Select a product'),
                            ),
                            ...widget.products.map((product) {
                              return DropdownMenuItem(
                                value: product['id'].toString(),
                                child: Text(
                                  product['name'],
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedProductId = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) return 'Please select a product';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: 'User Type *',
                            labelStyle: TextStyle(color: Colors.grey.shade600),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          value: _selectedUserType,
                          items: const [
                            DropdownMenuItem(value: '1', child: Text('Regular')),
                            DropdownMenuItem(value: '2', child: Text('Hotel')),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedUserType = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) return 'Please select a user type';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _standardPriceController,
                          decoration: InputDecoration(
                            labelText: 'Standard Price *',
                            labelStyle: TextStyle(color: Colors.grey.shade600),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            prefixText: '£ ',
                            prefixStyle: TextStyle(color: Colors.blue.shade700),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter standard price';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Please enter a valid price';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _offerPriceController,
                          decoration: InputDecoration(
                            labelText: 'Offer Price',
                            labelStyle: TextStyle(color: Colors.grey.shade600),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.green.shade400, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            prefixText: '£ ',
                            prefixStyle: TextStyle(color: Colors.blue.shade700),
                            helperText: 'Set to 0.00 if no special offer',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _savePricing() {
    if (_formKey.currentState!.validate()) {
      final pricingData = {
        'product_id': int.parse(_selectedProductId!),
        'user_type_id': int.parse(_selectedUserType!),
        'standard_price': double.parse(_standardPriceController.text),
        'offer_price': _offerPriceController.text.isNotEmpty
            ? double.parse(_offerPriceController.text)
            : 0.00,
      };
      widget.onSave(pricingData);
    }
  }
}
