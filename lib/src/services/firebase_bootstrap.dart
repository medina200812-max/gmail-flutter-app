import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../firebase_options.dart';

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({required this.isReady, this.errorMessage});

  final bool isReady;
  final String? errorMessage;
}

class FirebaseBootstrap {
  static bool _firestoreConfigured = false;

  static Future<FirebaseBootstrapResult> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      if (!kIsWeb && !_firestoreConfigured) {
        FirebaseFirestore.instance.settings = const Settings(
          persistenceEnabled: true,
        );
        _firestoreConfigured = true;
      }

      return const FirebaseBootstrapResult(isReady: true);
    } catch (error) {
      return FirebaseBootstrapResult(
        isReady: false,
        errorMessage: error.toString(),
      );
    }
  }
}
