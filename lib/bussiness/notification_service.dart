import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import '../bussiness/commonbaseurl.dart';
import '../shared_preferences.dart';

// class NotificationService {
//   static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
//   static final FlutterLocalNotificationsPlugin _local =
//       FlutterLocalNotificationsPlugin();

//   static Future<void> initFCM() async {
//     // 🔐 Permission
//     await _fcm.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );

//     // 🔥 Get token
//     final token = await _fcm.getToken();
//     if (token != null) {
//       await _sendTokenToServer(token);
//     }

//     // 🔄 Refresh
//     FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
//       _sendTokenToServer(newToken);
//     });

//     // 🔔 Local notification init
//     const android = AndroidInitializationSettings('@mipmap/ic_launcher');
//     const ios = DarwinInitializationSettings();

//     const initSettings =
//         InitializationSettings(android: android, iOS: ios);

//     await _local.initialize(initSettings);

//     // 📩 Foreground message
//     FirebaseMessaging.onMessage.listen((message) {
//       _showLocal(message);
//     });
    
//   }

//   /// 🔔 Show local notification
//   static Future<void> _showLocal(RemoteMessage message) async {
//     const androidDetails = AndroidNotificationDetails(
//       'chat_channel',
//       'Chat Notifications',
//       importance: Importance.max,
//       priority: Priority.high,
//     );

//     const notificationDetails =
//         NotificationDetails(android: androidDetails);

//     await _local.show(
//       DateTime.now().millisecondsSinceEpoch ~/ 1000,
//       message.notification?.title ?? 'New message',
//       message.notification?.body ?? '',
//       notificationDetails,
//     );
//   }

//   /// 📡 Send token to backend
//   static Future<void> _sendTokenToServer(String token) async {
//     final authToken = await SharedPrefService.getToken();
//     if (authToken == null) return;

//     await http.post(
//       Uri.parse("${base.baseUrl}/api/admin/save-fcm-token"),
//       headers: {
//         "Content-Type": "application/json",
//         "Authorization": "Bearer $authToken",
//       },
//       body: jsonEncode({"fcm_token": token}),
//     );
//   }
// }


class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static Future<void> initFCM() async {
  // 🔐 Permission
  await _fcm.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  // 🔥 Get token
  final token = await _fcm.getToken();

  if (token != null) {
    // ✅ SAVE LOCALLY (CRITICAL STEP)
    await SharedPrefService.saveFcmToken(token);

    // 🔁 Try sending (will fail silently if not logged in)
    await _sendTokenToServer(token);
  }

  // 🔄 Auto refresh token
  _fcm.onTokenRefresh.listen((newToken) async {
    // ✅ Update local storage
    await SharedPrefService.saveFcmToken(newToken);

    // 🔁 Send updated token
    await _sendTokenToServer(newToken);
  });

  // 🔔 Local notification init
  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  const ios = DarwinInitializationSettings();

  const initSettings =
      InitializationSettings(android: android, iOS: ios);

  await _local.initialize(
    initSettings,
    onDidReceiveNotificationResponse: _onNotificationTap,
  );

  // 📩 FOREGROUND
  FirebaseMessaging.onMessage.listen((message) {
    _showLocal(message);
  });

  // 📲 BACKGROUND → OPENED
  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    _handleNavigation(message);
  });

  // ❌ KILLED → OPENED
  final initialMessage = await _fcm.getInitialMessage();
  if (initialMessage != null) {
    _handleNavigation(initialMessage);
  }
}


static Future<void> removeAdminFcmToken() async {
    final authToken = await SharedPrefService.getToken();
    if (authToken == null) return;
    await http.post(
      Uri.parse("${base.baseUrl}/api/admin/remove-fcm-token"),
      headers: {
        "Authorization": "Bearer $authToken",
        "Content-Type": "application/json",
      },
    );
  }


  /// 🔔 Show local notification
  static Future<void> _showLocal(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'chat_channel',
      'Chat Notifications',
      channelDescription: 'Chat messages',
      importance: Importance.max,
      priority: Priority.high,
    );

    const notificationDetails =
        NotificationDetails(android: androidDetails);

    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      message.notification?.title ?? 'New message',
      message.notification?.body ?? '',
      notificationDetails,
      payload: jsonEncode(message.data),
    );
  }

  /// 🖱 Notification tap (LOCAL)
  static void _onNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      final data = jsonDecode(response.payload!);
      _navigateUsingData(data);
    }
  }

  /// 📦 Remote notification tap
  static void _handleNavigation(RemoteMessage message) {
    _navigateUsingData(message.data);
  }

  /// 🚀 Navigate based on payload
  static void _navigateUsingData(Map<String, dynamic> data) {
    if (data['type'] == 'chat') {
      
    }
  }
static Future<void> sendTokenAfterLogin(String token) async {
  final authToken = await SharedPrefService.getToken();
  if (authToken == null) return;

  await http.post(
    Uri.parse("${base.baseUrl}/api/admin/save-fcm-token"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $authToken",
    },
    body: jsonEncode({"fcm_token": token}),
  );
}

  /// 📡 Send token to backend
  static Future<void> _sendTokenToServer(String token) async {
    final authToken = await SharedPrefService.getToken();
    if (authToken == null) return;

    await http.post(
      Uri.parse("${base.baseUrl}/api/admin/save-fcm-token"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $authToken",
      },
      body: jsonEncode({"fcm_token": token}),
    );
  }
  
 static Future<String?> getLmFcmToken(String lmId) async {
  final res = await http.get(
    Uri.parse('${base.baseUrl}/api/lm/$lmId/fcm-token'),
    headers: {
      "Content-Type": "application/json",
    },
  );

  if (res.statusCode == 200) {
    return jsonDecode(res.body)['fcm_token'];
  }
  return null;
}
static Future<void> sendNotificationToUser({
  required String targetToken,
  required String title,
  required String body,
  required Map<String, dynamic> data,
}) async {
  try {
    final response = await http.post(
      Uri.parse('${base.baseUrl}/api/send-notification'),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "target_token": targetToken,
        "title": title,
        "body": body,
        "data": data,
      }),
    );

    if (response.statusCode == 200) {
      print('✅ Notification sent successfully');
    } else {
      print(
        '❌ Notification failed: ${response.statusCode} ${response.body}',
      );
    }
  } catch (e) {
    print('❌ Notification error: $e');
  }
}
static Future<String?> getCustomerFcmToken(String customerId) async {
  final authToken = await SharedPrefService.getToken();
  if (authToken == null) return null;

  final res = await http.get(
    Uri.parse('${base.baseUrl}/api/customer/$customerId/fcm-token'),
    headers: {
      "Content-Type": "application/json",
    },
  );

  if (res.statusCode == 200) {
    return jsonDecode(res.body)['fcm_token'];
  }
  return null;
}


}

