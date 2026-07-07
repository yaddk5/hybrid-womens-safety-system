// lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/firestore_service.dart';
import '../sos/sos.dart';
import '../reporting/incident_reports.dart';
import '../map/view_map.dart';
import '../rating/rate_location.dart';
import '../setting/setting_screen.dart';
import '../setting/connect_device.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Profile Row
                    Row(
                      children: [
                        Container(
                          width: 46, height: 46,
                          decoration: BoxDecoration(color: AppColors.cardBox, shape: BoxShape.circle),
                          child: const Icon(Icons.person_rounded, color: AppColors.white, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Welcome',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            GestureDetector(
                              onTap: () {},
                              child: const Text('Manage profile',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // SOS Banner
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SosScreen())),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                        decoration: BoxDecoration(color: AppColors.sos, borderRadius: BorderRadius.circular(16)),
                        child: const Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: AppColors.white, size: 26),
                            SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Emergency SOS',
                                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.white, letterSpacing: -0.2)),
                                SizedBox(height: 2),
                                Text('Press to alert emergency contacts',
                                    style: TextStyle(fontSize: 12, color: Colors.white70)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Services
                    const Text('Services',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.3)),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.05,
                      children: [
                        _ServiceCard(icon: Icons.error_outline_rounded, label: 'Report Incident',
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportIncidentScreen()))),
                        _ServiceCard(icon: Icons.location_on_outlined, label: 'View Map',
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ViewMapScreen()))),
                        _ServiceCard(icon: Icons.star_outline_rounded, label: 'Rate Places',
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RateLocationScreen()))),
                        _ServiceCard(icon: Icons.groups_outlined, label: 'Find Resources', onTap: () {}),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Recent Posts — real Firestore data
                    const Text('See Recent Posts and Activities',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.2)),
                    const SizedBox(height: 12),

                    StreamBuilder<QuerySnapshot>(
                      stream: firestoreService.getRecentIncidents(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(color: AppColors.sos),
                          ));
                        }

                        final incidents = snapshot.data?.docs ?? [];

                        if (incidents.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Center(
                              child: Text('No recent incidents reported.',
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ),
                          );
                        }

                        return Column(
                          children: incidents.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final location = data['location'] ?? 'Unknown location';
                            final isAnonymous = data['isAnonymous'] ?? true;
                            return _RecentPostTile(
                              text: 'Incident reported at $location',
                              isIncident: true,
                            );
                          }).toList(),
                        );
                      },
                    ),

                    StreamBuilder<QuerySnapshot>(
                      stream: firestoreService.getRecentRatings(),
                      builder: (context, snapshot) {
                        final ratings = snapshot.data?.docs ?? [];
                        return Column(
                          children: ratings.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final location = data['location'] ?? 'Unknown location';
                            final rating = data['rating'] ?? 0;
                            return _RecentPostTile(
                              text: '$location rated $rating stars',
                              isIncident: false,
                            );
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Bottom Bar
            Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingScreen())),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.settings_outlined, color: AppColors.textSecondary, size: 26),
                        SizedBox(height: 4),
                        Text('Settings', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ConnectDeviceScreen())),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.watch_outlined, color: AppColors.textSecondary, size: 26),
                        SizedBox(height: 4),
                        Text('Connect device', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ServiceCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: AppColors.cardBox, borderRadius: BorderRadius.circular(18)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
              ),
              child: Icon(icon, color: AppColors.white, size: 24),
            ),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.white)),
          ],
        ),
      ),
    );
  }
}

class _RecentPostTile extends StatelessWidget {
  final String text;
  final bool isIncident;

  const _RecentPostTile({required this.text, required this.isIncident});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 10, height: 10,
            decoration: BoxDecoration(
              color: isIncident ? AppColors.sos : AppColors.safe,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}