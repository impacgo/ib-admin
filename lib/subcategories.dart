
// import 'package:flutter/material.dart';
// import 'package:laundry_management/services.dart';

// class SubCategoriesScreen extends StatefulWidget {
//   const SubCategoriesScreen({super.key});

//   @override
//   State<SubCategoriesScreen> createState() => _SubCategoriesScreenState();
// }

// class _SubCategoriesScreenState extends State<SubCategoriesScreen> {
//   List<dynamic> subCategories = [];
//   List<dynamic> categories = [];
//   bool isLoading = true;
//   String errorMessage = '';
//   String searchQuery = '';
//   String? selectedCategoryFilter;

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
      
//       final [subCategoriesData, categoriesData] = await Future.wait([
//         ApiService.getSubCategories(),
//         ApiService.getCategories(),
//       ]);
      
//       setState(() {
//         subCategories = subCategoriesData;
//         categories = categoriesData;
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

//   void _showAddSubCategoryDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => SubCategoryDialog(
//         categories: categories,
//         onSave: _createSubCategory,
//       ),
//     );
//   }

//   Future<void> _createSubCategory(Map<String, dynamic> subCategoryData) async {
//   try {
//     print('🔍 BEFORE sending to API - subCategoryData:');
//     print('   Keys: ${subCategoryData.keys.toList()}');
//     print('   Values: $subCategoryData');
    
//     // Check if there's an ID field in the incoming data
//     if (subCategoryData.containsKey('id')) {
//       print('⚠️ WARNING: ID field found in subCategoryData before API call!');
//       print('   ID value: ${subCategoryData['id']}');
//     }
    
//     final newSubCategory = await ApiService.createSubCategory(subCategoryData);
    
//     print('✅ Successfully created sub-category: $newSubCategory');
    
//     setState(() {
//       subCategories.insert(0, newSubCategory);
//     });
//     _showSuccessSnackbar('Sub-category created successfully');
//   } catch (e) {
//     print('❌ Error in _createSubCategory: $e');
//     _showErrorSnackbar('Failed to create sub-category: $e');
//   }
// }

//   void _showEditSubCategoryDialog(Map<String, dynamic> subCategory) {
//     showDialog(
//       context: context,
//       builder: (context) => SubCategoryDialog(
//         subCategory: subCategory,
//         categories: categories,
//         onSave: (updatedData) => _updateSubCategory(subCategory['id'], updatedData),
//       ),
//     );
//   }

//   Future<void> _updateSubCategory(int id, Map<String, dynamic> subCategoryData) async {
//     try {
//       final updatedSubCategory = await ApiService.updateSubCategory(id, subCategoryData);
//       setState(() {
//         final index = subCategories.indexWhere((sc) => sc['id'] == id);
//         if (index != -1) {
//           subCategories[index] = updatedSubCategory;
//         }
//       });
//       _showSuccessSnackbar('Sub-category updated successfully');
//     } catch (e) {
//       _showErrorSnackbar('Failed to update sub-category: $e');
//     }
//   }

//   Future<void> _deleteSubCategory(int id) async {
//     try {
//       await ApiService.deleteSubCategory(id);
//       setState(() {
//         subCategories.removeWhere((sc) => sc['id'] == id);
//       });
//       _showSuccessSnackbar('Sub-category deleted successfully');
//     } catch (e) {
//       _showErrorSnackbar('Failed to delete sub-category: $e');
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

//   List<dynamic> get filteredSubCategories {
//     var filtered = subCategories;
    
//     if (selectedCategoryFilter != null) {
//       filtered = filtered.where((sc) => sc['category_id'].toString() == selectedCategoryFilter).toList();
//     }
    
//     if (searchQuery.isNotEmpty) {
//       filtered = filtered.where((subCategory) {
//         final name = subCategory['name'].toString().toLowerCase();
//         final description = subCategory['description']?.toString().toLowerCase() ?? '';
//         final categoryName = subCategory['category_name']?.toString().toLowerCase() ?? '';
        
//         return name.contains(searchQuery.toLowerCase()) || 
//                description.contains(searchQuery.toLowerCase()) ||
//                categoryName.contains(searchQuery.toLowerCase());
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

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       appBar: AppBar(
//         title: const Text('Sub Categories'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _fetchData,
//           ),
//           IconButton(
//             icon: const Icon(Icons.add),
//             onPressed: _showAddSubCategoryDialog,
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
//                         'Error Loading Sub-Categories',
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
//                       // Search and Filter Row
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(12),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.grey.withOpacity(0.1),
//                                     blurRadius: 8,
//                                     offset: const Offset(0, 2),
//                                   ),
//                                 ],
//                               ),
//                               child: TextField(
//                                 decoration: const InputDecoration(
//                                   hintText: 'Search sub categories...',
//                                   prefixIcon: Icon(Icons.search),
//                                   border: InputBorder.none,
//                                   contentPadding: EdgeInsets.symmetric(horizontal: 16),
//                                 ),
//                                 onChanged: (value) {
//                                   setState(() {
//                                     searchQuery = value;
//                                   });
//                                 },
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Container(
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.grey.withOpacity(0.1),
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 2),
//                                 ),
//                               ],
//                             ),
//                             child: DropdownButtonHideUnderline(
//                               child: DropdownButton<String>(
//                                 value: selectedCategoryFilter,
//                                 hint: const Padding(
//                                   padding: EdgeInsets.symmetric(horizontal: 12),
//                                   child: Text('Filter'),
//                                 ),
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
//                                   });
//                                 },
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
                      
//                       // Statistics Card
//                       _buildStatisticsCard(),
//                       const SizedBox(height: 16),
                      
//                       // Sub Categories List
//                       if (filteredSubCategories.isEmpty)
//                         const Expanded(
//                           child: Center(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(Icons.category_outlined, size: 64, color: Colors.grey),
//                                 SizedBox(height: 16),
//                                 Text(
//                                   'No sub-categories found',
//                                   style: TextStyle(fontSize: 16, color: Colors.grey),
//                                 ),
//                                 SizedBox(height: 8),
//                                 Text(
//                                   'Add a new sub-category to get started',
//                                   style: TextStyle(color: Colors.grey),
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
//                               itemCount: filteredSubCategories.length,
//                               itemBuilder: (context, index) {
//                                 final subCategory = filteredSubCategories[index];
//                                 return _buildSubCategoryCard(subCategory);
//                               },
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//     );
//   }

//   Widget _buildStatisticsCard() {
//     return Card(
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceAround,
//           children: [
//             _buildStatItem('Total', subCategories.length, Icons.category),
//             _buildStatItem(
//               'Filtered', 
//               filteredSubCategories.length, 
//               Icons.filter_list
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatItem(String label, int count, IconData icon) {
//     return Column(
//       children: [
//         Icon(icon, color: Colors.blue, size: 24),
//         const SizedBox(height: 4),
//         Text(
//           count.toString(),
//           style: const TextStyle(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: Colors.blue,
//           ),
//         ),
//         Text(
//           label,
//           style: const TextStyle(
//             fontSize: 12,
//             color: Colors.grey,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSubCategoryCard(Map<String, dynamic> subCategory) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       child: ListTile(
//         leading: Container(
//           width: 50,
//           height: 50,
//           decoration: BoxDecoration(
//             color: Colors.blue.shade50,
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: const Center(
//             child: Icon(Icons.category, color: Colors.blue),
//           ),
//         ),
//         title: Text(
//           subCategory['name'] ?? 'Unnamed Sub-Category',
//           style: const TextStyle(
//             fontWeight: FontWeight.w600,
//             fontSize: 16,
//           ),
//         ),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(subCategory['description'] ?? 'No description'),
//             const SizedBox(height: 4),
//             Chip(
//               label: Text(
//                 subCategory['category_name'] ?? getCategoryName(subCategory['category_id']),
//                 style: const TextStyle(fontSize: 12),
//               ),
//               backgroundColor: Colors.blue.shade50,
//             ),
//           ],
//         ),
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             IconButton(
//               icon: const Icon(Icons.edit, color: Colors.blue),
//               onPressed: () => _showEditSubCategoryDialog(subCategory),
//             ),
//             IconButton(
//               icon: const Icon(Icons.delete, color: Colors.red),
//               onPressed: () => _showDeleteConfirmation(subCategory['id']),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showDeleteConfirmation(int id) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Sub-Category'),
//         content: const Text('Are you sure you want to delete this sub-category? This action cannot be undone.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _deleteSubCategory(id);
//             },
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class SubCategoryDialog extends StatefulWidget {
//   final Map<String, dynamic>? subCategory;
//   final List<dynamic> categories;
//   final Function(Map<String, dynamic>) onSave;

//   const SubCategoryDialog({
//     super.key,
//     this.subCategory,
//     required this.categories,
//     required this.onSave,
//   });

//   @override
//   State<SubCategoryDialog> createState() => _SubCategoryDialogState();
// }

// class _SubCategoryDialogState extends State<SubCategoryDialog> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   String? _selectedCategoryId;

//   @override
//   void initState() {
//     super.initState();
//     if (widget.subCategory != null) {
//       _nameController.text = widget.subCategory!['name'] ?? '';
//       _descriptionController.text = widget.subCategory!['description'] ?? '';
//       _selectedCategoryId = widget.subCategory!['category_id']?.toString();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: Text(widget.subCategory == null ? 'Add Sub Category' : 'Edit Sub Category'),
//       content: SingleChildScrollView(
//         child: Form(
//           key: _formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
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
//               TextFormField(
//                 controller: _nameController,
//                 decoration: const InputDecoration(
//                   labelText: 'Name *',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter sub-category name';
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _descriptionController,
//                 decoration: const InputDecoration(
//                   labelText: 'Description',
//                   border: OutlineInputBorder(),
//                 ),
//                 maxLines: 3,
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
//               // Create data WITHOUT any ID field
//               final subCategoryData = {
//                 'name': _nameController.text.trim(),
//                 'description': _descriptionController.text.trim(),
//                 'category_id': int.parse(_selectedCategoryId!),
//               };
              
//               print('Sending sub-category data: $subCategoryData');
//               widget.onSave(subCategoryData);
//               Navigator.pop(context);
//             }
//           },
//           child: const Text('Save'),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:IBadmin/services.dart';
class SubCategoriesScreen extends StatefulWidget {
  const SubCategoriesScreen({super.key});
  @override
  State<SubCategoriesScreen> createState() => _SubCategoriesScreenState();
}
class _SubCategoriesScreenState extends State<SubCategoriesScreen> {
  List<dynamic> subCategories = [];
  List<dynamic> categories = [];
  bool isLoading = true;
  String errorMessage = '';
  String searchQuery = '';
  String? selectedCategoryFilter;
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
      final [subCategoriesData, categoriesData] = await Future.wait([
        ApiService.getSubCategories(),
        ApiService.getCategories(),
      ]);
      setState(() {
        subCategories = subCategoriesData;
        categories = categoriesData;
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

  void _showAddSubCategoryDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SubCategoryBottomSheet(
        categories: categories,
        onSave: _createSubCategory,
      ),
    );
  }

  Future<void> _createSubCategory(Map<String, dynamic> subCategoryData) async {
    try {
      print('🔍 BEFORE sending to API - subCategoryData:');
      print('   Keys: ${subCategoryData.keys.toList()}');
      print('   Values: $subCategoryData');
      
      if (subCategoryData.containsKey('id')) {
        print('⚠️ WARNING: ID field found in subCategoryData before API call!');
        print('   ID value: ${subCategoryData['id']}');
      }
      
      final newSubCategory = await ApiService.createSubCategory(subCategoryData);
      
      print('✅ Successfully created sub-category: $newSubCategory');
      
      setState(() {
        subCategories.insert(0, newSubCategory);
      });
      _showSuccessSnackbar('Sub-category created successfully');
    } catch (e) {
      print('❌ Error in _createSubCategory: $e');
      _showErrorSnackbar('Failed to create sub-category: $e');
    }
  }

  void _showEditSubCategoryDialog(Map<String, dynamic> subCategory) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SubCategoryBottomSheet(
        subCategory: subCategory,
        categories: categories,
        onSave: (updatedData) => _updateSubCategory(subCategory['id'], updatedData),
      ),
    );
  }

  Future<void> _updateSubCategory(int id, Map<String, dynamic> subCategoryData) async {
    try {
      final updatedSubCategory = await ApiService.updateSubCategory(id, subCategoryData);
      setState(() {
        final index = subCategories.indexWhere((sc) => sc['id'] == id);
        if (index != -1) {
          subCategories[index] = updatedSubCategory;
        }
      });
      _showSuccessSnackbar('Sub-category updated successfully');
    } catch (e) {
      _showErrorSnackbar('Failed to update sub-category: $e');
    }
  }

  Future<void> _deleteSubCategory(int id) async {
    try {
      await ApiService.deleteSubCategory(id);
      setState(() {
        subCategories.removeWhere((sc) => sc['id'] == id);
      });
      _showSuccessSnackbar('Sub-category deleted successfully');
    } catch (e) {
      _showErrorSnackbar('Failed to delete sub-category: $e');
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

  List<dynamic> get filteredSubCategories {
    var filtered = subCategories;
    
    if (selectedCategoryFilter != null) {
      filtered = filtered.where((sc) => sc['category_id'].toString() == selectedCategoryFilter).toList();
    }
    
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((subCategory) {
        final name = subCategory['name'].toString().toLowerCase();
        final description = subCategory['description']?.toString().toLowerCase() ?? '';
        final categoryName = subCategory['category_name']?.toString().toLowerCase() ?? '';
        
        return name.contains(searchQuery.toLowerCase()) || 
               description.contains(searchQuery.toLowerCase()) ||
               categoryName.contains(searchQuery.toLowerCase());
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Sub Categories',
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
            onPressed: _showAddSubCategoryDialog,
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
            'Loading Sub-Categories',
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
              'Unable to Load Sub-Categories',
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
          // Search and Filter Row
          Row(
            children: [
              Expanded(
                child: Container(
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
                      hintText: 'Search sub categories...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedCategoryFilter,
                    hint: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Filter',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All Categories'),
                      ),
                      ...categories.map((category) {
                        return DropdownMenuItem(
                          value: category['id'].toString(),
                          child: Text(category['name']),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedCategoryFilter = value;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Statistics Card
          _buildStatisticsCard(),
          const SizedBox(height: 16),
          
          // Sub Categories Count
          if (subCategories.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: [
                  Text(
                    '${filteredSubCategories.length} ${filteredSubCategories.length == 1 ? 'sub-category' : 'sub-categories'}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const Spacer(),
                  if (searchQuery.isNotEmpty || selectedCategoryFilter != null)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          searchQuery = '';
                          selectedCategoryFilter = null;
                        });
                      },
                      child: Text(
                        'Clear filters',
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
          
          // Sub Categories List
          if (filteredSubCategories.isEmpty && searchQuery.isNotEmpty)
            _buildEmptyState('No sub-categories found for "$searchQuery"')
          else if (filteredSubCategories.isEmpty && selectedCategoryFilter != null)
            _buildEmptyState('No sub-categories in selected category')
          else if (filteredSubCategories.isEmpty && subCategories.isEmpty)
            _buildEmptyState('No sub-categories available')
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchData,
                backgroundColor: Colors.white,
                color: Colors.blue.shade600,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: filteredSubCategories.length,
                  itemBuilder: (context, index) {
                    final subCategory = filteredSubCategories[index];
                    return _buildSubCategoryCard(subCategory);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Expanded(
      child: Center(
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
                Icons.category_outlined,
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
            if (subCategories.isEmpty)
              TextButton(
                onPressed: _showAddSubCategoryDialog,
                child: Text(
                  'Create your first sub-category',
                  style: TextStyle(
                    color: Colors.blue.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade50, Colors.purple.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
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
            _buildStatItem('Total', subCategories.length, Icons.category, Colors.blue),
            _buildStatItem(
              'Filtered', 
              filteredSubCategories.length, 
              Icons.filter_list,
              Colors.purple
            ),
            _buildStatItem(
              'Categories', 
              categories.length, 
              Icons.layers,
              Colors.green
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int count, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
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

  Widget _buildSubCategoryCard(Map<String, dynamic> subCategory) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon Container
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.blue.shade100, Colors.blue.shade200],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(Icons.category, color: Colors.white, size: 24),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Sub Category Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subCategory['name'] ?? 'Unnamed Sub-Category',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subCategory['description'] ?? 'No description',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          subCategory['category_name'] ?? getCategoryName(subCategory['category_id']),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.w500,
                          ),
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
                      onPressed: () => _showEditSubCategoryDialog(subCategory),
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
                      onPressed: () => _showDeleteConfirmation(subCategory['id']),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Sub-Category',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to delete this sub-category? This action cannot be undone.',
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
              _deleteSubCategory(id);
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

class SubCategoryBottomSheet extends StatefulWidget {
  final Map<String, dynamic>? subCategory;
  final List<dynamic> categories;
  final Function(Map<String, dynamic>) onSave;

  const SubCategoryBottomSheet({
    super.key,
    this.subCategory,
    required this.categories,
    required this.onSave,
  });

  @override
  State<SubCategoryBottomSheet> createState() => _SubCategoryBottomSheetState();
}

class _SubCategoryBottomSheetState extends State<SubCategoryBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    if (widget.subCategory != null) {
      _nameController.text = widget.subCategory!['name'] ?? '';
      _descriptionController.text = widget.subCategory!['description'] ?? '';
      _selectedCategoryId = widget.subCategory!['category_id']?.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.subCategory != null;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isEditing ? 'Edit Sub-Category' : 'Add Sub-Category',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _saveSubCategory,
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
              const SizedBox(height: 16),
              
              // Form
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Category Dropdown
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Category *',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        value: _selectedCategoryId,
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Select a category'),
                          ),
                          ...widget.categories.map((category) {
                            return DropdownMenuItem(
                              value: category['id'].toString(),
                              child: Text(category['name']),
                            );
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedCategoryId = value;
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
                    const SizedBox(height: 16),
                    
                    // Name Field
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Sub-Category Name *',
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
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      style: const TextStyle(fontSize: 16),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter sub-category name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Description Field
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description',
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
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      maxLines: 3,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _saveSubCategory() {
    if (_formKey.currentState!.validate()) {
      final subCategoryData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category_id': int.parse(_selectedCategoryId!),
      };
      
      print('Sending sub-category data: $subCategoryData');
      widget.onSave(subCategoryData);
      Navigator.pop(context);
    }
  }
}