import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as path;


class UserDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const UserDetailsScreen({super.key, required this.user});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  bool _isUpdatingPassword = false;
  bool _showPasswordFields = false;
  bool _isDeleting = false;
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _managerNameController;
  late TextEditingController _managerIdController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;
  final ImagePicker _picker = ImagePicker();
 XFile? _pickedImage;
 String? _uploadedImageUrl;
 bool _isUploadingImage = false;


  final String baseUrl = base.baseUrl;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user['name']);
    _usernameController = TextEditingController(text: widget.user['username']);
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    
    // Initialize controllers for both user types
    _managerNameController = TextEditingController();
    _managerIdController = TextEditingController();

    // Set values based on user type
    if (widget.user['type'] == 'manager') {
      // For managers, show their own details in manager fields
      _managerNameController.text = widget.user['name'] ?? '';
      _managerIdController.text = widget.user['full_id'] ?? widget.user['id'] ?? '';
    } else {
      // For drivers, show actual manager details
      _managerNameController.text = widget.user['manager_name'] ?? '';
      _managerIdController.text = widget.user['manager_id'] ?? '';
    }
  }

  Future<void> _updatePassword() async {
    if (_newPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a new password!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("New password and confirm password do not match!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_newPasswordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password must be at least 6 characters long!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isUpdatingPassword = true);

    try {
      // Prepare password update data for both driver and manager
      Map<String, dynamic> passwordData = {
        'username': _usernameController.text,
        'newPassword': _newPasswordController.text,
      };

      // Determine endpoint based on user type
      String endpoint = widget.user['type'] == 'manager' 
          ? '$baseUrl/updatePassword'  // Manager endpoint
          : '$baseUrl/driver/update-password';  // Driver endpoint

      // Make API call to update password
      final response = await http.put(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(passwordData),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        // Handle both response formats
        bool success = responseData['success'] == true || 
                      responseData['message'] != null;
        
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(responseData['message'] ?? "Password updated successfully!"),
              backgroundColor: Colors.green,
            ),
          );
          // Clear password fields and hide them
          _newPasswordController.clear();
          _confirmPasswordController.clear();
          setState(() {
            _showPasswordFields = false;
          });
        } else {
          throw Exception(responseData['error'] ?? 'Failed to update password');
        }
      } else {
        throw Exception(responseData['error'] ?? 
                       responseData['message'] ?? 
                       'Failed to update password');
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to update password: $error"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isUpdatingPassword = false);
    }
  }
  Future<void> _pickImage() async {
  final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
  if (picked == null) return;

  setState(() => _pickedImage = picked);
  await _uploadImage();
}

Future<void> _uploadImage() async {
  if (_pickedImage == null) return;

  setState(() => _isUploadingImage = true);

  try {
    final file = File(_pickedImage!.path);
    final filename = path.basename(file.path);
    final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';

    // 1️⃣ Ask backend for pre-signed URL
    final presignResp = await http.post(
      Uri.parse('$baseUrl/get-presigned-url'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'filename': filename,
        'contentType': mimeType,
        'userId': _userId,
      }),
    );

    if (presignResp.statusCode != 200) {
      throw Exception('Failed to get presigned URL');
    }

    final presignData = json.decode(presignResp.body);
    final uploadUrl = presignData['uploadUrl'];
    final fileUrl = presignData['fileUrl'];

    // 2️⃣ Upload to S3
    final uploadResp = await http.put(
      Uri.parse(uploadUrl),
      headers: {'Content-Type': mimeType},
      body: await file.readAsBytes(),
    );

    if (uploadResp.statusCode != 200 && uploadResp.statusCode != 204) {
      throw Exception('S3 upload failed');
    }

    // 3️⃣ Optional: save image URL to DB
    await http.put(
      Uri.parse('$baseUrl/users/$_userId/avatar'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'avatar': fileUrl}),
    );

    setState(() {
      _uploadedImageUrl = fileUrl;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Image uploaded successfully')),
    );
  } catch (err) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Upload failed: $err')),
    );
  } finally {
    setState(() => _isUploadingImage = false);
  }
}


  void _togglePasswordFields() {
    setState(() {
      _showPasswordFields = !_showPasswordFields;
      if (!_showPasswordFields) {
        // Clear fields when hiding
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      }
    });
  }

  Future<void> _deleteAccount() async {
    // Show confirmation dialog
    bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Delete Account"),
          content: Text(
            "Are you sure you want to delete ${widget.user['name']}'s account? This action cannot be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                "Delete",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (!confirmDelete) return;

    setState(() => _isDeleting = true);

    try {
      // Get the full user ID for the API call
      String userId = _userId;
      
      // Determine the API endpoint based on user type
      String endpoint;
      if (widget.user['type'] == 'manager') {
        endpoint = '$baseUrl/laundry-managers/$userId';
      } else {
        endpoint = '$baseUrl/drivers/$userId';
      }

      // Make API call to delete user
      final response = await http.delete(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(responseData['message'] ?? "Account deleted successfully!"),
            backgroundColor: Colors.green,
          ),
        );
        // Navigate back to users screen
        Navigator.pop(context);
      } else if (response.statusCode == 409) {
        // Handle constraint violation (manager has drivers assigned)
        throw Exception(responseData['message'] ?? 'Cannot delete account due to existing dependencies');
      } else if (response.statusCode == 404) {
        throw Exception(responseData['message'] ?? 'User not found');
      } else if (response.statusCode == 400) {
        throw Exception(responseData['message'] ?? 'Invalid user ID format');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to delete account: ${response.statusCode}');
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to delete account: $error"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isDeleting = false);
    }
  }

  // Get the appropriate user ID based on user type
  String get _userId {
    // Use full_id for API calls (UUID format)
    return widget.user['full_id'] ?? widget.user['id'] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final bool isManager = widget.user['type'] == 'manager';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2937),
        elevation: 0,
        title: Text(
          widget.user['name'],
          style: const TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        // Removed edit button from actions
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 22),
        child: Column(
          children: [
            // ---------------- PROFILE CARD ----------------
            _premiumCard(
              "Profile",
              Column(
                children: [
                  Row(
                    children: [
                      Stack(
  alignment: Alignment.bottomRight,
  children: [
    CircleAvatar(
      radius: isMobile ? 30 : 38,
      backgroundColor: isManager ? Colors.purple.shade100 : Colors.blue.shade100,
      backgroundImage: _uploadedImageUrl != null
          ? NetworkImage(_uploadedImageUrl!)
          : null,
      child: _uploadedImageUrl == null
          ? Text(
              _nameController.text.isNotEmpty
                  ? _nameController.text[0].toUpperCase()
                  : '?',
              style: TextStyle(
                color: isManager ? Colors.purple.shade700 : Colors.blue.shade700,
                fontSize: isMobile ? 20 : 28,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    ),
    Positioned(
      bottom: 0,
      right: 0,
      child: InkWell(
        onTap: _isUploadingImage ? null : _pickImage,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
          ),
          padding: const EdgeInsets.all(6),
          child: _isUploadingImage
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.camera_alt, color: Colors.white, size: 16),
        ),
      ),
    ),
  ],
),

                      SizedBox(width: isMobile ? 12 : 16),
                      Expanded(
                        child: Text(
                          _nameController.text,
                          style: TextStyle(
                            fontSize: isMobile ? 18 : 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: isMobile ? 16 : 20),
                  
                  // ---------------- PASSWORD UPDATE SECTION ----------------
                  _buildPasswordUpdateSection(isMobile, isManager),
                ],
              ),
            ),

            SizedBox(height: isMobile ? 16 : 22),

            // ---------------- USER INFORMATION ----------------
            _premiumCard(
              "${isManager ? 'Manager' : 'Driver'} Information",
              Column(
                children: [
                  _rowLabelValue(
                    "${isManager ? 'Manager' : 'Driver'} ID", 
                    _userId,
                  ),
                  SizedBox(height: isMobile ? 10 : 12),
                  const Divider(height: 1),
                  SizedBox(height: isMobile ? 10 : 12),
                  _rowLabelValue("Role", isManager ? "Manager" : "Driver"),
                  SizedBox(height: isMobile ? 12 : 16),
                  _readOnlyField("Username", _usernameController.text, isMobile),
                  
                  // Show appropriate fields based on user type
                  if (isManager) ...[
                    // Manager-specific fields
                    SizedBox(height: isMobile ? 12 : 16),
                    _readOnlyField("Owner Name", 
                        widget.user['laundryservicename'] ?? 'Not specified', isMobile),
                    SizedBox(height: isMobile ? 12 : 16),
                    _readOnlyField("Company  Name", _managerNameController.text, isMobile),
                    SizedBox(height: isMobile ? 12 : 16),
                    _readOnlyField("Company  User ID", _managerIdController.text, isMobile),
                  ] else ...[
                    // Driver-specific fields
                    SizedBox(height: isMobile ? 12 : 16),
                    _readOnlyField("Company  Name", _managerNameController.text, isMobile),
                    SizedBox(height: isMobile ? 12 : 16),
                    _readOnlyField("Company  User ID", _managerIdController.text, isMobile),
                  ],
                ],
              ),
            ),

            SizedBox(height: isMobile ? 16 : 22),

            // ---------------- ACTIVITY ----------------
            _premiumCard(
              "Activity",
              Column(
                children: [
                  _rowLabelValue("Joined Date", widget.user['joined'] ?? "N/A"),
                  SizedBox(height: isMobile ? 10 : 12),
                  const Divider(),
                  SizedBox(height: isMobile ? 10 : 12),
                  if (!isManager)
                    _rowLabelValue(
                      "Assigned", 
                      widget.user['assigned'] == true ? "Yes" : "No"
                    ),
                  if (isManager)
                    _rowLabelValue("Account Type", "Manager"),
                ],
              ),
            ),

            SizedBox(height: isMobile ? 20 : 26),

            // ---------------- DELETE ACCOUNT BUTTON ----------------
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isDeleting ? null : _deleteAccount,
                icon: _isDeleting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.delete_outline, color: Colors.white),
                label: Text(
                  _isDeleting ? "Deleting Account..." : "Delete Account",
                  style: const TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 30 : 40,
                    vertical: isMobile ? 12 : 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordUpdateSection(bool isMobile, bool isManager) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Update Password Button (always visible)
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _togglePasswordFields,
            icon: Icon(
              _showPasswordFields ? Icons.lock_outline : Icons.lock_open,
              size: 18,
            ),
            label: Text(
              _showPasswordFields ? "Cancel Password Update" : "Update Password",
              style: TextStyle(
                fontSize: isMobile ? 14 : 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _showPasswordFields ? Colors.grey.shade500 : Colors.blue.shade700,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 20 : 30,
                vertical: isMobile ? 12 : 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // Password Fields (only visible when _showPasswordFields is true)
        if (_showPasswordFields) ...[
          SizedBox(height: isMobile ? 16 : 20),
          
          // Username display (read-only)
          _readOnlyField("Username", _usernameController.text, isMobile),
          SizedBox(height: isMobile ? 12 : 16),
          
          // New Password Field
          _passwordField(
            "New Password",
            _newPasswordController,
            isMobile,
            Icons.lock_reset,
          ),
          SizedBox(height: isMobile ? 12 : 16),
          
          // Confirm Password Field
          _passwordField(
            "Confirm New Password",
            _confirmPasswordController,
            isMobile,
            Icons.lock_reset,
          ),
          SizedBox(height: isMobile ? 16 : 20),
          
          // Update Password Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isUpdatingPassword ? null : _updatePassword,
              icon: _isUpdatingPassword
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(Icons.lock_reset, size: 18),
              label: Text(
                _isUpdatingPassword ? "Updating Password..." : "Confirm Update",
                style: TextStyle(
                  fontSize: isMobile ? 14 : 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 20 : 30,
                  vertical: isMobile ? 12 : 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _passwordField(
    String label,
    TextEditingController controller,
    bool isMobile,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isMobile ? 13 : 14,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: isMobile ? 12 : 14,
            ),
            prefixIcon: Icon(icon, color: Colors.grey.shade500, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _readOnlyField(String label, String value, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isMobile ? 13 : 14,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: isMobile ? 12 : 14,
          ),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 14 : 15,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------
  // REUSABLE MODERN UI COMPONENTS
  // ---------------------------------------------------

  Widget _premiumCard(String title, Widget child) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(MediaQuery.of(context).size.width < 600 ? 16 : 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: MediaQuery.of(context).size.width < 600 ? 16 : 17,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).size.width < 600 ? 12 : 16),
          child,
        ],
      ),
    );
  }

  Widget _rowLabelValue(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: MediaQuery.of(context).size.width < 600 ? 13 : 14,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: MediaQuery.of(context).size.width < 600 ? 14 : 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _managerNameController.dispose();
    _managerIdController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}