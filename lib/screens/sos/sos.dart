// lib/screens/sos/sos.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../utils/app_theme.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen>
    with SingleTickerProviderStateMixin {
  static const int _countdownFrom = 5;
  final _firestoreService = FirestoreService();

  bool _isCounting = false;
  bool _isSent = false;
  int _secondsLeft = _countdownFrom;
  Timer? _timer;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _isCounting = true;
      _secondsLeft = _countdownFrom;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        _triggerSOS();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _cancelCountdown() {
    _timer?.cancel();
    setState(() {
      _isCounting = false;
      _secondsLeft = _countdownFrom;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('SOS alert cancelled'),
        backgroundColor: AppColors.cardBox,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<String> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return 'Location services disabled';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return 'Location permission denied';
        }
      }
      if (permission == LocationPermission.deniedForever) {
        return 'Location permission permanently denied';
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
      return 'Lat: ${position.latitude.toStringAsFixed(5)}, '
          'Lng: ${position.longitude.toStringAsFixed(5)}';
    } catch (e) {
      debugPrint('Location error: $e');
      return 'Location unavailable';
    }
  }

  Future<void> _triggerSOS() async {
    setState(() {
      _isCounting = false;
      _isSent = true;
    });

    // Get location
    String locationString = 'Location unavailable';
    try {
      locationString = await _getCurrentLocation();
    } catch (e) {
      debugPrint('Location error: $e');
    }

    // Get contacts
    int contactCount = 0;
    List<String> contactTokens = [];
    try {
      final contacts = await _firestoreService.getMyContacts().first;
      contactCount = contacts.docs.length;
      contactTokens = await _firestoreService.getContactFCMTokens();
    } catch (e) {
      debugPrint('Contact error: $e');
    }

    // Write to Firestore
    await _firestoreService.sendSOS(
      location: locationString,
      triggeredVia: 'app',
      contactsNotified: contactCount,
    );

    // Send push notifications
    await NotificationService().sendSOSNotification(
      contactTokens: contactTokens,
      location: locationString,
      triggeredBy: 'JIYAN User',
      triggeredVia: 'mobile app',
    );
  }

  void _reset() {
    setState(() {
      _isSent = false;
      _secondsLeft = _countdownFrom;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isSent
          ? AppColors.sos
          : _isCounting
          ? AppColors.sosLight
          : AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              size: 18,
              color: _isSent ? AppColors.white : AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Emergency SOS',
            style: TextStyle(
              color: _isSent ? AppColors.white : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            )),
      ),
      body: SafeArea(child: _isSent ? _buildSentView() : _buildSOSView()),
    );
  }

  Widget _buildSOSView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          if (_isCounting)
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.sos.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(30),
                border:
                Border.all(color: AppColors.sos.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                          color: AppColors.sos, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  const Text('Sending in...',
                      style: TextStyle(
                          color: AppColors.sos,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                ],
              ),
            )
          else
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                  color: AppColors.cardBoxLight,
                  borderRadius: BorderRadius.circular(30)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shield_rounded,
                      color: AppColors.cardBox, size: 16),
                  SizedBox(width: 8),
                  Text('Ready to alert',
                      style: TextStyle(
                          color: AppColors.cardBox,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                ],
              ),
            ),
          const SizedBox(height: 40),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _pulseAnim,
                    builder: (context, child) => Transform.scale(
                      scale: _isCounting ? 1.0 : _pulseAnim.value,
                      child: child,
                    ),
                    child: GestureDetector(
                      onTap: _isCounting ? null : _startCountdown,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.sos
                                      .withValues(alpha: 0.08))),
                          Container(
                              width: 185,
                              height: 185,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.sos
                                      .withValues(alpha: 0.15))),
                          Container(
                            width: 155,
                            height: 155,
                            decoration: BoxDecoration(
                              color: AppColors.sos,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                    color: AppColors.sos
                                        .withValues(alpha: 0.45),
                                    blurRadius: 32,
                                    spreadRadius: 4,
                                    offset: const Offset(0, 8))
                              ],
                            ),
                            child: _isCounting
                                ? Center(
                                child: Text('$_secondsLeft',
                                    style: const TextStyle(
                                        fontSize: 56,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.white)))
                                : const Column(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Icon(Icons.sos_rounded,
                                    color: AppColors.white, size: 48),
                                SizedBox(height: 4),
                                Text('PRESS',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.white,
                                        letterSpacing: 3)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  if (_isCounting) ...[
                    const Text('Sending emergency alert to your contacts',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.sos)),
                    const SizedBox(height: 6),
                    const Text('with your current location',
                        style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary)),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _cancelCountdown,
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('Cancel Alert'),
                      ),
                    ),
                  ] else ...[
                    const Text(
                        'Press the button to send\nan emergency SOS alert',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            height: 1.5)),
                    const SizedBox(height: 8),
                    const Text(
                        'A 5-second countdown will begin.\nYou can cancel before it sends.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.5)),
                  ],
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.contacts_outlined,
                    color: AppColors.cardBox, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                      'Alert will be sent to your emergency contacts with your live location',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.4)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSentView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_outline,
                  color: AppColors.white, size: 54),
            ),
            const SizedBox(height: 28),
            const Text('SOS Alert Sent!',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                    letterSpacing: -0.5)),
            const SizedBox(height: 10),
            const Text('Emergency alert sent to your\ncontacts with your location…',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15,
                    color: Colors.white38,
                    height: 1.5)),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _reset,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.sos,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text("I'm Safe Now",
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}