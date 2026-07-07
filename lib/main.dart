// lib/main.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'services/notification_service.dart';
import 'services/firestore_service.dart';
import 'utils/app_theme.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await NotificationService().initialize();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const JiyanApp());
}

class JiyanApp extends StatefulWidget {
  const JiyanApp({super.key});

  @override
  State<JiyanApp> createState() => _JiyanAppState();
}

class _JiyanAppState extends State<JiyanApp> {
  StreamSubscription<QuerySnapshot>? _hardwareSOSSubscription;
  StreamSubscription<User?>? _authSubscription;
  final Set<String> _handledSOSDocIds = {};

  @override
  void initState() {
    super.initState();
    _authSubscription =
        FirebaseAuth.instance.authStateChanges().listen((user) {
          if (user != null) {
            _startHardwareSOSListener();
          } else {
            _stopHardwareSOSListener();
          }
        });
  }

  @override
  void dispose() {
    _stopHardwareSOSListener();
    _authSubscription?.cancel();
    super.dispose();
  }

  void _stopHardwareSOSListener() {
    _hardwareSOSSubscription?.cancel();
    _hardwareSOSSubscription = null;
    _handledSOSDocIds.clear();
    debugPrint('[HardwareSOS] Listener stopped and cache cleared');
  }

  void _startHardwareSOSListener() {
    _hardwareSOSSubscription?.cancel();

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      debugPrint('[HardwareSOS] No user logged in - listener not started');
      return;
    }

    debugPrint('[HardwareSOS] ===== LISTENER ATTACHED =====');
    debugPrint('[HardwareSOS] Current user UID: ${currentUser.uid}');

    _hardwareSOSSubscription = FirebaseFirestore.instance
        .collection('sos_alerts')
        .snapshots()
        .listen((snapshot) async {
      final loggedInUser = FirebaseAuth.instance.currentUser;
      if (loggedInUser == null) return;

      final currentUid = loggedInUser.uid;

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final docId = doc.id;
        final triggeredVia = data['triggeredVia'] as String?;
        final status = data['status'] as String?;
        final sosSenderUid = data['userId'] as String?;
        final timestamp = data['timestamp'] as Timestamp?;

        // Skip already handled alerts
        if (_handledSOSDocIds.contains(docId)) continue;

        // Skip stale alerts — prevents replay if the app is closed and
        // reopened while an old alert is still marked 'Active' in Firestore.
        // 60 seconds is enough time to cover normal processing delay
        // (GPS fetch + Firestore write + FCM dispatch) without allowing
        // an old alert to resurface as if it were new.
        if (timestamp != null) {
          final timeDiff = DateTime.now().difference(timestamp.toDate());
          if (timeDiff.inSeconds > 60) {
            debugPrint('[HardwareSOS] Alert older than 60s, skipping: $docId');
            _handledSOSDocIds.add(docId);
            continue;
          }
        }

        // Only process hardware device alerts that are active
        if (triggeredVia != 'device' || status != 'Active') continue;

        // Skip if no sender UID
        if (sosSenderUid == null) {
          _handledSOSDocIds.add(docId);
          continue;
        }

        debugPrint('[HardwareSOS] ✅ Valid hardware SOS: $docId');
        debugPrint('[HardwareSOS] Sender: $sosSenderUid | Me: $currentUid');

        // ── SENDER PHONE: get GPS, update Firestore, then send FCM ──────────
        // Only the sender's phone does all the work. This guarantees the
        // GPS is written BEFORE the FCM notification is sent, so the
        // notification body always contains the real coordinates.
        if (currentUid == sosSenderUid) {
          debugPrint('[HardwareSOS] 🎯 I am the sender — getting GPS and sending FCM');
          _handledSOSDocIds.add(docId);
          String finalLocation = 'Location unavailable';

          // Step 1 — Get GPS coordinates
          try {
            bool serviceEnabled =
            await Geolocator.isLocationServiceEnabled();
            if (serviceEnabled) {
              LocationPermission permission =
              await Geolocator.checkPermission();
              if (permission == LocationPermission.denied) {
                permission = await Geolocator.requestPermission();
              }

              if (permission == LocationPermission.whileInUse ||
                  permission == LocationPermission.always) {
                final position = await Geolocator.getCurrentPosition(
                  desiredAccuracy: LocationAccuracy.high,
                  timeLimit: const Duration(seconds: 10),
                );
                finalLocation =
                '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
                debugPrint('[HardwareSOS] ✅ GPS: $finalLocation');
              } else {
                debugPrint('[HardwareSOS] ❌ Location permission denied');
              }
            } else {
              debugPrint('[HardwareSOS] ❌ Location services disabled');
            }
          } catch (e) {
            debugPrint('[HardwareSOS] ⚠️ GPS error: $e');
          }

          // Step 2 — Write GPS to Firestore
          try {
            await FirebaseFirestore.instance
                .collection('sos_alerts')
                .doc(docId)
                .update({'location': finalLocation});
            debugPrint('[HardwareSOS] ✅ Firestore location updated: $finalLocation');
          } catch (e) {
            debugPrint('[HardwareSOS] ⚠️ Failed to update Firestore location: $e');
          }

          // Step 3 — Send FCM notification with the real GPS location
          // The sender's phone sends FCM so the location is guaranteed fresh
          try {
            final firestoreService = FirestoreService();
            final contactTokens =
            await firestoreService.getContactFCMTokensByUid(sosSenderUid);

            debugPrint('[HardwareSOS] Sending FCM to ${contactTokens.length} contact(s)');

            if (contactTokens.isNotEmpty) {
              await NotificationService().sendHardwareSOSNotification(
                contactTokens: contactTokens,
                location: finalLocation,
              );
              debugPrint('[HardwareSOS] ✅ FCM sent with location: $finalLocation');

              // Update contactsNotified count
              await FirebaseFirestore.instance
                  .collection('sos_alerts')
                  .doc(docId)
                  .update({'contactsNotified': contactTokens.length});
            } else {
              debugPrint('[HardwareSOS] ⚠️ No FCM tokens found');
            }
          } catch (e) {
            debugPrint('[HardwareSOS] ⚠️ FCM send error: $e');
          }

          return; // Sender is done, no further processing needed
        }

        // ── RECEIVER PHONE: do nothing here ─────────────────────────────────
        // The receiver gets notified via FCM push sent by the sender above.
        // No action needed on the receiver side — the FCM push arrives
        // automatically even if the app is in the background or closed.
        debugPrint('[HardwareSOS] 📱 I am a receiver — FCM push will arrive from sender');
        _handledSOSDocIds.add(docId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JIYAN',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const SplashScreen(),
    );
  }
}