import 'dart:convert';
import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:http/http.dart' as http;
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
}

class ApiService {
  static const String baseUrl = base.baseUrl; // Use the imported base URL
  
  static Future<Map<String, String>> get headers async {
    return {
      'Content-Type': 'application/json',
    };
  }

  // Helper method for handling API responses and throwing structured errors
  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = json.decode(response.body);
      return data['data'] ?? data;
    } else {
      try {
        final errorJson = json.decode(response.body);
        // Look for common error keys in the response body
        final errorMessage = errorJson['error'] ?? errorJson['message'] ?? 'Unknown error';
        throw ApiException(errorMessage.toString(), statusCode: response.statusCode);
      } on FormatException {
        // Handle case where response body is not valid JSON
        throw ApiException(
          'API request failed with status ${response.statusCode}. Server response was not readable.',
          statusCode: response.statusCode,
        );
      } catch (e) {
        // Catch any other exceptions during error parsing
        throw ApiException(
          'API request failed with status ${response.statusCode}.',
          statusCode: response.statusCode,
        );
      }
    }
  }
  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: await headers,
    );
    return _handleResponse(response);
  }

  static Future<dynamic> getCategoryById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories/$id'),
      headers: await headers,
    );
    return _handleResponse(response);
  }

  static Future<dynamic> createCategory(Map<String, dynamic> category) async {
    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: await headers,
      body: json.encode(category),
    );
    return _handleResponse(response);
  }

  static Future<dynamic> updateCategory(int id, Map<String, dynamic> category) async {
    final response = await http.put(
      Uri.parse('$baseUrl/categories/$id'),
      headers: await headers,
      body: json.encode(category),
    );
    return _handleResponse(response);
  }

  static Future<void> deleteCategory(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/categories/$id'),
      headers: await headers,
    );
    // Use _handleResponse to throw a proper ApiException on non-2xx status
    try {
        _handleResponse(response);
    } catch (e) {
        if (e is ApiException) rethrow;
        throw ApiException('Failed to delete category.', statusCode: response.statusCode);
    }
  }

  // Sub Categories APIs
  static Future<List<dynamic>> getSubCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/sub-categories'),
      headers: await headers,
    );
    return _handleResponse(response);
  }

  static Future<List<dynamic>> getSubCategoriesByCategory(int categoryId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/sub-categories/category/$categoryId'),
      headers: await headers,
    );
    return _handleResponse(response);
  }

// services.dart
static Future<dynamic> createSubCategory(Map<String, dynamic> subCategory) async {
  try {
    // Deep clean the data - remove ALL possible ID fields and related metadata
    final cleanData = Map<String, dynamic>.from(subCategory);
    
    // Remove all possible ID fields
    cleanData.remove('id');
    cleanData.remove('Id');
    cleanData.remove('ID');
    cleanData.remove('_id');
    cleanData.remove('_Id');
    
    // Remove any other auto-generated fields that might cause issues
    cleanData.remove('created_at');
    cleanData.remove('updated_at');
    cleanData.remove('category_name');
    cleanData.remove('categoryName');
    
    // Log the cleaned data for debugging
    print('🚀 Creating sub-category with CLEANED data: $cleanData');
    print('📝 Original data had keys: ${subCategory.keys.toList()}');
    
    final response = await http.post(
      Uri.parse('$baseUrl/sub-categories'),
      headers: await headers,
      body: json.encode(cleanData),
    );
    
    return _handleResponse(response);
  } catch (e) {
    print('❌ Error in createSubCategory: $e');
    throw 'Failed to create sub-category: $e';
  }
}


  static Future<dynamic> updateSubCategory(int id, Map<String, dynamic> subCategory) async {
    final response = await http.put(
      Uri.parse('$baseUrl/sub-categories/$id'),
      headers: await headers,
      body: json.encode(subCategory),
    );
    return _handleResponse(response);
  }

  static Future<void> deleteSubCategory(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/sub-categories/$id'),
      headers: await headers,
    );
    try {
        _handleResponse(response);
    } catch (e) {
        if (e is ApiException) rethrow;
        throw ApiException('Failed to delete sub-category.', statusCode: response.statusCode);
    }
  }

  // Products APIs
  static Future<List<dynamic>> getProducts({
    String? categoryId,
    String? subCategoryId,
    String? search,
  }) async {
    final params = <String, String>{};
    if (categoryId != null) params['categoryId'] = categoryId;
    if (subCategoryId != null) params['subCategoryId'] = subCategoryId;
    if (search != null) params['search'] = search;
    
    final uri = Uri.parse('$baseUrl/admin/products').replace(queryParameters: params);
    final response = await http.get(uri, headers: await headers);
    
    return _handleResponse(response);
  }

  static Future<dynamic> getProductById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/products/$id'),
      headers: await headers,
    );
    return _handleResponse(response);
  }

  static Future<dynamic> createProduct(Map<String, dynamic> product) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/products'),
      headers: await headers,
      body: json.encode(product),
    );
    
    if (response.statusCode != 201) {
      print('Server error: ${response.statusCode}');
      print('Response body: ${response.body}');
    }
    
    return _handleResponse(response);
  } catch (e) {
    print('Error creating product: $e');
    rethrow;
  }
}
  static Future<dynamic> updateProduct(int id, Map<String, dynamic> product) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/products/$id'),
      headers: await headers,
      body: json.encode(product),
    );
    return _handleResponse(response);
  }

  static Future<void> deleteProduct(int id) async {
  try {
    print('🗑️ Deleting product with ID: $id');
    
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/products/$id'),
      headers: await headers,
    );

    print('📡 Delete response status: ${response.statusCode}');
    print('📡 Delete response body: ${response.body}');

    if (response.statusCode == 200) {
      print('✅ Product deleted successfully');
      return;
    } else {
      // Use _handleResponse to parse error messages consistently
      _handleResponse(response);
    }
  } catch (e) {
    print('❌ Error deleting product: $e');
    rethrow;
  }
}

  // Product User Types APIs
  static Future<List<dynamic>> getProductUserTypes() async {
    final response = await http.get(
      Uri.parse('$baseUrl/product-user-types'),
      headers: await headers,
    );
    return _handleResponse(response);
  }

  static Future<List<dynamic>> getProductUserTypesByProduct(int productId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/product-user-types/product/$productId'),
      headers: await headers,
    );
    return _handleResponse(response);
  }

  static Future<dynamic> createProductUserType(Map<String, dynamic> productUserType) async {
    final response = await http.post(
      Uri.parse('$baseUrl/product-user-types'),
      headers: await headers,
      body: json.encode(productUserType),
    );
    return _handleResponse(response);
  }

  static Future<dynamic> updateProductUserType(int productId, int userTypeId, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/product-user-types/$productId/$userTypeId'),
      headers: await headers,
      body: json.encode(data),
    );
    return _handleResponse(response);
  }

  static Future<void> deleteProductUserType(int productId, int userTypeId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/product-user-types/$productId/$userTypeId'),
      headers: await headers,
    );
    try {
        _handleResponse(response);
    } catch (e) {
        if (e is ApiException) rethrow;
        throw ApiException('Failed to delete product user type.', statusCode: response.statusCode);
    }
  }
}