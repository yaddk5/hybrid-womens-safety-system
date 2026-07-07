// lib/utils/placeholder_services.dart
// Placeholder functions — Firebase integration to be added in future iteration

import 'package:flutter/material.dart';

class PlaceholderServices {
  /// Sends SOS alert to emergency contacts with current location.
  /// TODO: Implement with Firebase, SMS, and GPS integration.
  static Future<void> sendSOS() async {
    await Future.delayed(const Duration(seconds: 1));
    debugPrint('[SOS] Emergency alert triggered. Sending to emergency contacts...');
  }

  /// Submits an incident report to the database.
  /// TODO: Implement with Firebase Firestore.
  static Future<void> reportIncident({
    required String location,
    required String description,
    required String severity,
    required bool isAnonymous,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    debugPrint('[REPORT] Incident reported: $severity at $location | Anonymous: $isAnonymous');
  }

  /// Submits a location rating.
  /// TODO: Implement with Firebase Firestore.
  static Future<void> rateLocation({
    required String location,
    required double rating,
    required String comment,
    required bool isAnonymous,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    debugPrint('[RATE] $location rated $rating/5 | Anonymous: $isAnonymous');
  }

  /// Initiates BLE pairing with wearable SOS device.
  /// TODO: Implement with flutter_blue_plus or similar BLE package.
  static Future<void> connectDevice() async {
    await Future.delayed(const Duration(seconds: 2));
    debugPrint('[DEVICE] Scanning for wearable SOS device via BLE...');
  }

  /// Creates a new user account.
  /// TODO: Implement with Firebase Auth.
  static Future<void> createAccount({
    required String name,
    required String phone,
    required String gender,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    debugPrint('[AUTH] Creating account for $name ($phone)');
  }

  /// Logs in an existing user.
  /// TODO: Implement with Firebase Auth.
  static Future<void> login({
    required String phone,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    debugPrint('[AUTH] Login attempt for $phone');
  }

  /// Saves a new emergency contact.
  /// TODO: Implement with Firebase Firestore.
  static Future<void> saveContact({
    required String name,
    required String relationship,
    required String phone,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    debugPrint('[CONTACTS] Saved: $name ($relationship) - $phone');
  }

  /// Logs out the current user.
  /// TODO: Implement with Firebase Auth.
  static Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    debugPrint('[AUTH] User logged out.');
  }
}
