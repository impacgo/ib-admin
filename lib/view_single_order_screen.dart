import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:IBadmin/invoicescreen.dart';
import 'package:IBadmin/vedioplayerscreen.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:device_info_plus/device_info_plus.dart';

class ViewSingleOrderScreen extends StatefulWidget {
  final String orderId;

  const ViewSingleOrderScreen({super.key, required this.orderId});

  @override
  State<ViewSingleOrderScreen> createState() => _ViewSingleOrderScreenState();
}

class _ViewSingleOrderScreenState extends State<ViewSingleOrderScreen> {
  bool _isEditing = false;
  bool _isLoading = true;
  bool _isLoadingVideos = false;
  String _errorMessage = '';
  late TextEditingController _statusController;
  late TextEditingController _pickupLocationController;
  late TextEditingController _dropLocationController;

  String _collectSlot = 'Loading...';
  String _deliverySlot = 'Loading...';


  List<dynamic> _items = [];
  Map<String, dynamic> _orderDetails = {};
  List<dynamic> _videos = [];

  late TextEditingController _subtotalController;
  late TextEditingController _taxController;
  late TextEditingController _deliveryController;
  late TextEditingController _totalController;

  // For images and notes
  List<dynamic> _images = [];
  String _notes = '';

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _fetchOrderDetails();
  }

  void _initializeControllers() {
    _subtotalController = TextEditingController(text: "0.00");
    _taxController = TextEditingController(text: "0.00");
    _deliveryController = TextEditingController(text: "0.00");
    _totalController = TextEditingController(text: "0.00");

    _statusController = TextEditingController(text: 'Loading...');
    _pickupLocationController = TextEditingController(text: 'Loading...');
    _dropLocationController = TextEditingController(text: 'Loading...');

    _items = [];
    _images = [];
    _notes = '';
    _videos = [];
  }

  Future<void> _fetchOrderDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await http.get(
        Uri.parse('${base.baseUrl}/admin/order/${widget.orderId}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            _orderDetails = data['order'] ?? {};
            _updateControllersWithApiData();
            _isLoading = false;
          });
          await _fetchOrderVideos();
        } else {
          throw Exception('Invalid API response: ${data['error']}');
        }
      } else {
        throw Exception('HTTP error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load order details. Error: $e';
        _setFallbackData();
      });
    }
  }
  Future<void> _fetchOrderVideos() async {
  setState(() {
    _isLoadingVideos = true;
  });

  try {
    // ✅ Use your existing Node route: /video/list/:order_id
    final response = await http.get(
      Uri.parse('${base.baseUrl}/video/list/${widget.orderId}'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true) {
        setState(() {
          _videos = data['videos'] ?? [];
        });
      } else {
        throw Exception('Failed to fetch videos: ${data['error']}');
      }
    } else if (response.statusCode == 404) {
      setState(() {
        _videos = [];
      });
    } else {
      throw Exception('HTTP error ${response.statusCode}: ${response.body}');
    }
  } catch (e) {
    print('Error fetching videos: $e');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load videos: $e'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  } finally {
    setState(() {
      _isLoadingVideos = false;
    });
  }
}

  // FIXED: Enhanced permission handling for all Android versions
  Future<bool> _requestStoragePermission() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        final sdkInt = androidInfo.version.sdkInt;
        
        print('Android SDK Version: $sdkInt');

        if (sdkInt >= 33) {
          // Android 13+ - Use photos/videos permission
          var photosStatus = await Permission.photos.status;
          if (!photosStatus.isGranted) {
            photosStatus = await Permission.photos.request();
          }
          
          // Also request storage for older file access if needed
          var storageStatus = await Permission.storage.status;
          if (!storageStatus.isGranted) {
            storageStatus = await Permission.storage.request();
          }
          
          return photosStatus.isGranted || storageStatus.isGranted;
        } else if (sdkInt >= 30) {
          // Android 11-12 - Request manage external storage
          var manageStorageStatus = await Permission.manageExternalStorage.status;
          if (!manageStorageStatus.isGranted) {
            manageStorageStatus = await Permission.manageExternalStorage.request();
          }
          
          var storageStatus = await Permission.storage.status;
          if (!storageStatus.isGranted) {
            storageStatus = await Permission.storage.request();
          }
          
          return manageStorageStatus.isGranted || storageStatus.isGranted;
        } else {
          // Android 10 and below - Use storage permission
          var storageStatus = await Permission.storage.status;
          if (!storageStatus.isGranted) {
            storageStatus = await Permission.storage.request();
          }
          return storageStatus.isGranted;
        }
      } else if (Platform.isIOS) {
        // iOS - Use photos permission
        var photosStatus = await Permission.photos.status;
        if (!photosStatus.isGranted) {
          photosStatus = await Permission.photos.request();
        }
        return photosStatus.isGranted;
      }
      
      return false;
    } catch (e) {
      print('Permission error: $e');
      return false;
    }
  }
Future<void> _downloadVideo(Map<String, dynamic> video) async {
  try {
    // Show progress message
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
            SizedBox(width: 12),
            Text('Preparing download...'),
          ],
        ),
        duration: Duration(seconds: 30),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Request permissions
    final hasPermission = await _requestStoragePermission();
    if (!hasPermission) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Storage Permission Required'),
          content: const Text('Please allow storage access to save videos to your Downloads folder.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
      return;
    }

    // Remove previous snackbar and show downloading message
    if (!mounted) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
            SizedBox(width: 12),
            Text('Downloading video...'),
          ],
        ),
        duration: Duration(seconds: 60),
      ),
    );

    // ✅ Use the public Downloads folder
    final Directory downloadsDir = Directory('/storage/emulated/0/Download');

    if (!await downloadsDir.exists()) {
      await downloadsDir.create(recursive: true);
    }

    // Construct a safe filename
    String fileName = video['file_name'] ?? 'LaundryVideo_${video['id']}.mp4';
    fileName = fileName.replaceAll(RegExp(r'[^\w\s.-]'), '_');

    final String filePath = '${downloadsDir.path}/$fileName';
    final File file = File(filePath);

    // Skip if already exists
    if (await file.exists()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('File already exists in Downloads!\n$filePath'),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Download file
    final response = await http
        .get(Uri.parse('${base.baseUrl}/api/order_videos/${video['id']}/download'))
        .timeout(const Duration(seconds: 60));

    if (response.statusCode == 200) {
      await file.writeAsBytes(response.bodyBytes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('✅ Download Complete!', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Saved to: $filePath', style: const TextStyle(fontSize: 12)),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
        ),
      );
    } else {
      throw Exception('Failed to download video (HTTP ${response.statusCode})');
    }
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Download failed: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  // FIXED: Better download method with proper error handling
//   Future<void> _downloadVideo(Map<String, dynamic> video) async {
//     try {
//       // Show downloading indicator immediately
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: [
//               const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
//               const SizedBox(width: 12),
//               Text('Preparing to download ${video['file_name']}...'),
//             ],
//           ),
//           duration: const Duration(seconds: 30),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );

//       // Request permissions
//       final hasPermission = await _requestStoragePermission();
      
//       if (!hasPermission) {
//         if (!mounted) return;
//         ScaffoldMessenger.of(context).removeCurrentSnackBar();
        
//         showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             title: const Text('Storage Permission Required'),
//             content: const Text('To download videos, please allow storage access in app settings.'),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('Cancel'),
//               ),
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                   openAppSettings();
//                 },
//                 child: const Text('Open Settings'),
//               ),
//             ],
//           ),
//         );
//         return;
//       }

//       // Update snackbar to show downloading
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).removeCurrentSnackBar();
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: [
//               const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
//               const SizedBox(width: 12),
//               Text('Downloading ${video['file_name']}...'),
//             ],
//           ),
//           duration: const Duration(seconds: 30),
//         ),
//       );

//       // Get download directory
//       Directory directory;
//       try {
//         if (Platform.isAndroid) {
//           // Try external storage first, fallback to app directory
//           directory = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
//         } else {
//           directory = await getApplicationDocumentsDirectory();
//         }
//       } catch (e) {
//         directory = await getApplicationDocumentsDirectory();
//       }

//       // Create download directory
//       final downloadsDirectory = await getDownloadsDirectory();
// final downloadPath = '${downloadsDirectory?.path}/LaundryApp/Order_${widget.orderId}';
// final dir = Directory(downloadPath);
//       if (!await dir.exists()) {
//         await dir.create(recursive: true);
//       }

//       // Construct file path
//       String fileName = video['file_name'] ?? 'video_${video['id']}.mp4';
//       // Clean filename
//       fileName = fileName.replaceAll(RegExp(r'[^\w\s.-]'), '_');
//       final filePath = '$downloadPath/$fileName';
//       final file = File(filePath);

//       // Check if file already exists
//       if (await file.exists()) {
//         if (!mounted) return;
//         ScaffoldMessenger.of(context).removeCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Video already downloaded!'),
//             backgroundColor: Colors.blue,
//             duration: Duration(seconds: 3),
//           ),
//         );
//         return;
//       }

//       // Download video
//       final client = http.Client();
//       try {
//         final response = await client.get(
//           Uri.parse('${base.baseUrl}/api/order_videos/${video['id']}/download'),
//         ).timeout(const Duration(seconds: 60));

//         if (response.statusCode == 200) {
//           // Write file
//           await file.writeAsBytes(response.bodyBytes);
          
//           if (!mounted) return;
//           ScaffoldMessenger.of(context).removeCurrentSnackBar();
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text('✅ Download Complete!', style: TextStyle(fontWeight: FontWeight.bold)),
//                   SizedBox(height: 4),
//                   Text('Saved to: ${file.path}', style: TextStyle(fontSize: 12)),
//                 ],
//               ),
//               backgroundColor: Colors.green,
//               duration: Duration(seconds: 4),
//             ),
//           );
//         } else {
//           throw Exception('Server returned ${response.statusCode}: ${response.body}');
//         }
//       } finally {
//         client.close();
//       }
//     } catch (e) {
//       print('Download error: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).removeCurrentSnackBar();
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('❌ Download failed: ${e.toString()}'),
//           backgroundColor: Colors.red,
//           duration: Duration(seconds: 4),
//         ),
//       );
//     }
//   }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }

  String _formatVideoType(String videoType) {
    switch (videoType) {
      case 'pre_laundry':
        return 'Pre-Laundry';
      case 'post_laundry':
        return 'Post-Laundry';
      default:
        return videoType.replaceAll('_', ' ').toTitleCase();
    }
  }

  Widget _buildVideoCard(Map<String, dynamic> video) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.videocam, color: Colors.blueAccent, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatVideoType(video['video_type']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  video['file_name'] ?? 'Unknown file',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatFileSize(video['file_size'] ?? 0)} • ${DateFormat('MMM dd, yyyy - HH:mm').format(DateTime.parse(video['uploaded_at']))}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.download, color: Colors.blueAccent),
                onPressed: () => _downloadVideo(video),
                tooltip: 'Download Video',
              ),
              IconButton(
  icon: const Icon(Icons.share, color: Colors.green),
  onPressed: () async {
    final s3Url = video['s3_url'] ?? 'No URL available';
    final type = video['video_type'] ?? 'Unknown';
    
    final message = '''
🧺 Laundry Video - ${type.replaceAll('_', ' ').toUpperCase()}
🔗 Watch/Download: $s3Url
''';

    try {
      await Share.share(
        message,
        subject: 'Laundry Video - ${type.replaceAll('_', ' ').toUpperCase()}',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to share: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  },
  tooltip: 'Share Video',
),IconButton(
  icon: const Icon(Icons.play_circle_fill, color: Colors.deepPurple),
  tooltip: 'Play Video',
  onPressed: () {
    final s3Url = video['s3_url'];
    if (s3Url == null || s3Url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No video URL available')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreen(videoUrl: s3Url),
      ),
    );
  },
),


            ],
          ),
        ],
      ),
    );
  }

  void _updateControllersWithApiData() {
    _statusController.text = _orderDetails['status'] ?? 'Pending';
    _pickupLocationController.text = _orderDetails['address'] ?? 'Address not available';
    _dropLocationController.text = _orderDetails['address'] ?? 'Address not available';

    final timing = _orderDetails['timing'] ?? {};
    _collectSlot = timing['collect_slot'] ?? 'Not scheduled';
    _deliverySlot = timing['delivery_slot'] ?? 'Not scheduled';

    _items = _orderDetails['items'] ?? [];

    final dynamic imagesData = _orderDetails['images'];
    if (imagesData is List) {
      _images = imagesData;
    } else if (imagesData is String) {
      _images = [imagesData];
    } else {
      _images = [];
    }
    
    _notes = _orderDetails['notes']?.toString() ?? '';

    final summary = _orderDetails['summary'] ?? {};
    _subtotalController.text = (double.tryParse(summary['subtotal']?.replaceAll('\$', '') ?? '0') ?? 0.0).toStringAsFixed(2);
    _taxController.text = "0.00";
    _deliveryController.text = "0.00";
    _totalController.text = (double.tryParse(summary['total']?.replaceAll('\$', '') ?? '0') ?? 0.0).toStringAsFixed(2);
  }

  void _setFallbackData() {
    _statusController.text = 'Pending';
    _pickupLocationController.text = 'Near R.K Beach, Vizag';
    _dropLocationController.text = 'MVP Colony, Vizag';
    _collectSlot = '21/11/2025, 10 AM - 12 PM';
    _deliverySlot = '22/11/2025, 11 AM - 1 PM';
    
    _items = [
      {
        "product_name": "Shirt - Cotton - Wash & Press",
        "quantity": 2,
        "price": "\$30.00",
        "total": "\$60.00"
      },
      {
        "product_name": "Trousers - Denim - Wash Only", 
        "quantity": 1,
        "price": "\$50.00",
        "total": "\$50.00"
      },
    ];
    
    _images = [];
    _notes = 'Sample note for testing purposes';
    
    _calculateSummary();
  }

  // ... (rest of your existing methods remain the same - _updateOrderStatus, _statusColor, _calculateSummary, etc.)

  Widget _buildBase64ImageWidget(dynamic imageData, int index) {
    try {
      if (imageData is! String || imageData.isEmpty) {
        return _buildImageErrorWidget();
      }
      if (imageData.startsWith('data:image')) {
        return _buildBase64DataUrlImage(imageData, index);
      } 
      else if (_isValidBase64(imageData)) {
        return _buildPureBase64Image(imageData, index);
      }
      else if (imageData.startsWith('http')) {
        return _buildNetworkImageWidget(imageData, index);
      }
      else if (imageData.startsWith('/') || imageData.contains('/')) {
        return _buildLocalFileImageWidget(imageData, index);
      }
      else {
        return _buildImageErrorWidget();
      }
    } catch (e) {
      return _buildImageErrorWidget();
    }
  }

  bool _isValidBase64(String str) {
    try {
      final cleanStr = str.trim();
      if (cleanStr.length % 4 != 0) return false;
      final RegExp base64Regex = RegExp(r'^[a-zA-Z0-9+/]*={0,2}$');
      return base64Regex.hasMatch(cleanStr);
    } catch (e) {
      return false;
    }
  }

  Widget _buildBase64DataUrlImage(String dataUrl, int index) {
    try {
      final parts = dataUrl.split(',');
      if (parts.length != 2) {
        return _buildImageErrorWidget();
      }

      final base64Data = parts[1];
      final bytes = base64.decode(base64Data);
      
      return GestureDetector(
        onTap: () {
          _showBase64ImageDialog(bytes, index);
        },
        child: Container(
          margin: const EdgeInsets.only(right: 12),
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              bytes,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildImageErrorWidget();
              },
            ),
          ),
        ),
      );
    } catch (e) {
      return _buildImageErrorWidget();
    }
  }

  Widget _buildPureBase64Image(String base64String, int index) {
    try {
      final bytes = base64.decode(base64String);
      
      return GestureDetector(
        onTap: () {
          _showBase64ImageDialog(bytes, index);
        },
        child: Container(
          margin: const EdgeInsets.only(right: 12),
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              bytes,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildImageErrorWidget();
              },
            ),
          ),
        ),
      );
    } catch (e) {
      return _buildImageErrorWidget();
    }
  }

  Widget _buildNetworkImageWidget(String imageUrl, int index) {
    return GestureDetector(
      onTap: () {
        _showNetworkImageDialog(imageUrl);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: Colors.grey.shade200,
                child: Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return _buildImageErrorWidget();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLocalFileImageWidget(String filePath, int index) {
    return GestureDetector(
      onTap: () {
        _showLocalImageDialog(filePath);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _buildFileImage(filePath),
        ),
      ),
    );
  }

  Widget _buildFileImage(String filePath) {
    final file = File(filePath);
    
    return FutureBuilder<bool>(
      future: file.exists(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.grey.shade200,
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasData && snapshot.data == true) {
          return Image.file(
            file,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildImageErrorWidget();
            },
          );
        } else {
          return _buildImageErrorWidget();
        }
      },
    );
  }

  void _showBase64ImageDialog(Uint8List bytes, int index) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNetworkImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.network(imageUrl, fit: BoxFit.contain),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLocalImageDialog(String filePath) {
    final file = File(filePath);
    
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            FutureBuilder<bool>(
              future: file.exists(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container(
                    color: Colors.black,
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                
                if (snapshot.hasData && snapshot.data == true) {
                  return InteractiveViewer(
                    child: Image.file(file, fit: BoxFit.contain),
                  );
                } else {
                  return Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.broken_image, size: 50, color: Colors.grey),
                          Text('Image not found'),
                        ],
                      ),
                    ),
                  );
                }
              },
            ),
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageErrorWidget() {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Container(
        color: Colors.grey.shade200,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image, color: Colors.grey, size: 30),
              SizedBox(height: 4),
              Text('No Image', style: TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(_statusController.text);
    final itemsCount = _orderDetails['summary']?['items_count'] ?? _items.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2937),
        elevation: 0,
        title: const Text("Order Details", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit, color: Colors.white),
            onPressed: () {
              if (_isEditing) {
                _updateOrderStatus();
                setState(() => _isEditing = false);
              } else {
                setState(() => _isEditing = true);
              }
            },
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  if (_errorMessage.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.orange),
                      ),
                    ),
                  ],

                  // Customer Details Card
                  _card(
                    "Customer Details",
                    Column(
                      children: [
                        _infoRow("Customer Name", _orderDetails['customer_name'] ?? 'Loading...'),
                        _infoRow("Email", _orderDetails['email'] ?? 'Loading...'),
                        _infoRow("Phone", _orderDetails['phone'] ?? 'Loading...'),
                        _infoRow("Laundry Manager", "Aaliyah"),
                        const Divider(height: 22),
                        _infoRow("Order ID", _orderDetails['order_id'] ?? '#ORD-${widget.orderId}'),
                        _infoRow("Order Date", _orderDetails['date'] ?? 'Loading...'),
                        const SizedBox(height: 12),
                        _editableField("Status", _statusController),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Pickup & Drop Card
                  _card(
                    "Pickup & Drop Details",
                    Column(
                      children: [
                        _timeSlotBlock(
                          title: "Collect Slot",
                          slot: _collectSlot,
                          icon: Icons.schedule,
                        ),
                        const SizedBox(height: 16),
                        _timeSlotBlock(
                          title: "Delivery Slot", 
                          slot: _deliverySlot,
                          icon: Icons.delivery_dining,
                        ),
                        const SizedBox(height: 18),
                        _editableField("Pickup Location", _pickupLocationController),
                        const SizedBox(height: 14),
                        _editableField("Drop Location", _dropLocationController),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Items Section
                  _card(
                    "Items ($itemsCount)",
                    Column(
                      children: [
                        const Row(
                          children: [
                            Expanded(flex: 4, child: Text("Product Name", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12))),
                            Expanded(flex: 2, child: Text("Qty", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12), textAlign: TextAlign.center)),
                            Expanded(flex: 2, child: Text("Price", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12), textAlign: TextAlign.right)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 12),

                        for (int i = 0; i < _items.length; i++)
                          Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(_items[i]['product_name'] ?? 'Unknown Product', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                        if (_items[i]['product_size'] != null || _items[i]['product_material'] != null || _items[i]['product_treatment'] != null) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            [_items[i]['product_size'], _items[i]['product_material'], _items[i]['product_treatment']].where((e) => e != null).join(' • '),
                                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Expanded(flex: 2, child: Text('${_items[i]['quantity'] ?? 1}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), textAlign: TextAlign.center)),
                                  Expanded(flex: 2, child: Text(_items[i]['total'] ?? '\$0.00', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.green), textAlign: TextAlign.right)),
                                ],
                              ),
                              if (i < _items.length - 1) ...[
                                const SizedBox(height: 12),
                                Divider(height: 1, color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Notes Section
                  if (_notes.isNotEmpty) ...[
                    _card(
                      "Order Notes",
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.note, color: Colors.blue.shade700, size: 20),
                          const SizedBox(width: 12),
                          Expanded(child: Text(_notes, style: const TextStyle(fontSize: 14, color: Colors.black87))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],

                  // Images Section
                  if (_images.isNotEmpty) ...[
                    _card(
                      "Order Images (${_images.length})",
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Reference Images:", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 14)),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 120,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _images.length,
                              itemBuilder: (context, index) {
                                return _buildBase64ImageWidget(_images[index], index);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],

                  // Videos Section
                  _card(
                    "Order Videos (${_videos.length})",
                    Column(
                      children: [
                        if (_isLoadingVideos) 
                          const Padding(padding: EdgeInsets.all(16.0), child: Center(child: CircularProgressIndicator()))
                        else if (_videos.isEmpty) 
                          const Padding(padding: EdgeInsets.all(16.0), child: Text('No videos available for this order', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)))
                        else 
                          ..._videos.map((video) => _buildVideoCard(video)).toList(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Summary Section
                  _card(
                    "Order Summary",
                    Column(
                      children: [
                        _summaryRow("Subtotal", _subtotalController),
                        _summaryRow("Tax", _taxController),
                        _summaryRow("Delivery Fee", _deliveryController),
                        const Divider(),
                        _summaryRow("Total", _totalController, bold: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Invoice Button
                  // Replace the existing invoice button in the build method
ElevatedButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ViewInvoiceScreen(orderId: widget.orderId),
      ),
    );
  },
  icon: const Icon(Icons.receipt_long, color: Colors.white),
  label: const Text("View Invoice"),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue.shade700,
    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  ),
),
                ],
              ),
            ),
    );
  }

  // UI Helper Widgets
  Widget _card(String title, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        child,
      ]),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
          Flexible(child: Text(value, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87))),
        ],
      ),
    );
  }

  Widget _editableField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: !_isEditing,
          decoration: InputDecoration(
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: _isEditing ? Colors.white : Colors.grey.shade100,
          ),
        ),
      ],
    );
  }

  Widget _timeSlotBlock({required String title, required String slot, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue.shade700, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.blue.shade700)),
                const SizedBox(height: 4),
                Text(slot, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, TextEditingController controller, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text(label, style: TextStyle(color: Colors.grey.shade600, fontWeight: bold ? FontWeight.bold : FontWeight.w500))),
          Expanded(flex: 3, child: Text('£${controller.text}', style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.w600, fontSize: bold ? 16 : 14, color: bold ? Colors.green.shade700 : Colors.black87), textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  // Add missing methods
  Future<void> _updateOrderStatus() async {
    try {
      final response = await http.post(
        Uri.parse('${base.baseUrl}/api/orders/updateStatus'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'orderId': widget.orderId,
          'statusbar': _statusController.text,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Order status updated successfully!')),
            );
          }
        } else {
          throw Exception('Failed to update status: ${data['error']}');
        }
      } else {
        throw Exception('HTTP error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      }
    }
  }

  Color _statusColor(String status) {
    final statusUpper = status.toUpperCase();
    if (statusUpper.contains('PICKED')) return Colors.blue;
    if (statusUpper.contains('EXPRESS')) return Colors.purple;
    if (statusUpper.contains('PRELAUNDRY')) return Colors.orange;
    if (statusUpper.contains('POSTLAUNDRY')) return Colors.deepOrange;
    if (statusUpper.contains('DELIVERY')) return Colors.green;
    if (statusUpper.contains('DROPPED')) return Colors.red;
    if (statusUpper.contains('COMPLETED')) return Colors.teal;
    if (statusUpper.contains('DELIVERED')) return Colors.green;
    if (statusUpper.contains('PROCESSING')) return Colors.orange;
    if (statusUpper.contains('PENDING')) return Colors.blue;
    if (statusUpper.contains('CANCELLED')) return Colors.red;
    return Colors.grey;
  }

  void _calculateSummary() {
    final subtotal = _items.fold(0.0, (sum, item) {
      final price = double.tryParse(item['price']?.replaceAll('\$', '£') ?? '0') ?? 0.0;
      final quantity = item['quantity'] ?? 1;
      return sum + (price * quantity);
    });
    final tax = subtotal * 0.1;
    const delivery = 15.0;
    final total = subtotal + tax + delivery;

    _subtotalController.text = subtotal.toStringAsFixed(2);
    _taxController.text = tax.toStringAsFixed(2);
    _deliveryController.text = delivery.toStringAsFixed(2);
    _totalController.text = total.toStringAsFixed(2);
  }

  void _recalculateTotals() {
    final subtotal = _items.fold(0.0, (sum, item) {
      final price = double.tryParse(item['price']?.replaceAll('\$', '£') ?? '0') ?? 0.0;
      final quantity = item['quantity'] ?? 1;
      return sum + (price * quantity);
    });
    final tax = double.tryParse(_taxController.text) ?? 0;
    final delivery = double.tryParse(_deliveryController.text) ?? 0;
    final total = subtotal + tax + delivery;

    setState(() {
      _subtotalController.text = subtotal.toStringAsFixed(2);
      _totalController.text = total.toStringAsFixed(2);
    });
  }
}

// Extension to convert string to title case
extension StringCasingExtension on String {
  String toTitleCase() {
    return split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}