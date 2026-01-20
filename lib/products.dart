// import 'package:flutter/material.dart';
// import 'package:laundry_management/services.dart';

// class ProductsScreen extends StatefulWidget {
//   const ProductsScreen({super.key});

//   @override
//   State<ProductsScreen> createState() => _ProductsScreenState();
// }

// class _ProductsScreenState extends State<ProductsScreen> {
//   List<dynamic> products = [];
//   List<dynamic> categories = [];
//   List<dynamic> subCategories = [];
//   bool isLoading = true;
//   String errorMessage = '';
//   String searchQuery = '';
//   String? selectedCategoryFilter;
//   String? selectedSubCategoryFilter;

//   @override
//   void initState() {
//     super.initState();
//     _fetchData();
//   }

//   Future<void> _fetchData() async {
//     try {
//       setState(() {
//         isLoading = true;
//         errorMessage = '';
//       });
      
//       final [productsData, categoriesData, subCategoriesData] = await Future.wait([
//         ApiService.getProducts(),
//         ApiService.getCategories(),
//         ApiService.getSubCategories(),
//       ]);
      
//       setState(() {
//         products = productsData;
//         categories = categoriesData;
//         subCategories = subCategoriesData;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         errorMessage = e.toString();
//         isLoading = false;
//       });
//       _showErrorSnackbar('Failed to load data: $e');
//     }
//   }

//   void _showAddProductDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => ProductDialog(
//         categories: categories,
//         subCategories: subCategories,
//         onSave: _createProduct,
//       ),
//     );
//   }

//   Future<void> _createProduct(Map<String, dynamic> productData) async {
//     try {
//       final newProduct = await ApiService.createProduct(productData);
//       setState(() {
//         products.add(newProduct);
//       });
//       _showSuccessSnackbar('Product created successfully');
//     } catch (e) {
//       _showErrorSnackbar('Failed to create product: $e');
//     }
//   }

//   void _showEditProductDialog(Map<String, dynamic> product) {
//     showDialog(
//       context: context,
//       builder: (context) => ProductDialog(
//         product: product,
//         categories: categories,
//         subCategories: subCategories,
//         onSave: (updatedData) => _updateProduct(product['id'], updatedData),
//       ),
//     );
//   }

//   Future<void> _updateProduct(int id, Map<String, dynamic> productData) async {
//     try {
//       final updatedProduct = await ApiService.updateProduct(id, productData);
//       setState(() {
//         final index = products.indexWhere((p) => p['id'] == id);
//         if (index != -1) {
//           products[index] = updatedProduct;
//         }
//       });
//       _showSuccessSnackbar('Product updated successfully');
//     } catch (e) {
//       _showErrorSnackbar('Failed to update product: $e');
//     }
//   }

//   Future<void> _deleteProduct(int id) async {
//     try {
//       await ApiService.deleteProduct(id);
//       setState(() {
//         products.removeWhere((p) => p['id'] == id);
//       });
//       _showSuccessSnackbar('Product deleted successfully');
//     } catch (e) {
//       _showErrorSnackbar('Failed to delete product: $e');
//     }
//   }

//   void _showSuccessSnackbar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }

//   void _showErrorSnackbar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.red,
//       ),
//     );
//   }

//   List<dynamic> get filteredProducts {
//     var filtered = products;
    
//     if (selectedCategoryFilter != null) {
//       filtered = filtered.where((p) => p['category_id'].toString() == selectedCategoryFilter).toList();
//     }
    
//     if (selectedSubCategoryFilter != null) {
//       filtered = filtered.where((p) => p['sub_category_id']?.toString() == selectedSubCategoryFilter).toList();
//     }
    
//     if (searchQuery.isNotEmpty) {
//       filtered = filtered.where((product) {
//         final name = product['name'].toString().toLowerCase();
//         final material = product['material']?.toString().toLowerCase() ?? '';
//         return name.contains(searchQuery.toLowerCase()) || 
//                material.contains(searchQuery.toLowerCase());
//       }).toList();
//     }
    
//     return filtered;
//   }

//   String getCategoryName(int categoryId) {
//     final category = categories.firstWhere(
//       (cat) => cat['id'] == categoryId,
//       orElse: () => {'name': 'Unknown Category'},
//     );
//     return category['name'];
//   }

//   String getSubCategoryName(int? subCategoryId) {
//     if (subCategoryId == null) return 'No Sub-Category';
//     final subCategory = subCategories.firstWhere(
//       (sc) => sc['id'] == subCategoryId,
//       orElse: () => {'name': 'Unknown Sub-Category'},
//     );
//     return subCategory['name'];
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       appBar: AppBar(
//         title: const Text('Products & Pricing'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _fetchData,
//           ),
//           IconButton(
//             icon: const Icon(Icons.add),
//             onPressed: _showAddProductDialog,
//           ),
//         ],
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : errorMessage.isNotEmpty
//               ? Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Icon(Icons.error, size: 64, color: Colors.red),
//                       const SizedBox(height: 16),
//                       Text(
//                         'Error Loading Products',
//                         style: Theme.of(context).textTheme.headlineSmall,
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         errorMessage,
//                         textAlign: TextAlign.center,
//                         style: const TextStyle(color: Colors.grey),
//                       ),
//                       const SizedBox(height: 16),
//                       ElevatedButton(
//                         onPressed: _fetchData,
//                         child: const Text('Retry'),
//                       ),
//                     ],
//                   ),
//                 )
//               : Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     children: [
//                       // Filters
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: DropdownButtonFormField<String>(
//                                 decoration: const InputDecoration(
//                                   labelText: 'Category',
//                                   border: OutlineInputBorder(),
//                                   contentPadding: EdgeInsets.symmetric(horizontal: 12),
//                                 ),
//                                 value: selectedCategoryFilter,
//                                 items: [
//                                   const DropdownMenuItem(
//                                     value: null,
//                                     child: Text('All Categories'),
//                                   ),
//                                   ...categories.map((category) {
//                                     return DropdownMenuItem(
//                                       value: category['id'].toString(),
//                                       child: Text(category['name']),
//                                     );
//                                   }).toList(),
//                                 ],
//                                 onChanged: (value) {
//                                   setState(() {
//                                     selectedCategoryFilter = value;
//                                     selectedSubCategoryFilter = null;
//                                   });
//                                 },
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: DropdownButtonFormField<String>(
//                                 decoration: const InputDecoration(
//                                   labelText: 'Sub Category',
//                                   border: OutlineInputBorder(),
//                                   contentPadding: EdgeInsets.symmetric(horizontal: 12),
//                                 ),
//                                 value: selectedSubCategoryFilter,
//                                 items: [
//                                   const DropdownMenuItem(
//                                     value: null,
//                                     child: Text('All Sub-Categories'),
//                                   ),
//                                   ...subCategories
//                                       .where((sc) => selectedCategoryFilter == null || 
//                                           sc['category_id'].toString() == selectedCategoryFilter)
//                                       .map((subCategory) {
//                                     return DropdownMenuItem(
//                                       value: subCategory['id'].toString(),
//                                       child: Text(subCategory['name']),
//                                     );
//                                   }).toList(),
//                                 ],
//                                 onChanged: (value) {
//                                   setState(() {
//                                     selectedSubCategoryFilter = value;
//                                   });
//                                 },
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
                      
//                       // Search
//                       Container(
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.grey.withOpacity(0.1),
//                               blurRadius: 8,
//                               offset: const Offset(0, 2),
//                             ),
//                           ],
//                         ),
//                         child: TextField(
//                           decoration: const InputDecoration(
//                             hintText: 'Search products...',
//                             prefixIcon: Icon(Icons.search),
//                             border: InputBorder.none,
//                             contentPadding: EdgeInsets.symmetric(horizontal: 16),
//                           ),
//                           onChanged: (value) {
//                             setState(() {
//                               searchQuery = value;
//                             });
//                           },
//                         ),
//                       ),
//                       const SizedBox(height: 16),
                      
//                       if (filteredProducts.isEmpty)
//                         const Expanded(
//                           child: Center(
//                             child: Text('No products found'),
//                           ),
//                         )
//                       else
//                         Expanded(
//                           child: RefreshIndicator(
//                             onRefresh: _fetchData,
//                             child: ListView.builder(
//                               itemCount: filteredProducts.length,
//                               itemBuilder: (context, index) {
//                                 final product = filteredProducts[index];
//                                 return _buildProductCard(product);
//                               },
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//     );
//   }

//   Widget _buildProductCard(Map<String, dynamic> product) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   width: 50,
//                   height: 50,
//                   decoration: BoxDecoration(
//                     color: Colors.orange.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Center(
//                     child: Text(
//                       product['emoji'] ?? '📦',
//                       style: const TextStyle(fontSize: 20),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         product['name'] ?? 'Unnamed Product',
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w600,
//                           fontSize: 16,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Wrap(
//                         spacing: 8,
//                         children: [
//                           Chip(
//                             label: Text(
//                               getCategoryName(product['category_id']),
//                               style: const TextStyle(fontSize: 10),
//                             ),
//                             backgroundColor: Colors.blue.shade50,
//                           ),
//                           if (product['sub_category_id'] != null)
//                             Chip(
//                               label: Text(
//                                 getSubCategoryName(product['sub_category_id']),
//                                 style: const TextStyle(fontSize: 10),
//                               ),
//                               backgroundColor: Colors.green.shade50,
//                             ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.edit, color: Colors.blue),
//                   onPressed: () => _showEditProductDialog(product),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.delete, color: Colors.red),
//                   onPressed: () => _showDeleteConfirmation(product['id']),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             // Product Details
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 _buildDetailItem('Size', product['size'] ?? 'N/A'),
//                 _buildDetailItem('Material', product['material'] ?? 'N/A'),
//                 _buildDetailItem('Treatment', product['treatment'] ?? 'N/A'),
//                 _buildDetailItem('Packing', product['packing'] ?? 'N/A'),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailItem(String label, String value) {
//     return Column(
//       children: [
//         Text(
//           label,
//           style: const TextStyle(fontSize: 12, color: Colors.grey),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }

//   void _showDeleteConfirmation(int id) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Product'),
//         content: const Text('Are you sure you want to delete this product? This action cannot be undone.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _deleteProduct(id);
//             },
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class ProductDialog extends StatefulWidget {
//   final Map<String, dynamic>? product;
//   final List<dynamic> categories;
//   final List<dynamic> subCategories;
//   final Function(Map<String, dynamic>) onSave;

//   const ProductDialog({
//     super.key,
//     this.product,
//     required this.categories,
//     required this.subCategories,
//     required this.onSave,
//   });

//   @override
//   State<ProductDialog> createState() => _ProductDialogState();
// }

// class _ProductDialogState extends State<ProductDialog> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _sizeController = TextEditingController();
//   final _materialController = TextEditingController();
//   final _treatmentController = TextEditingController();
//   final _packingController = TextEditingController();
//   final _emojiController = TextEditingController();
//   String? _selectedCategoryId;
//   String? _selectedSubCategoryId;

//   @override
//   void initState() {
//     super.initState();
//     if (widget.product != null) {
//       _nameController.text = widget.product!['name'] ?? '';
//       _sizeController.text = widget.product!['size'] ?? '';
//       _materialController.text = widget.product!['material'] ?? '';
//       _treatmentController.text = widget.product!['treatment'] ?? '';
//       _packingController.text = widget.product!['packing'] ?? '';
//       _emojiController.text = widget.product!['emoji'] ?? '';
//       _selectedCategoryId = widget.product!['category_id']?.toString();
//       _selectedSubCategoryId = widget.product!['sub_category_id']?.toString();
//     }
//   }

//   List<dynamic> get filteredSubCategories {
//     if (_selectedCategoryId == null) return [];
//     return widget.subCategories.where((sc) => sc['category_id'].toString() == _selectedCategoryId).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
//       content: SingleChildScrollView(
//         child: Form(
//           key: _formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextFormField(
//                 controller: _nameController,
//                 decoration: const InputDecoration(
//                   labelText: 'Product Name *',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter product name';
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 16),
//               DropdownButtonFormField<String>(
//                 decoration: const InputDecoration(
//                   labelText: 'Category *',
//                   border: OutlineInputBorder(),
//                 ),
//                 value: _selectedCategoryId,
//                 items: [
//                   const DropdownMenuItem(
//                     value: null,
//                     child: Text('Select a category'),
//                   ),
//                   ...widget.categories.map((category) {
//                     return DropdownMenuItem(
//                       value: category['id'].toString(),
//                       child: Text(category['name']),
//                     );
//                   }).toList(),
//                 ],
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedCategoryId = value;
//                     _selectedSubCategoryId = null;
//                   });
//                 },
//                 validator: (value) {
//                   if (value == null) {
//                     return 'Please select a category';
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 16),
//               DropdownButtonFormField<String>(
//                 decoration: const InputDecoration(
//                   labelText: 'Sub Category',
//                   border: OutlineInputBorder(),
//                 ),
//                 value: _selectedSubCategoryId,
//                 items: [
//                   const DropdownMenuItem(
//                     value: null,
//                     child: Text('No sub-category'),
//                   ),
//                   ...filteredSubCategories.map((subCategory) {
//                     return DropdownMenuItem(
//                       value: subCategory['id'].toString(),
//                       child: Text(subCategory['name']),
//                     );
//                   }).toList(),
//                 ],
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedSubCategoryId = value;
//                   });
//                 },
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   Expanded(
//                     flex: 1,
//                     child: TextFormField(
//                       controller: _emojiController,
//                       decoration: const InputDecoration(
//                         labelText: 'Emoji',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     flex: 2,
//                     child: TextFormField(
//                       controller: _sizeController,
//                       decoration: const InputDecoration(
//                         labelText: 'Size',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _materialController,
//                 decoration: const InputDecoration(
//                   labelText: 'Material',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _treatmentController,
//                 decoration: const InputDecoration(
//                   labelText: 'Treatment',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _packingController,
//                 decoration: const InputDecoration(
//                   labelText: 'Packing',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text('Cancel'),
//         ),
//         ElevatedButton(
//           onPressed: () {
//             if (_formKey.currentState!.validate()) {
//               final productData = {
//                 'name': _nameController.text,
//                 'category_id': int.parse(_selectedCategoryId!),
//                 'emoji': _emojiController.text,
//                 'sub_category_id': _selectedSubCategoryId != null ? int.parse(_selectedSubCategoryId!) : null,
//                 'size': _sizeController.text,
//                 'material': _materialController.text,
//                 'treatment': _treatmentController.text,
//                 'packing': _packingController.text,
//               };
//               widget.onSave(productData);
//               Navigator.pop(context);
//             }
//           },
//           child: const Text('Save'),
//         ),
//       ],
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:laundry_management/services.dart';

// class ProductsScreen extends StatefulWidget {
//   const ProductsScreen({super.key});

//   @override
//   State<ProductsScreen> createState() => _ProductsScreenState();
// }

// class _ProductsScreenState extends State<ProductsScreen> {
//   List<dynamic> products = [];
//   List<dynamic> categories = [];
//   List<dynamic> subCategories = [];
//   bool isLoading = true;
//   String errorMessage = '';
//   String searchQuery = '';
//   String? selectedCategoryFilter;
//   String? selectedSubCategoryFilter;

//   @override
//   void initState() {
//     super.initState();
//     _fetchData();
//   }

//   Future<void> _fetchData() async {
//     try {
//       setState(() {
//         isLoading = true;
//         errorMessage = '';
//       });
      
//       final [productsData, categoriesData, subCategoriesData] = await Future.wait([
//         ApiService.getProducts(),
//         ApiService.getCategories(),
//         ApiService.getSubCategories(),
//       ]);
      
//       setState(() {
//         products = productsData;
//         categories = categoriesData;
//         subCategories = subCategoriesData;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         errorMessage = e.toString();
//         isLoading = false;
//       });
//       _showErrorSnackbar('Failed to load data: $e');
//     }
//   }

//   void _showAddProductBottomSheet() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         height: MediaQuery.of(context).size.height * 0.85,
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(20),
//             topRight: Radius.circular(20),
//           ),
//         ),
//         child: ProductBottomSheet(
//           categories: categories,
//           subCategories: subCategories,
//           onSave: _createProduct,
//         ),
//       ),
//     );
//   }

//   Future<void> _createProduct(Map<String, dynamic> productData) async {
//     try {
//       final newProduct = await ApiService.createProduct(productData);
//       setState(() {
//         products.add(newProduct);
//       });
//       Navigator.pop(context);
//       _showSuccessSnackbar('Product created successfully');
//     } catch (e) {
//       _showErrorSnackbar('Failed to create product: $e');
//     }
//   }

//   void _showEditProductBottomSheet(Map<String, dynamic> product) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         height: MediaQuery.of(context).size.height * 0.85,
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(20),
//             topRight: Radius.circular(20),
//           ),
//         ),
//         child: ProductBottomSheet(
//           product: product,
//           categories: categories,
//           subCategories: subCategories,
//           onSave: (updatedData) => _updateProduct(product['id'], updatedData),
//         ),
//       ),
//     );
//   }

//   Future<void> _updateProduct(int id, Map<String, dynamic> productData) async {
//     try {
//       final updatedProduct = await ApiService.updateProduct(id, productData);
//       setState(() {
//         final index = products.indexWhere((p) => p['id'] == id);
//         if (index != -1) {
//           products[index] = updatedProduct;
//         }
//       });
//       Navigator.pop(context);
//       _showSuccessSnackbar('Product updated successfully');
//     } catch (e) {
//       _showErrorSnackbar('Failed to update product: $e');
//     }
//   }

//   Future<void> _deleteProduct(int id) async {
//     try {
//       await ApiService.deleteProduct(id);
//       setState(() {
//         products.removeWhere((p) => p['id'] == id);
//       });
//       _showSuccessSnackbar('Product deleted successfully');
//     } catch (e) {
//       _showErrorSnackbar('Failed to delete product: $e');
//     }
//   }

//   void _showSuccessSnackbar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.green,
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   void _showErrorSnackbar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.red,
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   List<dynamic> get filteredProducts {
//     var filtered = products;
    
//     if (selectedCategoryFilter != null) {
//       filtered = filtered.where((p) => p['category_id'].toString() == selectedCategoryFilter).toList();
//     }
    
//     if (selectedSubCategoryFilter != null) {
//       filtered = filtered.where((p) => p['sub_category_id']?.toString() == selectedSubCategoryFilter).toList();
//     }
    
//     if (searchQuery.isNotEmpty) {
//       filtered = filtered.where((product) {
//         final name = product['name'].toString().toLowerCase();
//         final material = product['material']?.toString().toLowerCase() ?? '';
//         return name.contains(searchQuery.toLowerCase()) || 
//                material.contains(searchQuery.toLowerCase());
//       }).toList();
//     }
    
//     return filtered;
//   }

//   String getCategoryName(int categoryId) {
//     final category = categories.firstWhere(
//       (cat) => cat['id'] == categoryId,
//       orElse: () => {'name': 'Unknown Category'},
//     );
//     return category['name'];
//   }

//   String getSubCategoryName(int? subCategoryId) {
//     if (subCategoryId == null) return 'No Sub-Category';
//     final subCategory = subCategories.firstWhere(
//       (sc) => sc['id'] == subCategoryId,
//       orElse: () => {'name': 'Unknown Sub-Category'},
//     );
//     return subCategory['name'];
//   }

//   // Color generator based on product name for consistent colors
//   Color _getProductColor(String productName) {
//     final colors = [
//       Color(0xFFFF6B6B), // Red
//       Color(0xFF4ECDC4), // Teal
//       Color(0xFFFFD166), // Yellow
//       Color(0xFF06D6A0), // Green
//       Color(0xFF118AB2), // Blue
//       Color(0xFF9D4EDD), // Purple
//       Color(0xFFFF9E64), // Orange
//       Color(0xFF5A189A), // Deep Purple
//     ];
//     final index = productName.hashCode % colors.length;
//     return colors[index];
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isTablet = screenWidth >= 600;
//     final isDesktop = screenWidth >= 1024;
    
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       appBar: AppBar(
//         title: Text(
//           'Products & Pricing',
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             fontSize: isDesktop ? 24 : 20,
//           ),
//         ),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         foregroundColor: Colors.blue.shade700,
//         actions: [
//           IconButton(
//             icon: Icon(Icons.refresh, color: Colors.blue.shade700, size: isDesktop ? 28 : 24),
//             onPressed: _fetchData,
//           ),
//           IconButton(
//             icon: Icon(Icons.add, color: Colors.blue.shade700, size: isDesktop ? 28 : 24),
//             onPressed: _showAddProductBottomSheet,
//           ),
//         ],
//       ),
//       body: isLoading
//           ? const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(),
//                   SizedBox(height: 16),
//                   Text(
//                     'Loading Products...',
//                     style: TextStyle(color: Colors.grey),
//                   ),
//                 ],
//               ),
//             )
//           : errorMessage.isNotEmpty
//               ? Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.error_outline, size: isDesktop ? 80 : 64, color: Colors.red.shade400),
//                       const SizedBox(height: 16),
//                       Text(
//                         'Error Loading Products',
//                         style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                           color: Colors.red.shade700,
//                           fontSize: isDesktop ? 24 : 20,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
//                         child: Text(
//                           errorMessage,
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                             color: Colors.grey.shade600,
//                             fontSize: isDesktop ? 16 : 14,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 24),
//                       ElevatedButton.icon(
//                         onPressed: _fetchData,
//                         icon: Icon(Icons.refresh, size: isDesktop ? 20 : 16),
//                         label: Text('Try Again', style: TextStyle(fontSize: isDesktop ? 16 : 14)),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue.shade600,
//                           foregroundColor: Colors.white,
//                           padding: EdgeInsets.symmetric(
//                             horizontal: isDesktop ? 32 : 24,
//                             vertical: isDesktop ? 16 : 12,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//               : Padding(
//                   padding: EdgeInsets.all(isDesktop ? 24 : isTablet ? 20 : 16),
//                   child: Column(
//                     children: [
//                       // Search Bar
//                       Container(
//                         width: double.infinity,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.grey.withOpacity(0.1),
//                               blurRadius: 8,
//                               offset: const Offset(0, 2),
//                             ),
//                           ],
//                         ),
//                         child: TextField(
//                           decoration: InputDecoration(
//                             hintText: 'Search products by name or material...',
//                             prefixIcon: Icon(Icons.search, color: Colors.grey.shade500, size: isDesktop ? 24 : 20),
//                             border: InputBorder.none,
//                             contentPadding: EdgeInsets.symmetric(
//                               horizontal: isDesktop ? 20 : 16,
//                               vertical: isDesktop ? 18 : 12,
//                             ),
//                             hintStyle: TextStyle(fontSize: isDesktop ? 16 : 14),
//                           ),
//                           style: TextStyle(fontSize: isDesktop ? 16 : 14),
//                           onChanged: (value) {
//                             setState(() {
//                               searchQuery = value;
//                             });
//                           },
//                         ),
//                       ),
//                       const SizedBox(height: 12),

//                       // Compact Filters Section
//                       Container(
//                         width: double.infinity,
//                         padding: EdgeInsets.all(isDesktop ? 16 : 12),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.grey.withOpacity(0.1),
//                               blurRadius: 4,
//                               offset: const Offset(0, 1),
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // Category Filter
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Category',
//                                   style: TextStyle(
//                                     fontSize: isDesktop ? 14 : 12,
//                                     fontWeight: FontWeight.w500,
//                                     color: Colors.grey.shade700,
//                                   ),
//                                 ),
//                                 SizedBox(height: isDesktop ? 8 : 6),
//                                 Container(
//                                   width: double.infinity,
//                                   decoration: BoxDecoration(
//                                     color: Colors.grey.shade50,
//                                     borderRadius: BorderRadius.circular(isDesktop ? 12 : 8),
//                                     border: Border.all(color: Colors.grey.shade200),
//                                   ),
//                                   child: DropdownButtonHideUnderline(
//                                     child: DropdownButton<String>(
//                                       isExpanded: true,
//                                       value: selectedCategoryFilter,
//                                       padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12),
//                                       icon: Icon(
//                                         Icons.arrow_drop_down, 
//                                         size: isDesktop ? 24 : 20, 
//                                         color: Colors.grey.shade600
//                                       ),
//                                       items: [
//                                         DropdownMenuItem(
//                                           value: null,
//                                           child: Text(
//                                             'All Categories',
//                                             style: TextStyle(
//                                               fontSize: isDesktop ? 14 : 12, 
//                                               color: Colors.grey.shade600
//                                             ),
//                                           ),
//                                         ),
//                                         ...categories.map((category) {
//                                           return DropdownMenuItem(
//                                             value: category['id'].toString(),
//                                             child: Text(
//                                               category['name'],
//                                               style: TextStyle(
//                                                 fontSize: isDesktop ? 14 : 12, 
//                                                 fontWeight: FontWeight.w500
//                                               ),
//                                             ),
//                                           );
//                                         }).toList(),
//                                       ],
//                                       onChanged: (value) {
//                                         setState(() {
//                                           selectedCategoryFilter = value;
//                                           selectedSubCategoryFilter = null;
//                                         });
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: isDesktop ? 16 : 10),
                            
//                             // Sub Category Filter
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Sub Category',
//                                   style: TextStyle(
//                                     fontSize: isDesktop ? 14 : 12,
//                                     fontWeight: FontWeight.w500,
//                                     color: Colors.grey.shade700,
//                                   ),
//                                 ),
//                                 SizedBox(height: isDesktop ? 8 : 6),
//                                 Container(
//                                   width: double.infinity,
//                                   decoration: BoxDecoration(
//                                     color: Colors.grey.shade50,
//                                     borderRadius: BorderRadius.circular(isDesktop ? 12 : 8),
//                                     border: Border.all(color: Colors.grey.shade200),
//                                   ),
//                                   child: DropdownButtonHideUnderline(
//                                     child: DropdownButton<String>(
//                                       isExpanded: true,
//                                       value: selectedSubCategoryFilter,
//                                       padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12),
//                                       icon: Icon(
//                                         Icons.arrow_drop_down, 
//                                         size: isDesktop ? 24 : 20, 
//                                         color: Colors.grey.shade600
//                                       ),
//                                       items: [
//                                         DropdownMenuItem(
//                                           value: null,
//                                           child: Text(
//                                             'All Sub-Categories',
//                                             style: TextStyle(
//                                               fontSize: isDesktop ? 14 : 12, 
//                                               color: Colors.grey.shade600
//                                             ),
//                                           ),
//                                         ),
//                                         ...subCategories
//                                             .where((sc) => selectedCategoryFilter == null || 
//                                                 sc['category_id'].toString() == selectedCategoryFilter)
//                                             .map((subCategory) {
//                                           return DropdownMenuItem(
//                                             value: subCategory['id'].toString(),
//                                             child: Text(
//                                               subCategory['name'],
//                                               style: TextStyle(
//                                                 fontSize: isDesktop ? 14 : 12, 
//                                                 fontWeight: FontWeight.w500
//                                               ),
//                                             ),
//                                           );
//                                         }).toList(),
//                                       ],
//                                       onChanged: (value) {
//                                         setState(() {
//                                           selectedSubCategoryFilter = value;
//                                         });
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                       SizedBox(height: isDesktop ? 16 : 12),

//                       // Results Count
//                       Row(
//                         children: [
//                           Text(
//                             '${filteredProducts.length} product${filteredProducts.length == 1 ? '' : 's'} found',
//                             style: TextStyle(
//                               fontSize: isDesktop ? 14 : 12,
//                               color: Colors.grey.shade600,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                           const Spacer(),
//                           if (selectedCategoryFilter != null || selectedSubCategoryFilter != null || searchQuery.isNotEmpty)
//                             TextButton(
//                               onPressed: () {
//                                 setState(() {
//                                   selectedCategoryFilter = null;
//                                   selectedSubCategoryFilter = null;
//                                   searchQuery = '';
//                                 });
//                               },
//                               style: TextButton.styleFrom(
//                                 padding: EdgeInsets.symmetric(
//                                   horizontal: isDesktop ? 12 : 8, 
//                                   vertical: isDesktop ? 8 : 4
//                                 ),
//                                 minimumSize: Size.zero,
//                               ),
//                               child: Text(
//                                 'Clear filters',
//                                 style: TextStyle(
//                                   fontSize: isDesktop ? 14 : 12, 
//                                   color: Colors.grey.shade600
//                                 ),
//                               ),
//                             ),
//                         ],
//                       ),
//                       SizedBox(height: isDesktop ? 16 : 12),

//                       // Products List
//                       if (filteredProducts.isEmpty)
//                         Expanded(
//                           child: Center(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(
//                                   Icons.inventory_2_outlined,
//                                   size: isDesktop ? 64 : 48,
//                                   color: Colors.grey.shade400,
//                                 ),
//                                 SizedBox(height: isDesktop ? 16 : 12),
//                                 Text(
//                                   'No products found',
//                                   style: TextStyle(
//                                     fontSize: isDesktop ? 20 : 16,
//                                     color: Colors.grey.shade600,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         )
//                       else
//                         Expanded(
//                           child: RefreshIndicator(
//                             onRefresh: _fetchData,
//                             child: ListView.builder(
//                               physics: const AlwaysScrollableScrollPhysics(),
//                               itemCount: filteredProducts.length,
//                               itemBuilder: (context, index) {
//                                 final product = filteredProducts[index];
//                                 return _buildProductCard(product, screenWidth);
//                               },
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//     );
//   }

//   Widget _buildProductCard(Map<String, dynamic> product, double screenWidth) {
//     final isTablet = screenWidth >= 600;
//     final isDesktop = screenWidth >= 1024;
//     final productColor = _getProductColor(product['name'] ?? 'Product');
    
//     return Container(
//       margin: EdgeInsets.only(bottom: isDesktop ? 16 : 12),
//       child: Stack(
//         children: [
//           // Background Card
//           Card(
//             elevation: 2,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
//             ),
//             child: Container(
//               width: double.infinity,
//               padding: EdgeInsets.all(isDesktop ? 20 : 16),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
//                 color: Colors.white,
//               ),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Color Bar and Icon
//                   Container(
//                     width: isDesktop ? 6 : 4,
//                     height: isDesktop ? 70 : 60,
//                     decoration: BoxDecoration(
//                       color: productColor,
//                       borderRadius: BorderRadius.circular(isDesktop ? 3 : 2),
//                     ),
//                   ),
//                   SizedBox(width: isDesktop ? 16 : 12),
                  
//                   // Emoji/Icon Container
//                   Container(
//                     width: isDesktop ? 60 : 50,
//                     height: isDesktop ? 60 : 50,
//                     decoration: BoxDecoration(
//                       color: productColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     ),
//                     child: Center(
//                       child: Text(
//                         product['emoji'] ?? '📦',
//                         style: TextStyle(fontSize: isDesktop ? 24 : 20),
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: isDesktop ? 16 : 12),
                  
//                   // Product Info
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Product Name and Actions (for mobile)
//                         if (!isTablet) ...[
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   product['name'] ?? 'Unnamed Product',
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: isDesktop ? 20 : 16,
//                                     color: Colors.black87,
//                                   ),
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ),
//                               SizedBox(width: 8),
//                               _buildActionButtons(product, screenWidth, false),
//                             ],
//                           ),
//                         ] else ...[
//                           // For tablet and desktop - name only, actions are positioned absolutely
//                           Text(
//                             product['name'] ?? 'Unnamed Product',
//                             style: TextStyle(
//                               fontWeight: FontWeight.w600,
//                               fontSize: isDesktop ? 20 : 16,
//                               color: Colors.black87,
//                             ),
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ],
//                         SizedBox(height: isDesktop ? 8 : 4),
                        
//                         // Category & Sub Category
//                         Wrap(
//                           spacing: isDesktop ? 8 : 6,
//                           runSpacing: isDesktop ? 6 : 4,
//                           children: [
//                             Container(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: isDesktop ? 12 : 8, 
//                                 vertical: isDesktop ? 4 : 2
//                               ),
//                               decoration: BoxDecoration(
//                                 color: Colors.blue.shade50,
//                                 borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                               ),
//                               child: Text(
//                                 getCategoryName(product['category_id']),
//                                 style: TextStyle(
//                                   fontSize: isDesktop ? 12 : 10,
//                                   fontWeight: FontWeight.w500,
//                                   color: Colors.blue.shade800,
//                                 ),
//                               ),
//                             ),
//                             if (product['sub_category_id'] != null)
//                               Container(
//                                 padding: EdgeInsets.symmetric(
//                                   horizontal: isDesktop ? 12 : 8, 
//                                   vertical: isDesktop ? 4 : 2
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: Colors.green.shade50,
//                                   borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                                 ),
//                                 child: Text(
//                                   getSubCategoryName(product['sub_category_id']),
//                                   style: TextStyle(
//                                     fontSize: isDesktop ? 12 : 10,
//                                     fontWeight: FontWeight.w500,
//                                     color: Colors.green.shade800,
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                         SizedBox(height: isDesktop ? 12 : 8),
                        
//                         // Product Details Grid
//                         GridView.count(
//                           shrinkWrap: true,
//                           physics: const NeverScrollableScrollPhysics(),
//                           crossAxisCount: isDesktop ? 4 : 2,
//                           childAspectRatio: isDesktop ? 2.5 : 3.5,
//                           crossAxisSpacing: isDesktop ? 12 : 8,
//                           mainAxisSpacing: isDesktop ? 8 : 4,
//                           children: [
//                             _buildDetailItem('Size', product['size'] ?? 'N/A', Icons.aspect_ratio, productColor, screenWidth),
//                             _buildDetailItem('Material', product['material'] ?? 'N/A', Icons.texture, productColor, screenWidth),
//                             _buildDetailItem('Treatment', product['treatment'] ?? 'N/A', Icons.clean_hands, productColor, screenWidth),
//                             _buildDetailItem('Packing', product['packing'] ?? 'N/A', Icons.inventory_2, productColor, screenWidth),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
          
//           // Tablet and Desktop action buttons (positioned absolutely)
//           if (isTablet)
//             Positioned(
//               top: isDesktop ? 20 : 16,
//               right: isDesktop ? 20 : 16,
//               child: _buildActionButtons(product, screenWidth, true),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildActionButtons(Map<String, dynamic> product, double screenWidth, bool isPositioned) {
//     final isDesktop = screenWidth >= 1024;
//     final buttonSize = isDesktop ? 40.0 : (screenWidth >= 600 ? 36.0 : 32.0);
//     final iconSize = isDesktop ? 20.0 : (screenWidth >= 600 ? 18.0 : 16.0);
    
//     return Container(
//       decoration: isPositioned
//           ? BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(isDesktop ? 12 : 10),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 6,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             )
//           : null,
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Edit Button
//           Container(
//             width: buttonSize,
//             height: buttonSize,
//             margin: EdgeInsets.all(isDesktop ? 6 : 4),
//             decoration: BoxDecoration(
//               color: Colors.blue.shade50,
//               borderRadius: BorderRadius.circular(isDesktop ? 10 : 8),
//               border: Border.all(color: Colors.blue.shade100, width: 1),
//             ),
//             child: IconButton(
//               padding: EdgeInsets.zero,
//               icon: Icon(
//                 Icons.edit,
//                 size: iconSize,
//                 color: Colors.blue.shade700,
//               ),
//               onPressed: () => _showEditProductBottomSheet(product),
//             ),
//           ),
          
//           // Delete Button
//           Container(
//             width: buttonSize,
//             height: buttonSize,
//             margin: EdgeInsets.all(isDesktop ? 6 : 4),
//             decoration: BoxDecoration(
//               color: Colors.red.shade50,
//               borderRadius: BorderRadius.circular(isDesktop ? 10 : 8),
//               border: Border.all(color: Colors.red.shade100, width: 1),
//             ),
//             child: IconButton(
//               padding: EdgeInsets.zero,
//               icon: Icon(
//                 Icons.delete,
//                 size: iconSize,
//                 color: Colors.red.shade700,
//               ),
//               onPressed: () => _showDeleteConfirmation(product['id']),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDetailItem(String label, String value, IconData icon, Color color, double screenWidth) {
//     final isDesktop = screenWidth >= 1024;
    
//     return Row(
//       children: [
//         Icon(
//           icon, 
//           size: isDesktop ? 16 : 12, 
//           color: color.withOpacity(0.7)
//         ),
//         SizedBox(width: isDesktop ? 8 : 4),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: isDesktop ? 11 : 9,
//                   color: Colors.grey.shade600,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               Text(
//                 value,
//                 style: TextStyle(
//                   fontSize: isDesktop ? 12 : 10,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.black87,
//                 ),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   void _showDeleteConfirmation(int id) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(
//           'Delete Product',
//           style: TextStyle(fontSize: MediaQuery.of(context).size.width >= 600 ? 20 : 18),
//         ),
//         content: Text(
//           'Are you sure you want to delete this product? This action cannot be undone.',
//           style: TextStyle(fontSize: MediaQuery.of(context).size.width >= 600 ? 16 : 14),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text(
//               'Cancel', 
//               style: TextStyle(
//                 fontSize: MediaQuery.of(context).size.width >= 600 ? 16 : 14,
//                 color: Colors.grey.shade600
//               ),
//             ),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _deleteProduct(id);
//             },
//             child: Text(
//               'Delete', 
//               style: TextStyle(
//                 fontSize: MediaQuery.of(context).size.width >= 600 ? 16 : 14,
//                 color: Colors.red
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class ProductBottomSheet extends StatefulWidget {
//   final Map<String, dynamic>? product;
//   final List<dynamic> categories;
//   final List<dynamic> subCategories;
//   final Function(Map<String, dynamic>) onSave;

//   const ProductBottomSheet({
//     super.key,
//     this.product,
//     required this.categories,
//     required this.subCategories,
//     required this.onSave,
//   });

//   @override
//   State<ProductBottomSheet> createState() => _ProductBottomSheetState();
// }

// class _ProductBottomSheetState extends State<ProductBottomSheet> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _sizeController = TextEditingController();
//   final _materialController = TextEditingController();
//   final _treatmentController = TextEditingController();
//   final _packingController = TextEditingController();
//   final _emojiController = TextEditingController();
//   String? _selectedCategoryId;
//   String? _selectedSubCategoryId;

//   @override
//   void initState() {
//     super.initState();
//     if (widget.product != null) {
//       _nameController.text = widget.product!['name'] ?? '';
//       _sizeController.text = widget.product!['size'] ?? '';
//       _materialController.text = widget.product!['material'] ?? '';
//       _treatmentController.text = widget.product!['treatment'] ?? '';
//       _packingController.text = widget.product!['packing'] ?? '';
//       _emojiController.text = widget.product!['emoji'] ?? '';
//       _selectedCategoryId = widget.product!['category_id']?.toString();
//       _selectedSubCategoryId = widget.product!['sub_category_id']?.toString();
//     }
//   }

//   List<dynamic> get filteredSubCategories {
//     if (_selectedCategoryId == null) return [];
//     return widget.subCategories.where((sc) => sc['category_id'].toString() == _selectedCategoryId).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isDesktop = screenWidth >= 1024;
    
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: Text(
//           widget.product == null ? 'Add New Product' : 'Edit Product',
//           style: TextStyle(
//             fontWeight: FontWeight.w600, 
//             fontSize: isDesktop ? 22 : 18,
//             color: Colors.black87, // Added text color
//           ),
//         ),
//         centerTitle: true,
//         backgroundColor: Colors.white,
//         elevation: 0,
//         foregroundColor: Colors.black,
//         actions: [
//           IconButton(
//             icon: Icon(Icons.close, size: isDesktop ? 28 : 24, color: Colors.black87),
//             onPressed: () => Navigator.pop(context),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(isDesktop ? 32 : screenWidth * 0.05),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Product Name
//               Text(
//                 'Product Name *',
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 14,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.black87, // Changed to darker color
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextFormField(
//                 controller: _nameController,
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 16,
//                   color: Colors.black87, // Added text color
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Enter product name',
//                   hintStyle: TextStyle(
//                     fontSize: isDesktop ? 16 : 14,
//                     color: Colors.grey.shade600, // Hint text color
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     borderSide: BorderSide(color: Colors.grey.shade400),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
//                   ),
//                   filled: true,
//                   fillColor: Colors.grey.shade50,
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: isDesktop ? 20 : 16,
//                     vertical: isDesktop ? 18 : 14,
//                   ),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter product name';
//                   }
//                   return null;
//                 },
//               ),
//               SizedBox(height: isDesktop ? 24 : 16),

//               // Category
//               Text(
//                 'Category *',
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 14,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.black87, // Changed to darker color
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade50,
//                   borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                   border: Border.all(color: Colors.grey.shade400),
//                 ),
//                 child: DropdownButtonHideUnderline(
//                   child: DropdownButtonFormField<String>(
//                     style: TextStyle(
//                       fontSize: isDesktop ? 18 : 16,
//                       color: Colors.black87, // Added text color
//                     ),
//                     dropdownColor: Colors.white,
//                     icon: Icon(
//                       Icons.arrow_drop_down,
//                       color: Colors.grey.shade600,
//                       size: isDesktop ? 28 : 24,
//                     ),
//                     decoration: InputDecoration(
//                       border: InputBorder.none,
//                       contentPadding: EdgeInsets.symmetric(
//                         horizontal: isDesktop ? 20 : 16,
//                         vertical: isDesktop ? 16 : 12,
//                       ),
//                     ),
//                     value: _selectedCategoryId,
//                     items: [
//                       DropdownMenuItem(
//                         value: null,
//                         child: Text(
//                           'Select a category',
//                           style: TextStyle(
//                             fontSize: isDesktop ? 16 : 14,
//                             color: Colors.grey.shade600,
//                           ),
//                         ),
//                       ),
//                       ...widget.categories.map((category) {
//                         return DropdownMenuItem(
//                           value: category['id'].toString(),
//                           child: Text(
//                             category['name'],
//                             style: TextStyle(
//                               fontSize: isDesktop ? 18 : 16,
//                               fontWeight: FontWeight.w500,
//                               color: Colors.black87, // Added text color
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ],
//                     onChanged: (value) {
//                       setState(() {
//                         _selectedCategoryId = value;
//                         _selectedSubCategoryId = null;
//                       });
//                     },
//                     validator: (value) {
//                       if (value == null) {
//                         return 'Please select a category';
//                       }
//                       return null;
//                     },
//                   ),
//                 ),
//               ),
//               SizedBox(height: isDesktop ? 24 : 16),

//               // Sub Category
//               Text(
//                 'Sub Category',
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 14,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.black87, // Changed to darker color
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade50,
//                   borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                   border: Border.all(color: Colors.grey.shade400),
//                 ),
//                 child: DropdownButtonHideUnderline(
//                   child: DropdownButtonFormField<String>(
//                     style: TextStyle(
//                       fontSize: isDesktop ? 18 : 16,
//                       color: Colors.black87, // Added text color
//                     ),
//                     dropdownColor: Colors.white,
//                     icon: Icon(
//                       Icons.arrow_drop_down,
//                       color: Colors.grey.shade600,
//                       size: isDesktop ? 28 : 24,
//                     ),
//                     decoration: InputDecoration(
//                       border: InputBorder.none,
//                       contentPadding: EdgeInsets.symmetric(
//                         horizontal: isDesktop ? 20 : 16,
//                         vertical: isDesktop ? 16 : 12,
//                       ),
//                     ),
//                     value: _selectedSubCategoryId,
//                     items: [
//                       DropdownMenuItem(
//                         value: null,
//                         child: Text(
//                           'No sub-category',
//                           style: TextStyle(
//                             fontSize: isDesktop ? 16 : 14,
//                             color: Colors.grey.shade600,
//                           ),
//                         ),
//                       ),
//                       ...filteredSubCategories.map((subCategory) {
//                         return DropdownMenuItem(
//                           value: subCategory['id'].toString(),
//                           child: Text(
//                             subCategory['name'],
//                             style: TextStyle(
//                               fontSize: isDesktop ? 18 : 16,
//                               fontWeight: FontWeight.w500,
//                               color: Colors.black87, // Added text color
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ],
//                     onChanged: (value) {
//                       setState(() {
//                         _selectedSubCategoryId = value;
//                       });
//                     },
//                   ),
//                 ),
//               ),
//               SizedBox(height: isDesktop ? 24 : 16),

//               // Emoji and Size Row
//               Row(
//                 children: [
//                   Expanded(
//                     flex: 1,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Emoji',
//                           style: TextStyle(
//                             fontSize: isDesktop ? 18 : 14,
//                             fontWeight: FontWeight.w500,
//                             color: Colors.black87, // Changed to darker color
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         TextFormField(
//                           controller: _emojiController,
//                           style: TextStyle(
//                             fontSize: isDesktop ? 18 : 16,
//                             color: Colors.black87, // Added text color
//                           ),
//                           decoration: InputDecoration(
//                             hintText: '📦',
//                             hintStyle: TextStyle(
//                               color: Colors.grey.shade600,
//                             ),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                               borderSide: BorderSide(color: Colors.grey.shade400),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                               borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
//                             ),
//                             filled: true,
//                             fillColor: Colors.grey.shade50,
//                             contentPadding: EdgeInsets.symmetric(
//                               horizontal: isDesktop ? 20 : 16,
//                               vertical: isDesktop ? 18 : 14,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   SizedBox(width: isDesktop ? 20 : screenWidth * 0.04),
//                   Expanded(
//                     flex: 2,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Size',
//                           style: TextStyle(
//                             fontSize: isDesktop ? 18 : 14,
//                             fontWeight: FontWeight.w500,
//                             color: Colors.black87, // Changed to darker color
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         TextFormField(
//                           controller: _sizeController,
//                           style: TextStyle(
//                             fontSize: isDesktop ? 18 : 16,
//                             color: Colors.black87, // Added text color
//                           ),
//                           decoration: InputDecoration(
//                             hintText: 'Enter size',
//                             hintStyle: TextStyle(
//                               fontSize: isDesktop ? 16 : 14,
//                               color: Colors.grey.shade600,
//                             ),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                               borderSide: BorderSide(color: Colors.grey.shade400),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                               borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
//                             ),
//                             filled: true,
//                             fillColor: Colors.grey.shade50,
//                             contentPadding: EdgeInsets.symmetric(
//                               horizontal: isDesktop ? 20 : 16,
//                               vertical: isDesktop ? 18 : 14,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: isDesktop ? 24 : 16),

//               // Material
//               Text(
//                 'Material',
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 14,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.black87, // Changed to darker color
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextFormField(
//                 controller: _materialController,
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 16,
//                   color: Colors.black87, // Added text color
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Enter material',
//                   hintStyle: TextStyle(
//                     fontSize: isDesktop ? 16 : 14,
//                     color: Colors.grey.shade600,
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     borderSide: BorderSide(color: Colors.grey.shade400),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
//                   ),
//                   filled: true,
//                   fillColor: Colors.grey.shade50,
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: isDesktop ? 20 : 16,
//                     vertical: isDesktop ? 18 : 14,
//                   ),
//                 ),
//               ),
//               SizedBox(height: isDesktop ? 24 : 16),

//               // Treatment
//               Text(
//                 'Treatment',
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 14,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.black87, // Changed to darker color
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextFormField(
//                 controller: _treatmentController,
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 16,
//                   color: Colors.black87, // Added text color
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Enter treatment',
//                   hintStyle: TextStyle(
//                     fontSize: isDesktop ? 16 : 14,
//                     color: Colors.grey.shade600,
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     borderSide: BorderSide(color: Colors.grey.shade400),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
//                   ),
//                   filled: true,
//                   fillColor: Colors.grey.shade50,
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: isDesktop ? 20 : 16,
//                     vertical: isDesktop ? 18 : 14,
//                   ),
//                 ),
//               ),
//               SizedBox(height: isDesktop ? 24 : 16),

//               // Packing
//               Text(
//                 'Packing',
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 14,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.black87, // Changed to darker color
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextFormField(
//                 controller: _packingController,
//                 style: TextStyle(
//                   fontSize: isDesktop ? 18 : 16,
//                   color: Colors.black87, // Added text color
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Enter packing details',
//                   hintStyle: TextStyle(
//                     fontSize: isDesktop ? 16 : 14,
//                     color: Colors.grey.shade600,
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     borderSide: BorderSide(color: Colors.grey.shade400),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
//                   ),
//                   filled: true,
//                   fillColor: Colors.grey.shade50,
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: isDesktop ? 20 : 16,
//                     vertical: isDesktop ? 18 : 14,
//                   ),
//                 ),
//               ),
//               SizedBox(height: isDesktop ? 32 : 24),

//               // Save Button
//               SizedBox(
//                 width: double.infinity,
//                 height: isDesktop ? 60 : 50,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     if (_formKey.currentState!.validate()) {
//                       final productData = {
//                         'name': _nameController.text,
//                         'category_id': int.parse(_selectedCategoryId!),
//                         'emoji': _emojiController.text,
//                         'sub_category_id': _selectedSubCategoryId != null ? int.parse(_selectedSubCategoryId!) : null,
//                         'size': _sizeController.text,
//                         'material': _materialController.text,
//                         'treatment': _treatmentController.text,
//                         'packing': _packingController.text,
//                       };
//                       widget.onSave(productData);
//                     }
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade600,
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
//                     ),
//                     elevation: 2,
//                   ),
//                   child: Text(
//                     widget.product == null ? 'Create Product' : 'Update Product',
//                     style: TextStyle(
//                       fontSize: isDesktop ? 20 : 16,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//               SizedBox(height: isDesktop ? 20 : 16),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:IBadmin/services.dart';
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<dynamic> products = [];
  List<dynamic> categories = [];
  List<dynamic> subCategories = [];
  bool isLoading = true;
  String errorMessage = '';
  String searchQuery = '';
  String? selectedCategoryFilter;
  String? selectedSubCategoryFilter;

  // Predefined options
  final List<String> sizeOptions = [
    '1 Seater',
    '2 Seater',
    '3 Seater',
    'Child\'s',
    'Double',
    'Hand',
    'King',
    'Ladies',
    'Large',
    'more than 1.5m',
    'per kg',
    'per m',
    'per m2',
    'Single',
    'Standard',
    'Super King',
    'Tea',
    'up to 1.5m'
  ];

  final List<String> materialOptions = [
    'Blackout',
    'Cashmere',
    'Dinner',
    'Evening / Delicate',
    'Feather',
    'Gown',
    'Heavy-lined',
    'IB',
    'Leather',
    'Leather Trim',
    'Leather/Suede',
    'Linen',
    'Medium-lined',
    'Net',
    'Non-lined',
    'Sheepskin',
    'Silk',
    'Silk/Beads',
    'Standard',
    'Suede'
  ];

  final List<String> treatmentOptions = [
    'Clean',
    'Dry Clean',
    'None',
    'Press Only',
    'Repair',
    'Wash & Fold',
    'Wash & Press'
  ];

  final List<String> packingOptions = [
    'Bag',
    'Folded',
    'Hanger',
    'Hanger, Folded'
  ];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
      
      final [productsData, categoriesData, subCategoriesData] = await Future.wait([
        ApiService.getProducts(),
        ApiService.getCategories(),
        ApiService.getSubCategories(),
      ]);
      
      setState(() {
        products = productsData;
        categories = categoriesData;
        subCategories = subCategoriesData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
      _showErrorSnackbar('Failed to load data: $e');
    }
  }

  void _showAddProductBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: ProductBottomSheet(
          categories: categories,
          subCategories: subCategories,
          sizeOptions: sizeOptions,
          materialOptions: materialOptions,
          treatmentOptions: treatmentOptions,
          packingOptions: packingOptions,
          onSave: _createProduct,
        ),
      ),
    );
  }

  Future<void> _createProduct(Map<String, dynamic> productData) async {
    try {
      final newProduct = await ApiService.createProduct(productData);
      setState(() {
        products.add(newProduct);
      });
      Navigator.pop(context);
      _showSuccessSnackbar('Product created successfully');
    } catch (e) {
      _showErrorSnackbar('Failed to create product: $e');
    }
  }

  void _showEditProductBottomSheet(Map<String, dynamic> product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: ProductBottomSheet(
          product: product,
          categories: categories,
          subCategories: subCategories,
          sizeOptions: sizeOptions,
          materialOptions: materialOptions,
          treatmentOptions: treatmentOptions,
          packingOptions: packingOptions,
          onSave: (updatedData) => _updateProduct(product['id'], updatedData),
        ),
      ),
    );
  }

  Future<void> _updateProduct(int id, Map<String, dynamic> productData) async {
    try {
      final updatedProduct = await ApiService.updateProduct(id, productData);
      setState(() {
        final index = products.indexWhere((p) => p['id'] == id);
        if (index != -1) {
          products[index] = updatedProduct;
        }
      });
      Navigator.pop(context);
      _showSuccessSnackbar('Product updated successfully');
    } catch (e) {
      _showErrorSnackbar('Failed to update product: $e');
    }
  }

  Future<void> _deleteProduct(int id) async {
    try {
      await ApiService.deleteProduct(id);
      setState(() {
        products.removeWhere((p) => p['id'] == id);
      });
      _showSuccessSnackbar('Product deleted successfully');
    } catch (e) {
      _showErrorSnackbar('Failed to delete product: $e');
    }
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<dynamic> get filteredProducts {
    var filtered = products;
    
    if (selectedCategoryFilter != null) {
      filtered = filtered.where((p) => p['category_id'].toString() == selectedCategoryFilter).toList();
    }
    
    if (selectedSubCategoryFilter != null) {
      filtered = filtered.where((p) => p['sub_category_id']?.toString() == selectedSubCategoryFilter).toList();
    }
    
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((product) {
        final name = product['name'].toString().toLowerCase();
        final material = product['material']?.toString().toLowerCase() ?? '';
        return name.contains(searchQuery.toLowerCase()) || 
               material.contains(searchQuery.toLowerCase());
      }).toList();
    }
    
    return filtered;
  }

  String getCategoryName(int categoryId) {
    final category = categories.firstWhere(
      (cat) => cat['id'] == categoryId,
      orElse: () => {'name': 'Unknown Category'},
    );
    return category['name'];
  }

  String getSubCategoryName(int? subCategoryId) {
    if (subCategoryId == null) return 'No Sub-Category';
    final subCategory = subCategories.firstWhere(
      (sc) => sc['id'] == subCategoryId,
      orElse: () => {'name': 'Unknown Sub-Category'},
    );
    return subCategory['name'];
  }

  // Color generator based on product name for consistent colors
  Color _getProductColor(String productName) {
    final colors = [
      Color(0xFFFF6B6B), // Red
      Color(0xFF4ECDC4), // Teal
      Color(0xFFFFD166), // Yellow
      Color(0xFF06D6A0), // Green
      Color(0xFF118AB2), // Blue
      Color(0xFF9D4EDD), // Purple
      Color(0xFFFF9E64), // Orange
      Color(0xFF5A189A), // Deep Purple
    ];
    final index = productName.hashCode % colors.length;
    return colors[index];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;
    final isDesktop = screenWidth >= 1024;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'Products & Pricing',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: isDesktop ? 24 : 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.blue.shade700, size: isDesktop ? 28 : 24),
            onPressed: _fetchData,
          ),
          IconButton(
            icon: Icon(Icons.add, color: Colors.blue.shade700, size: isDesktop ? 28 : 24),
            onPressed: _showAddProductBottomSheet,
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading Products...',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: isDesktop ? 80 : 64, color: Colors.red.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'Error Loading Products',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.red.shade700,
                          fontSize: isDesktop ? 24 : 20,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
                        child: Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: isDesktop ? 16 : 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _fetchData,
                        icon: Icon(Icons.refresh, size: isDesktop ? 20 : 16),
                        label: Text('Try Again', style: TextStyle(fontSize: isDesktop ? 16 : 14)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade600,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 32 : 24,
                            vertical: isDesktop ? 16 : 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: EdgeInsets.all(isDesktop ? 24 : isTablet ? 20 : 16),
                  child: Column(
                    children: [
                      // Search Bar
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search products by name or material...',
                            prefixIcon: Icon(Icons.search, color: Colors.grey.shade500, size: isDesktop ? 24 : 20),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: isDesktop ? 20 : 16,
                              vertical: isDesktop ? 18 : 12,
                            ),
                            hintStyle: TextStyle(fontSize: isDesktop ? 16 : 14),
                          ),
                          style: TextStyle(fontSize: isDesktop ? 16 : 14),
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Compact Filters Section
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(isDesktop ? 16 : 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Category Filter
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Category',
                                  style: TextStyle(
                                    fontSize: isDesktop ? 14 : 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                SizedBox(height: isDesktop ? 8 : 6),
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(isDesktop ? 12 : 8),
                                    border: Border.all(color: Colors.grey.shade200),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      isExpanded: true,
                                      value: selectedCategoryFilter,
                                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12),
                                      icon: Icon(
                                        Icons.arrow_drop_down, 
                                        size: isDesktop ? 24 : 20, 
                                        color: Colors.grey.shade600
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: null,
                                          child: Text(
                                            'All Categories',
                                            style: TextStyle(
                                              fontSize: isDesktop ? 14 : 12, 
                                              color: Colors.grey.shade600
                                            ),
                                          ),
                                        ),
                                        ...categories.map((category) {
                                          return DropdownMenuItem(
                                            value: category['id'].toString(),
                                            child: Text(
                                              category['name'],
                                              style: TextStyle(
                                                fontSize: isDesktop ? 14 : 12, 
                                                fontWeight: FontWeight.w500
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          selectedCategoryFilter = value;
                                          selectedSubCategoryFilter = null;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: isDesktop ? 16 : 10),
                            
                            // Sub Category Filter
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sub Category',
                                  style: TextStyle(
                                    fontSize: isDesktop ? 14 : 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                SizedBox(height: isDesktop ? 8 : 6),
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(isDesktop ? 12 : 8),
                                    border: Border.all(color: Colors.grey.shade200),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      isExpanded: true,
                                      value: selectedSubCategoryFilter,
                                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12),
                                      icon: Icon(
                                        Icons.arrow_drop_down, 
                                        size: isDesktop ? 24 : 20, 
                                        color: Colors.grey.shade600
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: null,
                                          child: Text(
                                            'All Sub-Categories',
                                            style: TextStyle(
                                              fontSize: isDesktop ? 14 : 12, 
                                              color: Colors.grey.shade600
                                            ),
                                          ),
                                        ),
                                        ...subCategories
                                            .where((sc) => selectedCategoryFilter == null || 
                                                sc['category_id'].toString() == selectedCategoryFilter)
                                            .map((subCategory) {
                                          return DropdownMenuItem(
                                            value: subCategory['id'].toString(),
                                            child: Text(
                                              subCategory['name'],
                                              style: TextStyle(
                                                fontSize: isDesktop ? 14 : 12, 
                                                fontWeight: FontWeight.w500
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          selectedSubCategoryFilter = value;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isDesktop ? 16 : 12),

                      // Results Count
                      Row(
                        children: [
                          Text(
                            '${filteredProducts.length} product${filteredProducts.length == 1 ? '' : 's'} found',
                            style: TextStyle(
                              fontSize: isDesktop ? 14 : 12,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          if (selectedCategoryFilter != null || selectedSubCategoryFilter != null || searchQuery.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  selectedCategoryFilter = null;
                                  selectedSubCategoryFilter = null;
                                  searchQuery = '';
                                });
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isDesktop ? 12 : 8, 
                                  vertical: isDesktop ? 8 : 4
                                ),
                                minimumSize: Size.zero,
                              ),
                              child: Text(
                                'Clear filters',
                                style: TextStyle(
                                  fontSize: isDesktop ? 14 : 12, 
                                  color: Colors.grey.shade600
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: isDesktop ? 16 : 12),

                      // Products List
                      if (filteredProducts.isEmpty)
                        Expanded(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: isDesktop ? 64 : 48,
                                  color: Colors.grey.shade400,
                                ),
                                SizedBox(height: isDesktop ? 16 : 12),
                                Text(
                                  'No products found',
                                  style: TextStyle(
                                    fontSize: isDesktop ? 20 : 16,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: _fetchData,
                            child: ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: filteredProducts.length,
                              itemBuilder: (context, index) {
                                final product = filteredProducts[index];
                                return _buildProductCard(product, screenWidth);
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product, double screenWidth) {
    final isTablet = screenWidth >= 600;
    final isDesktop = screenWidth >= 1024;
    final productColor = _getProductColor(product['name'] ?? 'Product');
    
    return Container(
      margin: EdgeInsets.only(bottom: isDesktop ? 16 : 12),
      child: Stack(
        children: [
          // Background Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
            ),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(isDesktop ? 20 : 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
                color: Colors.white,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Color Bar and Icon
                  Container(
                    width: isDesktop ? 6 : 4,
                    height: isDesktop ? 70 : 60,
                    decoration: BoxDecoration(
                      color: productColor,
                      borderRadius: BorderRadius.circular(isDesktop ? 3 : 2),
                    ),
                  ),
                  SizedBox(width: isDesktop ? 16 : 12),
                  
                  // Emoji/Icon Container
                  Container(
                    width: isDesktop ? 60 : 50,
                    height: isDesktop ? 60 : 50,
                    decoration: BoxDecoration(
                      color: productColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                    ),
                    child: Center(
                      child: Text(
                        product['emoji'] ?? '📦',
                        style: TextStyle(fontSize: isDesktop ? 24 : 20),
                      ),
                    ),
                  ),
                  SizedBox(width: isDesktop ? 16 : 12),
                  
                  // Product Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Name and Actions (for mobile)
                        if (!isTablet) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  product['name'] ?? 'Unnamed Product',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: isDesktop ? 20 : 16,
                                    color: Colors.black87,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 8),
                              _buildActionButtons(product, screenWidth, false),
                            ],
                          ),
                        ] else ...[
                          // For tablet and desktop - name only, actions are positioned absolutely
                          Text(
                            product['name'] ?? 'Unnamed Product',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: isDesktop ? 20 : 16,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        SizedBox(height: isDesktop ? 8 : 4),
                        
                        // Category & Sub Category
                        Wrap(
                          spacing: isDesktop ? 8 : 6,
                          runSpacing: isDesktop ? 6 : 4,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: isDesktop ? 12 : 8, 
                                vertical: isDesktop ? 4 : 2
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                              ),
                              child: Text(
                                getCategoryName(product['category_id']),
                                style: TextStyle(
                                  fontSize: isDesktop ? 12 : 10,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.blue.shade800,
                                ),
                              ),
                            ),
                            if (product['sub_category_id'] != null)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isDesktop ? 12 : 8, 
                                  vertical: isDesktop ? 4 : 2
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                                ),
                                child: Text(
                                  getSubCategoryName(product['sub_category_id']),
                                  style: TextStyle(
                                    fontSize: isDesktop ? 12 : 10,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.green.shade800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: isDesktop ? 12 : 8),
                        
                        // Product Details Grid
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: isDesktop ? 4 : 2,
                          childAspectRatio: isDesktop ? 2.5 : 3.5,
                          crossAxisSpacing: isDesktop ? 12 : 8,
                          mainAxisSpacing: isDesktop ? 8 : 4,
                          children: [
                            _buildDetailItem('Size', product['size'] ?? 'N/A', Icons.aspect_ratio, productColor, screenWidth),
                            _buildDetailItem('Material', product['material'] ?? 'N/A', Icons.texture, productColor, screenWidth),
                            _buildDetailItem('Treatment', product['treatment'] ?? 'N/A', Icons.clean_hands, productColor, screenWidth),
                            _buildDetailItem('Packing', product['packing'] ?? 'N/A', Icons.inventory_2, productColor, screenWidth),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Tablet and Desktop action buttons (positioned absolutely)
          if (isTablet)
            Positioned(
              top: isDesktop ? 20 : 16,
              right: isDesktop ? 20 : 16,
              child: _buildActionButtons(product, screenWidth, true),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> product, double screenWidth, bool isPositioned) {
    final isDesktop = screenWidth >= 1024;
    final buttonSize = isDesktop ? 40.0 : (screenWidth >= 600 ? 36.0 : 32.0);
    final iconSize = isDesktop ? 20.0 : (screenWidth >= 600 ? 18.0 : 16.0);
    
    return Container(
      decoration: isPositioned
          ? BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(isDesktop ? 12 : 10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            )
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Edit Button
          Container(
            width: buttonSize,
            height: buttonSize,
            margin: EdgeInsets.all(isDesktop ? 6 : 4),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(isDesktop ? 10 : 8),
              border: Border.all(color: Colors.blue.shade100, width: 1),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.edit,
                size: iconSize,
                color: Colors.blue.shade700,
              ),
              onPressed: () => _showEditProductBottomSheet(product),
            ),
          ),
          
          // Delete Button
          Container(
            width: buttonSize,
            height: buttonSize,
            margin: EdgeInsets.all(isDesktop ? 6 : 4),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(isDesktop ? 10 : 8),
              border: Border.all(color: Colors.red.shade100, width: 1),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.delete,
                size: iconSize,
                color: Colors.red.shade700,
              ),
              onPressed: () => _showDeleteConfirmation(product['id']),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon, Color color, double screenWidth) {
    final isDesktop = screenWidth >= 1024;
    
    return Row(
      children: [
        Icon(
          icon, 
          size: isDesktop ? 16 : 12, 
          color: color.withOpacity(0.7)
        ),
        SizedBox(width: isDesktop ? 8 : 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isDesktop ? 11 : 9,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: isDesktop ? 12 : 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Product',
          style: TextStyle(fontSize: MediaQuery.of(context).size.width >= 600 ? 20 : 18),
        ),
        content: Text(
          'Are you sure you want to delete this product? This action cannot be undone.',
          style: TextStyle(fontSize: MediaQuery.of(context).size.width >= 600 ? 16 : 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel', 
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width >= 600 ? 16 : 14,
                color: Colors.grey.shade600
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteProduct(id);
            },
            child: Text(
              'Delete', 
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width >= 600 ? 16 : 14,
                color: Colors.red
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProductBottomSheet extends StatefulWidget {
  final Map<String, dynamic>? product;
  final List<dynamic> categories;
  final List<dynamic> subCategories;
  final List<String> sizeOptions;
  final List<String> materialOptions;
  final List<String> treatmentOptions;
  final List<String> packingOptions;
  final Function(Map<String, dynamic>) onSave;

  const ProductBottomSheet({
    super.key,
    this.product,
    required this.categories,
    required this.subCategories,
    required this.sizeOptions,
    required this.materialOptions,
    required this.treatmentOptions,
    required this.packingOptions,
    required this.onSave,
  });

  @override
  State<ProductBottomSheet> createState() => _ProductBottomSheetState();
}

class _ProductBottomSheetState extends State<ProductBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emojiController = TextEditingController();
  String? _selectedCategoryId;
  String? _selectedSubCategoryId;
  
  // Selected options for checkboxes
  final Set<String> _selectedSizes = {};
  final Set<String> _selectedMaterials = {};
  final Set<String> _selectedTreatments = {};
  final Set<String> _selectedPackings = {};

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!['name'] ?? '';
      _emojiController.text = widget.product!['emoji'] ?? '';
      _selectedCategoryId = widget.product!['category_id']?.toString();
      _selectedSubCategoryId = widget.product!['sub_category_id']?.toString();
      
      // Parse existing values into selected sets
      _parseExistingValues();
    }
  }

  void _parseExistingValues() {
    if (widget.product != null) {
      // Parse size
      if (widget.product!['size'] != null) {
        _selectedSizes.addAll(widget.product!['size'].toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
      }
      
      // Parse material
      if (widget.product!['material'] != null) {
        _selectedMaterials.addAll(widget.product!['material'].toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
      }
      
      // Parse treatment
      if (widget.product!['treatment'] != null) {
        _selectedTreatments.addAll(widget.product!['treatment'].toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
      }
      
      // Parse packing
      if (widget.product!['packing'] != null) {
        _selectedPackings.addAll(widget.product!['packing'].toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
      }
    }
  }

  List<dynamic> get filteredSubCategories {
    if (_selectedCategoryId == null) return [];
    return widget.subCategories.where((sc) => sc['category_id'].toString() == _selectedCategoryId).toList();
  }

  void _showChecklistDialog({
    required String title,
    required List<String> options,
    required Set<String> selectedOptions,
    required Function(Set<String>) onConfirm,
  }) {
    final tempSelected = Set<String>.from(selectedOptions);
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(title),
            content: Container(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options[index];
                  return CheckboxListTile(
                    title: Text(option),
                    value: tempSelected.contains(option),
                    onChanged: (value) {
                      setDialogState(() {
                        if (value == true) {
                          tempSelected.add(option);
                        } else {
                          tempSelected.remove(option);
                        }
                      });
                    },
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  onConfirm(tempSelected);
                  Navigator.pop(context);
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildChecklistField({
    required String label,
    required String value,
    required Set<String> selectedOptions,
    required List<String> options,
    required Function(Set<String>) onOptionsSelected,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1024;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isDesktop ? 18 : 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _showChecklistDialog(
            title: 'Select $label',
            options: options,
            selectedOptions: selectedOptions,
            onConfirm: onOptionsSelected,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 20 : 16,
              vertical: isDesktop ? 18 : 14,
            ),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value.isEmpty ? 'Select $label' : value,
                    style: TextStyle(
                      fontSize: isDesktop ? 18 : 16,
                      color: value.isEmpty ? Colors.grey.shade600 : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: Colors.grey.shade600,
                  size: isDesktop ? 28 : 24,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1024;
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'Add New Product' : 'Edit Product',
          style: TextStyle(
            fontWeight: FontWeight.w600, 
            fontSize: isDesktop ? 22 : 18,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: Icon(Icons.close, size: isDesktop ? 28 : 24, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isDesktop ? 32 : screenWidth * 0.05),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Name
              Text(
                'Product Name *',
                style: TextStyle(
                  fontSize: isDesktop ? 18 : 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                style: TextStyle(
                  fontSize: isDesktop ? 18 : 16,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter product name',
                  hintStyle: TextStyle(
                    fontSize: isDesktop ? 16 : 14,
                    color: Colors.grey.shade600,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                    borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 20 : 16,
                    vertical: isDesktop ? 18 : 14,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter product name';
                  }
                  return null;
                },
              ),
              SizedBox(height: isDesktop ? 24 : 16),

              // Category
              Text(
                'Category *',
                style: TextStyle(
                  fontSize: isDesktop ? 18 : 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButtonFormField<String>(
                    style: TextStyle(
                      fontSize: isDesktop ? 18 : 16,
                      color: Colors.black87,
                    ),
                    dropdownColor: Colors.white,
                    icon: Icon(
                      Icons.arrow_drop_down,
                      color: Colors.grey.shade600,
                      size: isDesktop ? 28 : 24,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 20 : 16,
                        vertical: isDesktop ? 16 : 12,
                      ),
                    ),
                    value: _selectedCategoryId,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(
                          'Select a category',
                          style: TextStyle(
                            fontSize: isDesktop ? 16 : 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      ...widget.categories.map((category) {
                        return DropdownMenuItem(
                          value: category['id'].toString(),
                          child: Text(
                            category['name'],
                            style: TextStyle(
                              fontSize: isDesktop ? 18 : 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoryId = value;
                        _selectedSubCategoryId = null;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select a category';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              SizedBox(height: isDesktop ? 24 : 16),

              // Sub Category
              Text(
                'Sub Category',
                style: TextStyle(
                  fontSize: isDesktop ? 18 : 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButtonFormField<String>(
                    style: TextStyle(
                      fontSize: isDesktop ? 18 : 16,
                      color: Colors.black87,
                    ),
                    dropdownColor: Colors.white,
                    icon: Icon(
                      Icons.arrow_drop_down,
                      color: Colors.grey.shade600,
                      size: isDesktop ? 28 : 24,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 20 : 16,
                        vertical: isDesktop ? 16 : 12,
                      ),
                    ),
                    value: _selectedSubCategoryId,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(
                          'No sub-category',
                          style: TextStyle(
                            fontSize: isDesktop ? 16 : 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      ...filteredSubCategories.map((subCategory) {
                        return DropdownMenuItem(
                          value: subCategory['id'].toString(),
                          child: Text(
                            subCategory['name'],
                            style: TextStyle(
                              fontSize: isDesktop ? 18 : 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedSubCategoryId = value;
                      });
                    },
                  ),
                ),
              ),
              SizedBox(height: isDesktop ? 24 : 16),

              // Emoji
              Text(
                'Emoji',
                style: TextStyle(
                  fontSize: isDesktop ? 18 : 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emojiController,
                style: TextStyle(
                  fontSize: isDesktop ? 18 : 16,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  hintText: '📦',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                    borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 20 : 16,
                    vertical: isDesktop ? 18 : 14,
                  ),
                ),
              ),
              SizedBox(height: isDesktop ? 24 : 16),

              // Size Checklist
              _buildChecklistField(
                label: 'Size',
                value: _selectedSizes.join(', '),
                selectedOptions: _selectedSizes,
                options: widget.sizeOptions,
                onOptionsSelected: (selected) {
                  setState(() {
                    _selectedSizes.clear();
                    _selectedSizes.addAll(selected);
                  });
                },
              ),
              SizedBox(height: isDesktop ? 24 : 16),

              // Material Checklist
              _buildChecklistField(
                label: 'Material',
                value: _selectedMaterials.join(', '),
                selectedOptions: _selectedMaterials,
                options: widget.materialOptions,
                onOptionsSelected: (selected) {
                  setState(() {
                    _selectedMaterials.clear();
                    _selectedMaterials.addAll(selected);
                  });
                },
              ),
              SizedBox(height: isDesktop ? 24 : 16),

              // Treatment Checklist
              _buildChecklistField(
                label: 'Treatment',
                value: _selectedTreatments.join(', '),
                selectedOptions: _selectedTreatments,
                options: widget.treatmentOptions,
                onOptionsSelected: (selected) {
                  setState(() {
                    _selectedTreatments.clear();
                    _selectedTreatments.addAll(selected);
                  });
                },
              ),
              SizedBox(height: isDesktop ? 24 : 16),

              // Packing Checklist
              _buildChecklistField(
                label: 'Packing',
                value: _selectedPackings.join(', '),
                selectedOptions: _selectedPackings,
                options: widget.packingOptions,
                onOptionsSelected: (selected) {
                  setState(() {
                    _selectedPackings.clear();
                    _selectedPackings.addAll(selected);
                  });
                },
              ),
              SizedBox(height: isDesktop ? 32 : 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: isDesktop ? 60 : 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final productData = {
                        'name': _nameController.text,
                        'category_id': int.parse(_selectedCategoryId!),
                        'emoji': _emojiController.text,
                        'sub_category_id': _selectedSubCategoryId != null ? int.parse(_selectedSubCategoryId!) : null,
                        'size': _selectedSizes.join(', '),
                        'material': _selectedMaterials.join(', '),
                        'treatment': _selectedTreatments.join(', '),
                        'packing': _selectedPackings.join(', '),
                      };
                      widget.onSave(productData);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(isDesktop ? 16 : 12),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    widget.product == null ? 'Create Product' : 'Update Product',
                    style: TextStyle(
                      fontSize: isDesktop ? 20 : 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: isDesktop ? 20 : 16),
            ],
          ),
        ),
      ),
    );
  }
}