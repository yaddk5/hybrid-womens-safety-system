// lib/services/auth_services.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<Map<String, dynamic>> createAccount({
    required String name,
    required String email,
    required String phone,
    required String gender,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user!.uid;

      await _db.collection('users').doc(uid).set({
        'name': name,
        'email': email.trim(),
        'phone': phone.trim(),
        'gender': gender,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });

      try {
        final token = await NotificationService().getToken();
        if (token != null) {
          await _db.collection('users').doc(uid).update({'fcmToken': token});
          debugPrint('[Auth] FCM token saved for new user: $uid');
        }
      } catch (fcmError) {
        debugPrint('[Auth] FCM token save failed (non-fatal): $fcmError');
      }

      return {'success': true, 'uid': uid, 'role': 'user'};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _handleAuthError(e.code)};
    } catch (e) {
      debugPrint('[Auth] Unexpected error in createAccount: $e');
      return {'success': false, 'error': 'Something went wrong. Try again.'};
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user!.uid;

      try {
        final token = await NotificationService().getToken();
        if (token != null) {
          await _db.collection('users').doc(uid).update({'fcmToken': token});
          debugPrint('[Auth] FCM token saved for user: $uid');
        }
      } catch (fcmError) {
        debugPrint('[Auth] FCM token save failed (non-fatal): $fcmError');
      }

      final adminDoc = await _db.collection('admin_users').doc(uid).get();
      if (adminDoc.exists) {
        return {'success': true, 'role': 'admin', 'uid': uid};
      }

      final userDoc = await _db.collection('users').doc(uid).get();
      if (userDoc.exists) {
        final role = userDoc.data()?['role'] ?? 'user';
        return {'success': true, 'role': role, 'uid': uid};
      }

      return {'success': true, 'role': 'user', 'uid': uid};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _handleAuthError(e.code)};
    } catch (e) {
      debugPrint('[Auth] Unexpected error in login: $e');
      return {'success': false, 'error': 'Something went wrong. Try again.'};
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return null;
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  String _handleAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Login failed. Please check your details.';
    }
  }
}