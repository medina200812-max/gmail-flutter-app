import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';
import '../utils/app_exception.dart';

class UserRepository {
  UserRepository(this._firestore);

  final FirebaseFirestore _firestore;
  static const Duration _streamTimeout = Duration(seconds: 15);

  Stream<UserProfile?> watchProfile(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .timeout(
          _streamTimeout,
          onTimeout: (sink) => sink.addError(
            const AppException(
              'Your profile is taking too long to load. Check Firestore rules and your network connection.',
            ),
          ),
        )
        .map((snapshot) {
          final data = snapshot.data();
          if (data == null) {
            return null;
          }
          return UserProfile.fromMap({'uid': snapshot.id, ...data});
        })
        .transform(
          StreamTransformer<UserProfile?, UserProfile?>.fromHandlers(
            handleError: (error, stackTrace, sink) {
              if (error is FirebaseException &&
                  error.code == 'permission-denied') {
                sink.addError(
                  const AppException(
                    'Firestore blocked the profile query. Check your development security rules.',
                  ),
                  stackTrace,
                );
                return;
              }
              sink.addError(error, stackTrace);
            },
          ),
        );
  }

  Future<UserProfile?> findByEmail(String email) async {
    try {
      final query = await _firestore
          .collection('users')
          .where('emailLower', isEqualTo: email.trim().toLowerCase())
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return null;
      }
      return UserProfile.fromMap(query.docs.first.data());
    } catch (_) {
      throw const AppException('Unable to look up that recipient right now.');
    }
  }

  Future<void> updateProfile({
    required String uid,
    String? displayName,
    String? bio,
    String? photoUrl,
    bool? notificationsEnabled,
    bool? signatureEnabled,
    bool? syncOnlyOnWifi,
  }) async {
    try {
      final updates = <String, dynamic>{'updatedAt': DateTime.now()};

      if (displayName != null) {
        updates['displayName'] = displayName.trim();
      }
      if (bio != null) {
        updates['bio'] = bio.trim();
      }
      if (photoUrl != null) {
        updates['photoUrl'] = photoUrl;
      }
      if (notificationsEnabled != null) {
        updates['notificationsEnabled'] = notificationsEnabled;
      }
      if (signatureEnabled != null) {
        updates['signatureEnabled'] = signatureEnabled;
      }
      if (syncOnlyOnWifi != null) {
        updates['syncOnlyOnWifi'] = syncOnlyOnWifi;
      }

      await _firestore
          .collection('users')
          .doc(uid)
          .set(updates, SetOptions(merge: true));
    } catch (_) {
      throw const AppException('Unable to update your profile right now.');
    }
  }
}
