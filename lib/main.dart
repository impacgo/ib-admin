import 'package:IBadmin/bussiness/notification_service.dart';
import 'package:IBadmin/firebase_options.dart';
import 'package:IBadmin/loginscreen.dart';
import 'package:IBadmin/signupscreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:IBadmin/categories.dart';
import 'package:IBadmin/main_screen.dart';
import 'package:IBadmin/masters_screen.dart';
import 'package:IBadmin/products.dart';
import 'package:IBadmin/productusertypes.dart';
import 'package:IBadmin/subcategories.dart';
import 'shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(
    _firebaseMessagingBackgroundHandler,
  );

  FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'ironingboy',
  );

  final bool loggedIn = await SharedPrefService.isLoggedIn();

  runApp(
    MyApp(
      initialRoute: loggedIn ? '/main' : '/login',
    ),
  );

  
  await NotificationService.initFCM();
}
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print('📦 Background message: ${message.messageId}');
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IBadmin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: initialRoute,
      routes: {
        '/login': (context) => const AdminLoginScreen(),
        '/signup': (context) => const AdminSignup(),
        '/main': (context) => const MainScreen(),
        '/': (context) => const MastersScreen(),
        '/categories': (context) => const CategoriesScreen(),
        '/sub-categories': (context) => const SubCategoriesScreen(),
        '/products': (context) => const ProductsScreen(),
        '/product-user-types': (context) => const ProductUserTypesScreen(),
      },
    );
  }
}
