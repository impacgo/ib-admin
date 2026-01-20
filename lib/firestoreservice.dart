import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class FirestoreService {
  static FirebaseFirestore get db =>
      FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: 'ironingboy', // 🔥 YOUR DATABASE NAME
      );
}
