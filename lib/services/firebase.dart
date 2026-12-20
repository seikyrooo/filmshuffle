import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_service.dart';

/// Null without a Firebase project, or when Firebase can not be reached. Accounts are then left out.
Future<AuthService?> connectFirebase() async {
  final config = await AppConfig.load(http.Client());
  final options = config.firebase;
  if (options == null) return null;
  try {
    // Otherwise a reload asks the real Firebase about an account of the emulator.
    FirebaseAuth.persistWebEmulatorOrigin = config.firebaseEmulator != null;
    await Firebase.initializeApp(options: options);
    final auth = FirebaseAuth.instance;
    if (config.firebaseEmulator case final host?) {
      await auth.useAuthEmulator(host, 9099);
      FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
    }
    return FirebaseAuthService(auth);
  } on Exception catch (error) {
    debugPrint('Firebase: $error');
    return null;
  }
}
