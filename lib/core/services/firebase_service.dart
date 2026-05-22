import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

class AppFirebaseService {
  bool _isReady = false;

  bool get isReady => _isReady;

  FirebaseAuth get auth => FirebaseAuth.instance;
  FirebaseFirestore get firestore => FirebaseFirestore.instance;
  FirebaseStorage get storage => FirebaseStorage.instance;
  FirebaseMessaging get messaging => FirebaseMessaging.instance;

  Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        if (kIsWeb) {
          await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
        } else {
          await Firebase.initializeApp();
        }
      }
      _isReady = true;
    } catch (_) {
      _isReady = false;
    }
  }

  Future<void> syncDocument({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    if (!_isReady) return;
    await firestore
        .collection(collection)
        .doc(id)
        .set(data, SetOptions(merge: true));
  }
}
