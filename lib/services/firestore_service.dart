// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // INCIDENTS
  Future<bool> reportIncident({
    required String location,
    required String description,
    required String severity,
    required bool isAnonymous,
  }) async {
    try {
      await _db.collection('incidents').add({
        'userId': _uid ?? 'anonymous',
        'location': location,
        'description': description,
        'severity': severity,
        'isAnonymous': isAnonymous,
        'status': 'Pending',
        'timestamp': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('[Firestore] reportIncident error: $e');
      return false;
    }
  }

  Stream<QuerySnapshot> getRecentIncidents() {
    return _db
        .collection('incidents')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots();
  }

  Stream<QuerySnapshot> getAllIncidents() {
    return _db
        .collection('incidents')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<bool> updateIncidentStatus(String docId, String status) async {
    try {
      await _db.collection('incidents').doc(docId).update({
        'status': status,
      });
      return true;
    } catch (e) {
      debugPrint('[Firestore] updateIncidentStatus error: $e');
      return false;
    }
  }

  Future<bool> deleteIncident(String docId) async {
    try {
      await _db.collection('incidents').doc(docId).delete();
      return true;
    } catch (e) {
      debugPrint('[Firestore] deleteIncident error: $e');
      return false;
    }
  }

  // RATINGS
  Future<bool> rateLocation({
    required String location,
    required double rating,
    required String comment,
    required bool isAnonymous,
  }) async {
    try {
      await _db.collection('ratings').add({
        'userId': _uid ?? 'anonymous',
        'location': location,
        'rating': rating,
        'comment': comment,
        'isAnonymous': isAnonymous,
        'timestamp': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('[Firestore] rateLocation error: $e');
      return false;
    }
  }

  Stream<QuerySnapshot> getRecentRatings() {
    return _db
        .collection('ratings')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots();
  }

  // EMERGENCY CONTACTS

  Future<bool> saveContact({
    required String name,
    required String relationship,
    required String phone,
  }) async {
    try {
      // Look up the contact's UID by their phone number
      String? contactUid;
      try {
        final userSnapshot = await _db
            .collection('users')
            .where('phone', isEqualTo: phone.trim())
            .limit(1)
            .get();
        if (userSnapshot.docs.isNotEmpty) {
          contactUid = userSnapshot.docs.first.id;
        }
      } catch (e) {
        debugPrint('[Firestore] Could not look up contactId: $e');
      }

      await _db.collection('emergency_contacts').add({
        'userId': _uid,
        'name': name,
        'relationship': relationship,
        'phone': phone.trim(),
        'contactId': contactUid, // null if contact is not a registered user
        'isVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('[Firestore] saveContact error: $e');
      return false;
    }
  }

  Stream<QuerySnapshot> getMyContacts() {
    return _db
        .collection('emergency_contacts')
        .where('userId', isEqualTo: _uid)
        .snapshots();
  }

  Future<bool> deleteContact(String docId) async {
    try {
      await _db.collection('emergency_contacts').doc(docId).delete();
      return true;
    } catch (e) {
      debugPrint('[Firestore] deleteContact error: $e');
      return false;
    }
  }

  Future<bool> updateContact({
    required String docId,
    required String name,
    required String relationship,
    required String phone,
  }) async {
    try {
      await _db.collection('emergency_contacts').doc(docId).update({
        'name': name,
        'relationship': relationship,
        'phone': phone,
      });
      return true;
    } catch (e) {
      debugPrint('[Firestore] updateContact error: $e');
      return false;
    }
  }

  // SOS ALERTS
  Future<bool> sendSOS({
    required String location,
    required String triggeredVia,
    required int contactsNotified,
  }) async {
    try {
      debugPrint('[SOS] Attempting to write to Firestore...');
      debugPrint('[SOS] userId: $_uid');
      await _db.collection('sos_alerts').add({
        'userId': _uid,
        'location': location,
        'status': 'Active',
        'contactsNotified': contactsNotified,
        'triggeredVia': triggeredVia,
        'timestamp': FieldValue.serverTimestamp(),
      });
      debugPrint('[SOS] Successfully written to Firestore!');
      return true;
    } catch (e) {
      debugPrint('[SOS] Firestore write error: $e');
      return false;
    }
  }

  Stream<QuerySnapshot> getAllSOSAlerts() {
    return _db
        .collection('sos_alerts')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<bool> updateSOSStatus(String docId, String status) async {
    try {
      await _db.collection('sos_alerts').doc(docId).update({
        'status': status,
      });
      return true;
    } catch (e) {
      debugPrint('[Firestore] updateSOSStatus error: $e');
      return false;
    }
  }

  // DASHBOARD STATS (admin)
  Future<Map<String, int>> getAdminStats() async {
    try {
      final incidents = await _db.collection('incidents').count().get();
      final alerts = await _db.collection('sos_alerts').count().get();
      final users = await _db.collection('users').count().get();
      final ratings = await _db.collection('ratings').count().get();

      return {
        'incidents': incidents.count ?? 0,
        'alerts': alerts.count ?? 0,
        'users': users.count ?? 0,
        'ratings': ratings.count ?? 0,
      };
    } catch (e) {
      debugPrint('[Firestore] getAdminStats error: $e');
      return {
        'incidents': 0,
        'alerts': 0,
        'users': 0,
        'ratings': 0,
      };
    }
  }

  // FCM TOKENS
  Future<void> saveFCMToken(String token) async {
    try {
      if (_uid == null) return;
      await _db.collection('users').doc(_uid).update({
        'fcmToken': token,
      });
      debugPrint('[FCM] Token saved to Firestore');
    } catch (e) {
      debugPrint('[FCM] Failed to save token: $e');
    }
  }

  // Gets FCM tokens for the current user's emergency contacts
  Future<List<String>> getContactFCMTokens() async {
    try {
      final contactsSnapshot = await _db
          .collection('emergency_contacts')
          .where('userId', isEqualTo: _uid)
          .get();

      final List<String> tokens = [];

      for (final contact in contactsSnapshot.docs) {
        final phone = contact.data()['phone'] as String?;
        if (phone == null) continue;

        final userSnapshot = await _db
            .collection('users')
            .where('phone', isEqualTo: phone)
            .limit(1)
            .get();

        if (userSnapshot.docs.isNotEmpty) {
          final token =
          userSnapshot.docs.first.data()['fcmToken'] as String?;
          if (token != null && token.isNotEmpty) {
            tokens.add(token);
          }
        }
      }

      return tokens;
    } catch (e) {
      debugPrint('[FCM] Error getting contact tokens: $e');
      return [];
    }
  }

  // Gets FCM tokens for contacts belonging to ANY user UID
  // Used by the hardware SOS listener in main.dart
  Future<List<String>> getContactFCMTokensByUid(String senderUid) async {
    try {
      final contactsSnapshot = await _db
          .collection('emergency_contacts')
          .where('userId', isEqualTo: senderUid)
          .get();

      final List<String> tokens = [];

      for (final contact in contactsSnapshot.docs) {
        final data = contact.data();
        final contactId = data['contactId'] as String?;
        final phone = (data['phone'] as String?)?.trim();

        DocumentSnapshot<Map<String, dynamic>>? userDoc;

        // Prefer contactId (guaranteed unique) when available
        if (contactId != null && contactId.isNotEmpty) {
          final doc = await _db.collection('users').doc(contactId).get();
          if (doc.exists) {
            userDoc = doc;
            debugPrint('[FCM] Matched contact by contactId: $contactId');
          }
        }

        // Fall back to phone number matching only if contactId is missing
        if (userDoc == null && phone != null && phone.isNotEmpty) {
          final userSnapshot = await _db
              .collection('users')
              .where('phone', isEqualTo: phone)
              .limit(1)
              .get();
          if (userSnapshot.docs.isNotEmpty) {
            userDoc = userSnapshot.docs.first;
            debugPrint('[FCM] Matched contact by phone fallback: $phone');
          }
        }

        if (userDoc != null) {
          final token = userDoc.data()?['fcmToken'] as String?;
          if (token != null && token.isNotEmpty) {
            tokens.add(token);
          }
        }
      }

      debugPrint(
          '[FCM] Found ${tokens.length} contact token(s) for uid: $senderUid');
      return tokens;
    } catch (e) {
      debugPrint('[FCM] Error getting contact tokens by uid: $e');
      return [];
    }
  }
}