// lib/screens/reporting/incident_reports.dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/firestore_service.dart';

class ReportIncidentScreen extends StatefulWidget {
  const ReportIncidentScreen({super.key});

  @override
  State<ReportIncidentScreen> createState() => _ReportIncidentScreenState();
}

class _ReportIncidentScreenState extends State<ReportIncidentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _severity = 'Medium';
  bool _isAnonymous = true;
  bool _isLoading = false;
  bool _submitted = false;

  final List<Map<String, dynamic>> _severityOptions = [
    {
      'label': 'Low',
      'desc': 'Minor concern',
      'color': AppColors.severityLow,
      'icon': Icons.arrow_downward_rounded,
    },
    {
      'label': 'Medium',
      'desc': 'Moderate risk',
      'color': AppColors.severityMedium,
      'icon': Icons.remove_rounded,
    },
    {
      'label': 'High',
      'desc': 'Serious danger',
      'color': AppColors.severityHigh,
      'icon': Icons.arrow_upward_rounded,
    },
  ];

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final firestoreService = FirestoreService();
    final success = await firestoreService.reportIncident(
      location: _locationController.text.trim(),
      description: _descriptionController.text.trim(),
      severity: _severity,
      isAnonymous: _isAnonymous,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        _submitted = success;
        if (!success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to submit. Try again.')),
          );
        }
      });
    }
  }

  void _reset() {
    _locationController.clear();
    _descriptionController.clear();
    setState(() {
      _severity = 'Medium';
      _isAnonymous = true;
      _submitted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Report Incident'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _submitted ? _buildSuccessView() : _buildFormView(),
    );
  }

  Widget _buildFormView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFCD34D)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.campaign_outlined, color: Color(0xFFD97706), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your report helps keep the community safe. All information is securely stored and reviewed by our team.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF92400E),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Location
            AppTextField(
              label: 'Location',
              hint: 'e.g. Ankawa, Erbil',
              controller: _locationController,
              prefixIcon: Icons.location_on_outlined,
              validator: (v) =>
              (v == null || v.isEmpty) ? 'Location is required' : null,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.my_location, size: 14),
                label: const Text('Use current location', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Description
            AppTextField(
              label: 'Description',
              hint: 'Describe what happened in detail…',
              controller: _descriptionController,
              maxLines: 4,
              validator: (v) =>
              (v == null || v.isEmpty) ? 'Description is required' : null,
            ),
            const SizedBox(height: 20),

            // Severity
            const Text(
              'Severity Level',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: _severityOptions.map((opt) {
                final isSelected = _severity == opt['label'];
                final color = opt['color'] as Color;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _severity = opt['label']),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(
                        right: opt['label'] != 'High' ? 8 : 0,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withOpacity(0.12)
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? color : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(opt['icon'] as IconData,
                              color: isSelected ? color : AppColors.textLight,
                              size: 18),
                          const SizedBox(height: 4),
                          Text(
                            opt['label'],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? color : AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            opt['desc'],
                            style: TextStyle(
                              fontSize: 10,
                              color: isSelected
                                  ? color.withOpacity(0.8)
                                  : AppColors.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Anonymous toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _isAnonymous
                          ? AppColors.primarySurface
                          : AppColors.divider,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _isAnonymous
                          ? Icons.person_off_outlined
                          : Icons.person_outline,
                      color: _isAnonymous
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Submit Anonymously',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Your identity will be kept hidden',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isAnonymous,
                    onChanged: (v) => setState(() => _isAnonymous = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            PrimaryButton(
              label: 'Submit Report',
              isLoading: _isLoading,
              onTap: _submit,
              icon: Icons.send_outlined,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.safe.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_outline,
                  color: AppColors.safe, size: 48),
            ),
            const SizedBox(height: 24),
            const Text(
              'Report Submitted!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Thank you for helping keep the community safe. Your report has been received and will be reviewed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 36),
            PrimaryButton(
              label: 'Submit Another Report',
              onTap: _reset,
              icon: Icons.add_circle_outline,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to Home'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
