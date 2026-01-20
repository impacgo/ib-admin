// import 'package:IBadmin/bussiness/commonbaseurl.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// class NewUserScreen extends StatefulWidget {
//   const NewUserScreen({super.key});

//   @override
//   State<NewUserScreen> createState() => _NewUserScreenState();
// }

// class _NewUserScreenState extends State<NewUserScreen> {
//   final _formKey = GlobalKey<FormState>();

//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController usernameController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController confirmPasswordController = TextEditingController();
//   final TextEditingController laundryServiceNameController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();


//   String selectedRole = 'Laundry service provider';
//   String? selectedManagerId;
//   List<Map<String, dynamic>> managers = [];
//   bool _showPassword = false;
//   bool _showConfirmPassword = false;
//   bool _isLoading = false;

//   final String baseUrl = base.baseUrl;

//   @override
//   void initState() {
//     super.initState();
//     _fetchManagers();
//   }

//   Future<void> _fetchManagers() async {
//     try {
//       final response = await http.get(Uri.parse("$baseUrl/api/availableManagers"));
//       if (response.statusCode == 200) {
//         setState(() {
//           managers = List<Map<String, dynamic>>.from(json.decode(response.body));
//         });
//       } else {
//         _showErrorSnackBar("Failed to load managers: ${response.statusCode}");
//       }
//     } catch (error) {
//       _showErrorSnackBar("Error loading managers: $error");
//     }
//   }

//   void _showErrorSnackBar(String message) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message)),
//       );
//     }
//   }

//   Future<void> _submitForm() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     try {
//       final Map<String, dynamic> requestData = {
//         "name": nameController.text.trim(),
//         "username": usernameController.text.trim(),
//         "password": passwordController.text.trim(),
//         "phone_number": phoneController.text.trim(),
//       };

//       if (selectedRole == 'Driver') {
//         if (selectedManagerId == null) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("Please select a manager")),
//           );
//           setState(() => _isLoading = false);
//           return;
//         }
//         requestData["manager_id"] = selectedManagerId;
//       } else {
//         // Add laundry service name for managers
//         requestData["laundryservicename"] = laundryServiceNameController.text.trim();
//       }
//       final String endpoint = selectedRole == 'Driver' ? "$baseUrl/api/addDriver" : "$baseUrl/register";
      
//       final response = await http.post(
//         Uri.parse(endpoint),
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode(requestData),
//       );

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('New $selectedRole added successfully!'),
//             backgroundColor: Colors.green,
//           ),
//         );
//         _resetForm();
//         Navigator.pop(context);
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("❌ ${data['error'] ?? 'Something went wrong'}"),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (error) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("⚠️ Failed to connect to server: $error"),
//           backgroundColor: Colors.orange,
//         ),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _resetForm() {
//     nameController.clear();
//     usernameController.clear();
//     passwordController.clear();
//     confirmPasswordController.clear();
//     laundryServiceNameController.clear();
//     selectedManagerId = null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),

//       // ---------------- APP BAR ----------------
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF1F2937),
//         elevation: 0,
//         title: Text(
//           'Add $selectedRole',
//           style: const TextStyle(color: Colors.white),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),

//       // ---------------- BODY ----------------
//       body: _isLoading 
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(24),
//         child: Center(
//           child: Container(
//             width: 650,
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.shade300.withOpacity(0.4),
//                   blurRadius: 12,
//                   offset: const Offset(0, 4),
//                 )
//               ],
//             ),

//             // ---------------- FORM ----------------
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Title
//                   Text(
//                     "Create New ${selectedRole == 'Laundry service provider' ? 'Laundry service provider' : 'Driver'} Account",
//                     style: const TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.black87,
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     selectedRole == 'Laundry service provider' 
//                       ? "Fill all required information to add a new Laundry service provider."
//                       : "Fill all required information to add a new driver.",
//                     style: const TextStyle(fontSize: 15, color: Colors.grey),
//                   ),
//                   const SizedBox(height: 28),

//                   // ---------------- ROLE DROPDOWN ----------------
//                   _sectionLabel("Select Role"),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 16, vertical: 2),
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade50,
//                       borderRadius: BorderRadius.circular(10),
//                       border: Border.all(color: Colors.grey.shade300),
//                     ),
//                     child: DropdownButtonHideUnderline(
//                       child: DropdownButton<String>(
//                         value: selectedRole,
//                         dropdownColor: Colors.white,
//                         icon: const Icon(Icons.arrow_drop_down),
//                         isExpanded: true,
//                         style: const TextStyle(
//                           fontSize: 16,
//                           color: Colors.black,
//                           fontWeight: FontWeight.w500,
//                         ),
//                         items: const [
//                           DropdownMenuItem(
//                               value: 'Laundry service provider',
//                               child: Text('Laundry service provider',
//                                   style: TextStyle(color: Colors.black))),
//                           DropdownMenuItem(
//                               value: 'Driver',
//                               child: Text('Driver',
//                                   style: TextStyle(color: Colors.black))),
//                         ],
//                         onChanged: (value) {
//                           setState(() {
//                             selectedRole = value!;
//                             selectedManagerId = null;
//                           });
//                         },
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   // ---------------- MANAGER DROPDOWN (Driver Only) ----------------
//                   if (selectedRole == 'Driver') ...[
//                     _sectionLabel("Select Laundry service provider"),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 16),
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade50,
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: Colors.grey.shade300),
//                       ),
//                       child: DropdownButtonHideUnderline(
//                         child: DropdownButton<String>(
//                           value: selectedManagerId,
//                           dropdownColor: Colors.white,
//                           icon: const Icon(Icons.arrow_drop_down),
//                           isExpanded: true,
//                           style: const TextStyle(
//                             fontSize: 16,
//                             color: Colors.black,
//                             fontWeight: FontWeight.w500,
//                           ),
//                           hint: const Text('Laundry service provider',
//                               style: TextStyle(color: Colors.black)),
//                           items: [
//                             const DropdownMenuItem<String>(
//                               value: null,
//                               child: Text('Select a Laundry service provider',
//                                   style: TextStyle(color: Colors.grey)),
//                             ),
//                             ...managers.map((manager) => DropdownMenuItem<String>(
//                               value: manager['user_id'].toString(),
//                               child: Text(
//                                 manager['name'] ?? 'Laundry service provider',
//                                 style: const TextStyle(color: Colors.black),
//                               ),
//                             )).toList(),
//                           ],
//                           onChanged: (value) {
//                             setState(() {
//                               selectedManagerId = value;
//                             });
//                           },
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                   ],

//                   // ---------------- NAME FIELD ----------------
//                   _sectionLabel(selectedRole == 'Laundry service provider' ? "Company Name" : "Driver Full Name"),
//                   _inputField(
//                     selectedRole == 'Laundry service provider' ? 'Company Name' : 'Enter driver full name', 
//                     nameController,
//                     icon: Icons.person_outline
//                   ),
//                   const SizedBox(height: 20),

//                   // ---------------- LAUNDRY SERVICE NAME (Laundry service provider Only) ----------------
//                   if (selectedRole == 'Laundry service provider') ...[
//                     _sectionLabel("Owner Name"),
//                     _inputField(
//                       'Enter owner name', 
//                       laundryServiceNameController,
//                       icon: Icons.business_center_outlined
//                     ),
//                     const SizedBox(height: 20),
//                   ],
//                   _sectionLabel("Phone Number"),
//                   _inputField('Enter phone number', phoneController, icon: Icons.phone_outlined),
//                   const SizedBox(height: 20),


//                   // ---------------- USERNAME ----------------
//                   _sectionLabel("Username"),
//                   _inputField('Username', usernameController,
//                       icon: Icons.person_outline),
//                   const SizedBox(height: 20),

//                   // ---------------- PASSWORD ----------------
//                   _sectionLabel("Password"),
//                   _passwordField(
//                     label: 'Password',
//                     controller: passwordController,
//                     obscureText: !_showPassword,
//                     onToggle: () =>
//                         setState(() => _showPassword = !_showPassword),
//                   ),
//                   const SizedBox(height: 20),

//                   _sectionLabel("Confirm Password"),
//                   _passwordField(
//                     label: 'Confirm Password',
//                     controller: confirmPasswordController,
//                     obscureText: !_showConfirmPassword,
//                     onToggle: () => setState(
//                         () => _showConfirmPassword = !_showConfirmPassword),
//                   ),
//                   const SizedBox(height: 30),

//                   // ---------------- SUBMIT BUTTON ----------------
//                   Center(
//                     child: ElevatedButton.icon(
//                       onPressed: _isLoading ? null : _submitForm,
//                       icon: const Icon(Icons.person_add_alt_1,
//                           color: Colors.white),
//                       label: _isLoading
//                           ? const SizedBox(
//                               width: 20,
//                               height: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             )
//                           : Text(
//                               'Add $selectedRole',
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.white,
//                               ),
//                             ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _isLoading 
//                             ? Colors.grey.shade400 
//                             : Colors.blue.shade700,
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 50, vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         elevation: 3,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ---------------- LABEL ----------------
//   Widget _sectionLabel(String text) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: Text(
//         text,
//         style: TextStyle(
//           fontSize: 14,
//           color: Colors.grey.shade600,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   // ---------------- INPUT FIELD ----------------
//   Widget _inputField(String label, TextEditingController controller,
//       {bool obscure = false, IconData? icon}) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscure,
//       decoration: InputDecoration(
//         prefixIcon: icon != null
//             ? Icon(icon, color: Colors.blue.shade700, size: 20)
//             : null,
//         labelText: label,
//         labelStyle: const TextStyle(color: Colors.grey),
//         filled: true,
//         fillColor: Colors.grey.shade50,
//         contentPadding:
//             const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//       ),
//       validator: (value) {
//         if (value == null || value.isEmpty) return '$label is required';
        
//         if (label == 'Username' && value.length < 3) {
//           return 'Username must be at least 3 characters';
//         }

//         if (label.contains('Laundry Service Name') && value.isEmpty) {
//           return 'Laundry service name is required';
//         }
        
//         return null;
//       },
//     );
//   }

//   // ---------------- PASSWORD FIELD ----------------
//   Widget _passwordField({
//     required String label,
//     required TextEditingController controller,
//     required bool obscureText,
//     required VoidCallback onToggle,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscureText,
//       decoration: InputDecoration(
//         prefixIcon:
//             Icon(Icons.lock_outline, color: Colors.blue.shade700, size: 20),
//         labelText: label,
//         labelStyle: const TextStyle(color: Colors.grey),
//         filled: true,
//         fillColor: Colors.grey.shade50,
//         contentPadding:
//             const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//         suffixIcon: IconButton(
//           icon: Icon(
//             obscureText ? Icons.visibility_off : Icons.visibility,
//             color: Colors.grey.shade600,
//           ),
//           onPressed: onToggle,
//         ),
//       ),
//       validator: (value) {
//         if (value == null || value.isEmpty) return '$label is required';
//         if (label == 'Password' && value.length < 6) {
//           return 'Password must be at least 6 characters';
//         }
//         if (label == 'Confirm Password' &&
//             value.trim() != passwordController.text.trim()) {
//           return 'Passwords do not match';
//         }
//         return null;
//       },
//     );
//   }

//   @override
//   void dispose() {
//     nameController.dispose();
//     usernameController.dispose();
//     passwordController.dispose();
//     confirmPasswordController.dispose();
//     laundryServiceNameController.dispose();
//     phoneController.dispose();
//     super.dispose();
//   }
// }
// // import 'dart:convert';
// // import 'dart:io';
// // import 'package:IBadmin/bussiness/commonbaseurl.dart';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:image_picker/image_picker.dart';
// // class NewUserScreen extends StatefulWidget {
// //   const NewUserScreen({super.key});
// //   @override
// //   State<NewUserScreen> createState() => _NewUserScreenState();
// // }
// // class _NewUserScreenState extends State<NewUserScreen> {
// //   final _formKey = GlobalKey<FormState>();
// //   final TextEditingController nameController = TextEditingController();
// //   final TextEditingController usernameController = TextEditingController();
// //   final TextEditingController passwordController = TextEditingController();
// //   final TextEditingController confirmPasswordController =
// //       TextEditingController();
// //   final TextEditingController laundryServiceNameController =
// //       TextEditingController();
// //   final TextEditingController phoneController = TextEditingController();

// //   String selectedRole = 'Laundry service provider';
// //   String? selectedManagerId;
// //   List<Map<String, dynamic>> managers = [];

// //   bool _showPassword = false;
// //   bool _showConfirmPassword = false;
// //   bool _isLoading = false;

// //   // ✅ PROFILE IMAGE (ONLY ADDITION)
// //   File? _profileImage;

// //   final String baseUrl = base.baseUrl;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchManagers();
// //   }

// //   Future<void> _fetchManagers() async {
// //     try {
// //       final response =
// //           await http.get(Uri.parse("$baseUrl/api/availableManagers"));
// //       if (response.statusCode == 200) {
// //         setState(() {
// //           managers =
// //               List<Map<String, dynamic>>.from(json.decode(response.body));
// //         });
// //       }
// //     } catch (_) {}
// //   }

// //   void _showErrorSnackBar(String message) {
// //     if (!mounted) return;
// //     ScaffoldMessenger.of(context)
// //         .showSnackBar(SnackBar(content: Text(message)));
// //   }

// //   // ================= IMAGE PICK =================
// //   Future<void> _pickProfileImage() async {
// //     final picker = ImagePicker();
// //     final picked =
// //         await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

// //     if (picked != null) {
// //       setState(() {
// //         _profileImage = File(picked.path);
// //       });
// //     }
// //   }

// //   // ================= UPLOAD TO S3 =================
// //   Future<String?> _uploadProfileImage(String userId) async {
// //     if (_profileImage == null) return null;

// //     final fileName = selectedRole == 'Driver'
// //         ? "drivers/$userId.jpg"
// //         : "lms/$userId.jpg";

// //     final presignRes = await http.post(
// //       Uri.parse("$baseUrl/get-presigned-url"),
// //       headers: {"Content-Type": "application/json"},
// //       body: jsonEncode({
// //         "bucket_type": "profile",
// //         "file_name": fileName,
// //         "content_type": "image/jpeg",
// //       }),
// //     );

// //     final presignData = jsonDecode(presignRes.body);

// //     await http.put(
// //       Uri.parse(presignData['uploadUrl']),
// //       headers: {"Content-Type": "image/jpeg"},
// //       body: await _profileImage!.readAsBytes(),
// //     );

// //     return presignData['fileUrl'];
// //   }

// //   // ================= SUBMIT =================
// //   Future<void> _submitForm() async {
// //     if (!_formKey.currentState!.validate()) return;

// //     setState(() => _isLoading = true);

// //     try {
// //       final Map<String, dynamic> requestData = {
// //         "name": nameController.text.trim(),
// //         "username": usernameController.text.trim(),
// //         "password": passwordController.text.trim(),
// //         "phone_number": phoneController.text.trim(),
// //       };

// //       if (selectedRole == 'Driver') {
// //         if (selectedManagerId == null) {
// //           _showErrorSnackBar("Please select a manager");
// //           setState(() => _isLoading = false);
// //           return;
// //         }
// //         requestData["manager_id"] = selectedManagerId;
// //       } else {
// //         requestData["laundryservicename"] =
// //             laundryServiceNameController.text.trim();
// //       }

// //       final endpoint = selectedRole == 'Driver'
// //           ? "$baseUrl/api/addDriver"
// //           : "$baseUrl/register";

// //       final response = await http.post(
// //         Uri.parse(endpoint),
// //         headers: {"Content-Type": "application/json"},
// //         body: jsonEncode(requestData),
// //       );

// //       final data = jsonDecode(response.body);

// //       if (response.statusCode == 200 || response.statusCode == 201) {
// //         final userId = data['user_id'];

// //         // ✅ UPLOAD IMAGE AFTER USER CREATION
// //         if (_profileImage != null) {
// //           final imageUrl =
// //               await _uploadProfileImage(userId.toString());
// //           if (imageUrl != null) {
// //             await http.put(
// //               Uri.parse("$baseUrl/api/user/profile-image"),
// //               headers: {"Content-Type": "application/json"},
// //               body: jsonEncode({
// //                 "user_id": userId,
// //                 "profile_image": imageUrl,
// //               }),
// //             );
// //           }
// //         }

// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('New $selectedRole added successfully!'),
// //             backgroundColor: Colors.green,
// //           ),
// //         );

// //         _resetForm();
// //         Navigator.pop(context);
// //       } else {
// //         _showErrorSnackBar(data['error'] ?? "Something went wrong");
// //       }
// //     } catch (_) {
// //       _showErrorSnackBar("Server error");
// //     } finally {
// //       setState(() => _isLoading = false);
// //     }
// //   }

// //   void _resetForm() {
// //     nameController.clear();
// //     usernameController.clear();
// //     passwordController.clear();
// //     confirmPasswordController.clear();
// //     laundryServiceNameController.clear();
// //     phoneController.clear();
// //     selectedManagerId = null;
// //     _profileImage = null;
// //   }

// //   // ================= UI =================
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8FAFC),
// //       appBar: AppBar(
// //         backgroundColor: const Color(0xFF1F2937),
// //         title:
// //             Text('Add $selectedRole', style: const TextStyle(color: Colors.white)),
// //         leading: IconButton(
// //           icon: const Icon(Icons.arrow_back, color: Colors.white),
// //           onPressed: () => Navigator.pop(context),
// //         ),
// //       ),
// //       body: _isLoading
// //           ? const Center(child: CircularProgressIndicator())
// //           : SingleChildScrollView(
// //               padding: const EdgeInsets.all(24),
// //               child: Center(
// //                 child: Container(
// //                   width: 650,
// //                   padding: const EdgeInsets.all(24),
// //                   decoration: BoxDecoration(
// //                     color: Colors.white,
// //                     borderRadius: BorderRadius.circular(16),
// //                   ),
// //                   child: Form(
// //                     key: _formKey,
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // ✅ PROFILE IMAGE PICKER (ONLY UI ADDITION)
// //                         Center(
// //                           child: GestureDetector(
// //                             onTap: _pickProfileImage,
// //                             child: CircleAvatar(
// //                               radius: 45,
// //                               backgroundColor: Colors.grey.shade200,
// //                               backgroundImage: _profileImage != null
// //                                   ? FileImage(_profileImage!)
// //                                   : null,
// //                               child: _profileImage == null
// //                                   ? Icon(Icons.camera_alt,
// //                                       color: Colors.grey.shade700)
// //                                   : null,
// //                             ),
// //                           ),
// //                         ),
// //                         const SizedBox(height: 24),

// //                         _sectionLabel("Select Role"),
// //                         _roleDropdown(),
// //                         const SizedBox(height: 20),

// //                         if (selectedRole == 'Driver') _managerDropdown(),

// //                         _sectionLabel("Name"),
// //                         _inputField("Name", nameController),
// //                         const SizedBox(height: 16),

// //                         _sectionLabel("Phone Number"),
// //                         _inputField("Phone Number", phoneController),
// //                         const SizedBox(height: 16),

// //                         _sectionLabel("Username"),
// //                         _inputField("Username", usernameController),
// //                         const SizedBox(height: 16),

// //                         _sectionLabel("Password"),
// //                         _passwordField(
// //                           label: "Password",
// //                           controller: passwordController,
// //                           obscureText: !_showPassword,
// //                           onToggle: () =>
// //                               setState(() => _showPassword = !_showPassword),
// //                         ),
// //                         const SizedBox(height: 16),

// //                         _sectionLabel("Confirm Password"),
// //                         _passwordField(
// //                           label: "Confirm Password",
// //                           controller: confirmPasswordController,
// //                           obscureText: !_showConfirmPassword,
// //                           onToggle: () => setState(() =>
// //                               _showConfirmPassword =
// //                                   !_showConfirmPassword),
// //                         ),
// //                         const SizedBox(height: 30),

// //                         Center(
// //                           child: ElevatedButton(
// //                             onPressed: _submitForm,
// //                             child: Text('Add $selectedRole'),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ),
// //     );
// //   }

// //   Widget _roleDropdown() {
// //     return DropdownButtonFormField<String>(
// //       value: selectedRole,
// //       items: const [
// //         DropdownMenuItem(
// //             value: 'Laundry service provider',
// //             child: Text('Laundry service provider')),
// //         DropdownMenuItem(value: 'Driver', child: Text('Driver')),
// //       ],
// //       onChanged: (v) {
// //         setState(() {
// //           selectedRole = v!;
// //           selectedManagerId = null;
// //         });
// //       },
// //     );
// //   }

// //   Widget _managerDropdown() {
// //     return DropdownButtonFormField<String>(
// //       value: selectedManagerId,
// //       hint: const Text('Select Laundry service provider'),
// //       items: managers
// //           .map((m) => DropdownMenuItem(
// //                 value: m['user_id'].toString(),
// //                 child: Text(m['name']),
// //               ))
// //           .toList(),
// //       onChanged: (v) => setState(() => selectedManagerId = v),
// //     );
// //   }

// //   Widget _sectionLabel(String text) {
// //     return Padding(
// //       padding: const EdgeInsets.only(bottom: 6),
// //       child: Text(text,
// //           style: const TextStyle(fontWeight: FontWeight.w600)),
// //     );
// //   }

// //   Widget _inputField(String label, TextEditingController controller) {
// //     return TextFormField(
// //       controller: controller,
// //       validator: (v) => v == null || v.isEmpty ? "$label required" : null,
// //     );
// //   }

// //   Widget _passwordField({
// //     required String label,
// //     required TextEditingController controller,
// //     required bool obscureText,
// //     required VoidCallback onToggle,
// //   }) {
// //     return TextFormField(
// //       controller: controller,
// //       obscureText: obscureText,
// //       decoration: InputDecoration(
// //         labelText: label,
// //         suffixIcon: IconButton(
// //           icon:
// //               Icon(obscureText ? Icons.visibility_off : Icons.visibility),
// //           onPressed: onToggle,
// //         ),
// //       ),
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     nameController.dispose();
// //     usernameController.dispose();
// //     passwordController.dispose();
// //     confirmPasswordController.dispose();
// //     laundryServiceNameController.dispose();
// //     phoneController.dispose();
// //     super.dispose();
// //   }
// // }
import 'dart:convert';
import 'dart:io';

import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class NewUserScreen extends StatefulWidget {
  const NewUserScreen({super.key});

  @override
  State<NewUserScreen> createState() => _NewUserScreenState();
}

class _NewUserScreenState extends State<NewUserScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String selectedRole = 'Laundry service provider';
  String? selectedManagerId;
  List<Map<String, dynamic>> managers = [];

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _isLoading = false;

  File? _profileImage;

  final String baseUrl = base.baseUrl;

  @override
  void initState() {
    super.initState();
    _fetchManagers();
  }

  Future<void> _fetchManagers() async {
    try {
      final response =
          await http.get(Uri.parse("$baseUrl/api/availableManagers"));
      if (response.statusCode == 200) {
        setState(() {
          managers =
              List<Map<String, dynamic>>.from(jsonDecode(response.body));
        });
      }
    } catch (_) {}
  }

  // ================= IMAGE PICK =================
  Future<void> _pickProfileImage() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      setState(() => _profileImage = File(picked.path));
    }
  }

  // ================= UPLOAD IMAGE =================
  Future<String?> _uploadProfileImage(String userId) async {
    if (_profileImage == null) return null;

    final fileName = selectedRole == 'Driver'
        ? "drivers/$userId.jpg"
        : "lms/$userId.jpg";

    final presignRes = await http.post(
      Uri.parse("$baseUrl/get-presigned-url"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "bucket_type": "profile",
        "file_name": fileName,
        "content_type": "image/jpeg",
      }),
    );

    if (presignRes.statusCode != 200) {
      throw Exception("Failed to get presigned URL");
    }

    final presignData = jsonDecode(presignRes.body);

    final uploadRes = await http.put(
      Uri.parse(presignData['uploadUrl']),
      headers: {"Content-Type": "image/jpeg"},
      body: await _profileImage!.readAsBytes(),
    );

    if (uploadRes.statusCode != 200 && uploadRes.statusCode != 204) {
      throw Exception("Image upload failed");
    }

    return presignData['fileUrl'];
  }

  // ================= SUBMIT =================
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> payload = {
        "name": nameController.text.trim(),
        "username": usernameController.text.trim(),
        "password": passwordController.text.trim(),
        "phone_number": phoneController.text.trim(),
      };

      if (selectedRole == 'Driver') {
        if (selectedManagerId == null) {
          _showError("Please select a manager");
          return;
        }
        payload["manager_id"] = selectedManagerId;
      } else {
        // ✅ KEY FIX — reuse Name field (NO UI change)
        payload["laundryservicename"] = nameController.text.trim();

print("LM PAYLOAD => $payload");

      }

      final endpoint = selectedRole == 'Driver'
          ? "$baseUrl/api/addDriver"
          : "$baseUrl/register";

      final res = await http.post(
        Uri.parse(endpoint),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception(data['error'] ?? "Create failed");
      }

      // -------- GET ID --------
      // final String userId = selectedRole == 'Driver'
      //     ? (data['driver_id'] ??
      //             data['driver']?['driver_id'] ??
      //             data['data']?['driver_id'])
      //         .toString()
      //     : data['user_id'].toString();
      final String userId = data['user_id']?.toString() ?? '';

if (userId.isEmpty) {
  throw Exception("user_id not returned from server");
}
      // -------- IMAGE SAVE --------
      if (_profileImage != null) {
        final imageUrl = await _uploadProfileImage(userId);
        if (imageUrl != null) {
          final imgEndpoint = selectedRole == 'Driver'
              ? "$baseUrl/api/driver/profile-image"
              : "$baseUrl/api/laundrymanager/profile-image";

          await http.put(
            Uri.parse(imgEndpoint),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              selectedRole == 'Driver' ? "driver_id" : "user_id": userId,
              "profilepic_url": imageUrl,
              "profilepic_key": selectedRole == 'Driver'
                  ? "drivers/$userId.jpg"
                  : "lms/$userId.jpg",
            }),
          );
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("New $selectedRole added successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ================= UI WIDGETS =================
  Widget _roleDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedRole,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      items: const [
        DropdownMenuItem(
          value: 'Laundry service provider',
          child: Text('Laundry service provider'),
        ),
        DropdownMenuItem(
          value: 'Driver',
          child: Text('Driver'),
        ),
      ],
      onChanged: (v) {
        setState(() {
          selectedRole = v!;
          selectedManagerId = null;
        });
      },
    );
  }

  Widget _managerDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedManagerId,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        hintText: 'Select Laundry service provider',
      ),
      items: managers
          .map((m) => DropdownMenuItem(
                value: m['user_id'].toString(),
                child: Text(m['name']),
              ))
          .toList(),
      onChanged: (v) => setState(() => selectedManagerId = v),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF3B82F6)),
        ),
      ),
      validator: (v) => v == null || v.isEmpty ? "$label is required" : null,
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF3B82F6)),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey.shade600,
          ),
          onPressed: onToggle,
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) {
          return '$label is required';
        }
        if (label == "Confirm Password" && v != passwordController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2937),
        title: Text(
          'Add $selectedRole',
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Container(
                  width: 650,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile Image
                        Center(
                          child: GestureDetector(
                            onTap: _pickProfileImage,
                            child: CircleAvatar(
                              radius: 45,
                              backgroundColor: Colors.grey.shade200,
                              backgroundImage: _profileImage != null
                                  ? FileImage(_profileImage!)
                                  : null,
                              child: _profileImage == null
                                  ? Icon(
                                      Icons.camera_alt,
                                      color: Colors.grey.shade700,
                                      size: 30,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Select Role
                        _sectionLabel("Select Role"),
                        _roleDropdown(),
                        const SizedBox(height: 20),

                        // Manager Dropdown (only for Driver)
                        if (selectedRole == 'Driver') ...[
                          _sectionLabel("Select Manager"),
                          _managerDropdown(),
                          const SizedBox(height: 20),
                        ],

                        // Name
                        _sectionLabel("Name"),
                        _inputField("Name", nameController),
                        const SizedBox(height: 16),

                        // Phone Number
                        _sectionLabel("Phone Number"),
                        _inputField("Phone Number", phoneController),
                        const SizedBox(height: 16),

                        // Username
                        _sectionLabel("Username"),
                        _inputField("Username", usernameController),
                        const SizedBox(height: 16),

                        // Password
                        _sectionLabel("Password"),
                        _passwordField(
                          controller: passwordController,
                          obscureText: !_showPassword,
                          onToggle: () =>
                              setState(() => _showPassword = !_showPassword),
                          label: "Password",
                        ),
                        const SizedBox(height: 16),

                        // Confirm Password
                        _sectionLabel("Confirm Password"),
                        _passwordField(
                          controller: confirmPasswordController,
                          obscureText: !_showConfirmPassword,
                          onToggle: () => setState(
                              () => _showConfirmPassword = !_showConfirmPassword),
                          label: "Confirm Password",
                        ),
                        const SizedBox(height: 30),

                        // Submit Button
                        Center(
                          child: ElevatedButton(
                            onPressed: _submitForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1F2937),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 48, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Add $selectedRole',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}