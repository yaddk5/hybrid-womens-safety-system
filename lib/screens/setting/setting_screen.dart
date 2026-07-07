// lib/screens/setting/setting_screen.dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_services.dart';
import '../auth/login.dart';
import '../contacts/emergency_contacts.dart';
import 'connect_device.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  String _language = 'English';
  bool _locationAccess = true;
  bool _notifications = true;
  bool _privacyMode = false;
  final _authService = AuthService();

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Out',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style:
            ElevatedButton.styleFrom(backgroundColor: AppColors.sos),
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

  void _showLanguagePicker() {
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
            const Text('Select Language',
                style:
                TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            ...['English', 'Kurdish (کوردی)'].map(
                  (lang) => ListTile(
                title: Text(lang),
                leading: Radio<String>(
                  value:
                  lang.contains('Kurdish') ? 'Kurdish' : lang,
                  groupValue: _language,
                  activeColor: AppColors.sos,
                  onChanged: (v) {
                    setState(() => _language = v!);
                    Navigator.pop(context);
                  },
                ),
                onTap: () {
                  setState(() => _language =
                  lang.contains('Kurdish') ? 'Kurdish' : lang);
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Card
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.sos, AppColors.cardBox],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_rounded,
                          color: AppColors.white, size: 30),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'My Profile',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Manage your account',
                            style: TextStyle(
                                fontSize: 13, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        backgroundColor:
                        Colors.white.withValues(alpha: 0.2),
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Edit',
                          style: TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),

            // App Settings
            _SettingsSection(
              title: 'App Settings',
              children: [
                SettingsTile(
                  icon: Icons.language_outlined,
                  title: 'Language',
                  subtitle: _language,
                  onTap: _showLanguagePicker,
                ),
                SettingsTile(
                  icon: Icons.contacts_outlined,
                  title: 'Emergency Contacts',
                  subtitle: 'Manage your contacts',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) =>
                        const EmergencyContactsScreen()),
                  ),
                ),
                SettingsTile(
                  icon: Icons.wifi_outlined,
                  title: 'Connect Wearable Device',
                  subtitle: 'Pair your SOS device',
                  iconColor: const Color(0xFF2563EB),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const ConnectDeviceScreen()),
                  ),
                ),
              ],
            ),

            // Permissions
            _SettingsSection(
              title: 'Permissions',
              children: [
                SettingsTile(
                  icon: Icons.location_on_outlined,
                  title: 'Allow Location Access',
                  subtitle: _locationAccess ? 'Enabled' : 'Disabled',
                  iconColor: AppColors.safe,
                  trailing: Switch(
                    value: _locationAccess,
                    onChanged: (v) =>
                        setState(() => _locationAccess = v),
                  ),
                ),
                SettingsTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: _notifications ? 'Enabled' : 'Disabled',
                  iconColor: const Color(0xFFD97706),
                  trailing: Switch(
                    value: _notifications,
                    onChanged: (v) =>
                        setState(() => _notifications = v),
                  ),
                ),
              ],
            ),

            // Privacy & Safety
            _SettingsSection(
              title: 'Privacy & Safety',
              children: [
                SettingsTile(
                  icon: Icons.person_off_outlined,
                  title: 'Privacy Mode',
                  subtitle: _privacyMode
                      ? 'Anonymous by default'
                      : 'Standard privacy',
                  iconColor: AppColors.cardBox,
                  trailing: Switch(
                    value: _privacyMode,
                    onChanged: (v) =>
                        setState(() => _privacyMode = v),
                  ),
                ),
                SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () {},
                ),
                SettingsTile(
                  icon: Icons.info_outline,
                  title: 'About JIYAN',
                  subtitle: 'Version 1.0.0',
                  onTap: () => _showAboutDialog(context),
                ),
              ],
            ),

            // Log Out
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Log Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.sos,
                    side: const BorderSide(
                        color: AppColors.sos, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 60),
            const SizedBox(height: 14),
            const Text('JIYAN',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.sos)),
            const SizedBox(height: 4),
            const Text('Version 1.0.0',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            const Text(
              'A hybrid women\'s safety system for Kurdistan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'University of Kurdistan Hewlêr\n© 2026',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12, color: AppColors.textLight),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// Settings Section
class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection(
      {required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 2),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textLight,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(children: children),
            ),
          ),
        ],
      ),
    );
  }
}