// lib/screens/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_services.dart';
import '../auth/login.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _firestoreService = FirestoreService();
  final _authService = AuthService();
  Map<String, int> _stats = {
    'incidents': 0,
    'alerts': 0,
    'users': 0,
    'ratings': 0
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStats();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    final stats = await _firestoreService.getAdminStats();
    if (mounted) setState(() => _stats = stats);
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Out',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        content: const Text('Are you sure you want to log out?',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.sos),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await _authService.logout();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                  color: AppColors.sos, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.admin_panel_settings_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Admin Dashboard',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadStats,
            tooltip: 'Refresh stats',
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.sos),
            onPressed: _confirmLogout,
            tooltip: 'Log out',
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.sos,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.sos,
          labelStyle: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.sos_rounded, size: 18), text: 'SOS Alerts'),
            Tab(icon: Icon(Icons.report_outlined, size: 18), text: 'Reports'),
            Tab(icon: Icon(Icons.bar_chart_rounded, size: 18), text: 'Stats'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _SOSAlertsTab(firestoreService: _firestoreService),
          _ReportsTab(firestoreService: _firestoreService),
          _StatsTab(stats: _stats, onRefresh: _loadStats),
        ],
      ),
    );
  }
}

// ── SOS Alerts Tab ────────────────────────────────────────────────────────────
class _SOSAlertsTab extends StatelessWidget {
  final FirestoreService firestoreService;
  const _SOSAlertsTab({required this.firestoreService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: firestoreService.getAllSOSAlerts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.sos));
        }
        final alerts = snapshot.data?.docs ?? [];
        if (alerts.isEmpty) {
          return _emptyState(
              Icons.sos_rounded, 'No SOS Alerts', 'No alerts have been triggered yet.');
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: alerts.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final data = alerts[i].data() as Map<String, dynamic>;
            final docId = alerts[i].id;
            final status = data['status'] ?? 'Active';
            final isActive = status == 'Active';
            final triggeredVia = data['triggeredVia'] ?? 'app';
            final location = data['location'] ?? 'Unknown location';
            final timestamp = data['timestamp'] as Timestamp?;
            final timeStr = timestamp != null
                ? _formatTime(timestamp.toDate())
                : 'Unknown time';

            return Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isActive
                      ? AppColors.sos.withValues(alpha: 0.4)
                      : AppColors.border,
                  width: isActive ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.sos.withValues(alpha: 0.1)
                                : AppColors.safe.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isActive
                                ? Icons.warning_rounded
                                : Icons.check_circle_outline,
                            color: isActive ? AppColors.sos : AppColors.safe,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'SOS via ${triggeredVia == 'device' ? 'Wearable Device' : 'Mobile App'}',
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? AppColors.sos.withValues(alpha: 0.1)
                                          : AppColors.safe.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isActive
                                            ? AppColors.sos
                                            : AppColors.safe,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(location,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 2),
                              Text(timeStr,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textLight)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isActive)
                    Container(
                      decoration: const BoxDecoration(
                        border: Border(
                            top: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton.icon(
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('sos_alerts')
                                    .doc(docId)
                                    .update({'status': 'Resolved'});
                              },
                              icon: const Icon(Icons.check_circle_outline,
                                  size: 16, color: AppColors.safe),
                              label: const Text('Mark Resolved',
                                  style: TextStyle(
                                      color: AppColors.safe,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                          Container(
                              width: 1, height: 32, color: AppColors.border),
                          Expanded(
                            child: TextButton.icon(
                              onPressed: () =>
                                  _showAlertDetails(context, data, docId),
                              icon: const Icon(Icons.info_outline,
                                  size: 16, color: AppColors.sos),
                              label: const Text('Details',
                                  style: TextStyle(
                                      color: AppColors.sos,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAlertDetails(
      BuildContext context, Map<String, dynamic> data, String docId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('SOS Alert Details',
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _detailRow('Document ID', docId),
            _detailRow('User ID', data['userId'] ?? 'Unknown'),
            _detailRow('Location', data['location'] ?? 'Unknown'),
            _detailRow('Triggered Via', data['triggeredVia'] ?? 'Unknown'),
            _detailRow('Status', data['status'] ?? 'Unknown'),
            _detailRow('Contacts Notified',
                '${data['contactsNotified'] ?? 0}'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

// ── Reports Tab ───────────────────────────────────────────────────────────────
class _ReportsTab extends StatefulWidget {
  final FirestoreService firestoreService;
  const _ReportsTab({required this.firestoreService});

  @override
  State<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<_ReportsTab> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Pending', 'Reviewed', 'Resolved'].map((f) {
                final isActive = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.sos : AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: isActive ? AppColors.sos : AppColors.border),
                      ),
                      child: Text(f,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isActive
                                  ? Colors.white
                                  : AppColors.textSecondary)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: widget.firestoreService.getAllIncidents(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: AppColors.sos));
              }
              var docs = snapshot.data?.docs ?? [];
              if (_filter != 'All') {
                docs = docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  return data['status'] == _filter;
                }).toList();
              }
              if (docs.isEmpty) {
                return _emptyState(Icons.report_outlined, 'No Reports',
                    _filter == 'All'
                        ? 'No incidents have been reported yet.'
                        : 'No $_filter reports found.');
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  final docId = docs[i].id;
                  final status = data['status'] ?? 'Pending';
                  final severity = data['severity'] ?? 'Medium';
                  final isAnon = data['isAnonymous'] ?? false;

                  Color severityColor = AppColors.cardBox;
                  if (severity == 'High') severityColor = AppColors.sos;
                  if (severity == 'Low') severityColor = AppColors.safe;

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: severityColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                    color:
                                    severityColor.withValues(alpha: 0.3)),
                              ),
                              child: Text(severity,
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: severityColor)),
                            ),
                            const SizedBox(width: 8),
                            if (isAnon)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.divider,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text('Anonymous',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500)),
                              ),
                            const Spacer(),
                            _statusChip(status),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(data['location'] ?? 'Unknown',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          data['description'] ?? '',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textPrimary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _actionButton('Reviewed', AppColors.cardBox, docId),
                            const SizedBox(width: 8),
                            _actionButton('Resolved', AppColors.safe, docId),
                            const Spacer(),
                            GestureDetector(
                              onTap: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Delete Report'),
                                    content: const Text(
                                        'Remove this incident report?'),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.of(ctx).pop(false),
                                          child: const Text('Cancel')),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(true),
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.sos),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await widget.firestoreService
                                      .deleteIncident(docId);
                                }
                              },
                              child: const Icon(Icons.delete_outline,
                                  color: AppColors.sos, size: 20),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _actionButton(String label, Color color, String docId) {
    return GestureDetector(
      onTap: () async {
        await widget.firestoreService.updateIncidentStatus(docId, label);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color)),
      ),
    );
  }

  Widget _statusChip(String status) {
    Color color = AppColors.cardBox;
    if (status == 'Resolved') color = AppColors.safe;
    if (status == 'Pending') color = AppColors.sos;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(status,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color)),
    );
  }
}

// ── Stats Tab ─────────────────────────────────────────────────────────────────
class _StatsTab extends StatelessWidget {
  final Map<String, int> stats;
  final VoidCallback onRefresh;
  const _StatsTab({required this.stats, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('System Overview',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _StatCard(
                  label: 'Total Users',
                  value: '${stats['users'] ?? 0}',
                  icon: Icons.people_outline,
                  color: const Color(0xFF2563EB)),
              _StatCard(
                  label: 'SOS Alerts',
                  value: '${stats['alerts'] ?? 0}',
                  icon: Icons.sos_rounded,
                  color: AppColors.sos),
              _StatCard(
                  label: 'Incidents',
                  value: '${stats['incidents'] ?? 0}',
                  icon: Icons.report_outlined,
                  color: AppColors.cardBox),
              _StatCard(
                  label: 'Ratings',
                  value: '${stats['ratings'] ?? 0}',
                  icon: Icons.star_outline_rounded,
                  color: const Color(0xFFD97706)),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Refresh Statistics'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.sos,
                side: const BorderSide(color: AppColors.sos),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.label,
        required this.value,
        required this.icon,
        required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              Text(label,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────
Widget _emptyState(IconData icon, String title, String subtitle) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 48, color: AppColors.textLight),
        const SizedBox(height: 12),
        Text(title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        Text(subtitle,
            style: const TextStyle(
                fontSize: 13, color: AppColors.textSecondary)),
      ],
    ),
  );
}