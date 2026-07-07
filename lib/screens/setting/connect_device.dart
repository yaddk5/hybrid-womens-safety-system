// lib/screens/setting/connect_device.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ConnectDeviceScreen extends StatefulWidget {
  const ConnectDeviceScreen({super.key});

  @override
  State<ConnectDeviceScreen> createState() => _ConnectDeviceScreenState();
}

class _ConnectDeviceScreenState extends State<ConnectDeviceScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Wearable Device'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Status card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.sosLight,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: AppColors.sos.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.sosLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.wifi,
                        color: AppColors.sos, size: 38),
                  ),
                  const SizedBox(height: 14),
                  const Text('ESP32 WiFi Device',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 6),
                  const Text(
                    'The device connects via WiFi and sends\nalerts directly to the system.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // How it works
            const SectionHeader(title: 'How It Works'),
            const SizedBox(height: 12),
            _step('1', 'Power on device',
                'Connect the ESP32 to any USB power source. It connects to WiFi automatically.'),
            _step('2', 'Press the button',
                'When the physical button is pressed, the device sends an SOS alert directly to the system.'),
            _step('3', 'Alert received',
                'The SOS alert appears in Firestore instantly. Emergency contacts are notified.'),
            _step('4', 'Admin notified',
                'The admin dashboard shows the new active alert in real time.'),
            const SizedBox(height: 24),

            // Live alerts from device
            const SectionHeader(
                title: 'Recent Device Alerts',
                subtitle: 'SOS alerts from wearable device'),
            const SizedBox(height: 12),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('sos_alerts')
                  .where('triggeredVia', isEqualTo: 'device')
                  .orderBy('timestamp', descending: true)
                  .limit(5)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                          color: AppColors.sos),
                    ),
                  );
                }

                final alerts = snapshot.data?.docs ?? [];

                if (alerts.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.watch_outlined,
                            color: AppColors.textLight, size: 32),
                        SizedBox(height: 8),
                        Text('No device alerts yet',
                            style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500)),
                        SizedBox(height: 4),
                        Text(
                            'Press the button on your ESP32 device to test',
                            style: TextStyle(
                                color: AppColors.textLight,
                                fontSize: 12)),
                      ],
                    ),
                  );
                }

                return Column(
                  children: alerts.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final timestamp = data['timestamp'];
                    final status = data['status'] ?? 'Active';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: status == 'Active'
                                  ? AppColors.sos.withValues(alpha: 0.1)
                                  : AppColors.safe.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              status == 'Active'
                                  ? Icons.warning_rounded
                                  : Icons.check_circle_outline,
                              color: status == 'Active'
                                  ? AppColors.sos
                                  : AppColors.safe,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text('SOS from wearable device',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary)),
                                const SizedBox(height: 2),
                                Text(
                                  data['location'] ??
                                      'Location unavailable',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: status == 'Active'
                                  ? AppColors.sos.withValues(alpha: 0.1)
                                  : AppColors.safe.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: status == 'Active'
                                    ? AppColors.sos
                                    : AppColors.safe,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _step(String num, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
                color: AppColors.sosLight,
                borderRadius: BorderRadius.circular(8)),
            child: Center(
              child: Text(num,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.sos)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                Text(desc,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}