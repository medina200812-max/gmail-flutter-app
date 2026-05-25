import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import '../utils/app_exception.dart';

class AuthRepository {
  AuthRepository({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await credential.user?.updateDisplayName(displayName.trim());

      final now = DateTime.now();
      final profile = UserProfile(
        uid: credential.user?.uid ?? '',
        displayName: displayName.trim(),
        email: email.trim(),
        emailLower: email.trim().toLowerCase(),
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection('users')
          .doc(profile.uid)
          .set(profile.toMap(), SetOptions(merge: true));
    } on FirebaseAuthException catch (error) {
      throw AppException(_mapRegisterError(error));
    } catch (_) {
      throw const AppException(
        'Unable to create your account right now. Please try again.',
      );
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'displayName':
              user.displayName ?? user.email?.split('@').first ?? 'Gmail User',
          'email': user.email ?? email.trim(),
          'emailLower': (user.email ?? email.trim()).toLowerCase(),
          'updatedAt': DateTime.now(),
        }, SetOptions(merge: true));
      }
    } on FirebaseAuthException catch (error) {
      throw AppException(_mapLoginError(error));
    } catch (_) {
      throw const AppException(
        'Unable to sign in right now. Please try again.',
      );
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AppException(_mapResetError(error));
    } catch (_) {
      throw const AppException('Password reset failed. Please try again.');
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AppException(error.message ?? 'Unable to sign out right now.');
    } catch (_) {
      throw const AppException('Unable to sign out right now.');
    }
  }

  String _mapRegisterError(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'That email address is already registered.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Choose a stronger password with at least 6 characters.';
      case 'network-request-failed':
        return 'No network connection. Check your internet and try again.';
      default:
        return error.message ?? 'Registration failed. Please try again.';
    }
  }

  String _mapLoginError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email or password is incorrect.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'network-request-failed':
        return 'No network connection. Check your internet and try again.';
      default:
        return error.message ?? 'Login failed. Please try again.';
    }
  }

  String _mapResetError(FirebaseAuthException error) {
    switch (error.code) {
      case 'user-not-found':
        return 'No account exists for that email address.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      default:
        return error.message ?? 'Unable to send password reset email.';
    }
  }
}
