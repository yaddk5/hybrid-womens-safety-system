// lib/screens/rating/rate_location.dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/placeholder.dart';
import '../../widgets/common_widgets.dart';
import '../../services/firestore_service.dart';

class RateLocationScreen extends StatefulWidget {
  const RateLocationScreen({super.key});

  @override
  State<RateLocationScreen> createState() => _RateLocationScreenState();
}

class _RateLocationScreenState extends State<RateLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _commentController = TextEditingController();
  double _rating = 0;
  bool _isAnonymous = true;
  bool _isLoading = false;
  bool _submitted = false;

  @override
  void dispose() {
    _locationController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a star rating')),
      );
      return;
    }
    setState(() => _isLoading = true);

    final firestoreService = FirestoreService();
    final success = await firestoreService.rateLocation(
      location: _locationController.text.trim(),
      rating: _rating,
      comment: _commentController.text.trim(),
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
    _commentController.clear();
    setState(() {
      _rating = 0;
      _isAnonymous = true;
      _submitted = false;
    });
  }

  String get _ratingLabel {
    if (_rating == 0) return 'Tap a star to rate';
    if (_rating <= 1) return 'Very Unsafe';
    if (_rating <= 2) return 'Unsafe';
    if (_rating <= 3) return 'Neutral';
    if (_rating <= 4) return 'Safe';
    return 'Very Safe';
  }

  Color get _ratingColor {
    if (_rating == 0) return AppColors.textLight;
    if (_rating <= 2) return AppColors.severityHigh;
    if (_rating <= 3) return AppColors.severityMedium;
    return AppColors.severityLow;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Rate a Location'),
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
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF9333EA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.star_rounded, color: Colors.amber, size: 28),
                  SizedBox(height: 8),
                  Text(
                    'Rate a Public Space',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Help other women know which places are safe',
                    style: TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Location field
            AppTextField(
              label: 'Location / Place Name',
              hint: 'e.g. Sami Abdulrahman Park, Erbil',
              controller: _locationController,
              prefixIcon: Icons.place_outlined,
              validator: (v) =>
              (v == null || v.isEmpty) ? 'Location is required' : null,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.my_location, size: 14),
                label: const Text('Use current location',
                    style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Star Rating
            const Text(
              'Safety Rating',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starValue = index + 1.0;
                      return GestureDetector(
                        onTap: () => setState(() => _rating = starValue),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 4),
                          child: Icon(
                            _rating >= starValue
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: _rating >= starValue
                                ? Colors.amber
                                : AppColors.border,
                            size: 44,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _ratingColor,
                    ),
                    child: Text(_ratingLabel),
                  ),
                  if (_rating > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${_rating.toInt()} / 5 stars',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textLight),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Safety label guide
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                children: [
                  _SafetyGuideRow(stars: 1, label: 'Very Unsafe', color: AppColors.severityHigh),
                  _SafetyGuideRow(stars: 2, label: 'Unsafe', color: AppColors.severityHigh),
                  _SafetyGuideRow(stars: 3, label: 'Neutral', color: AppColors.severityMedium),
                  _SafetyGuideRow(stars: 4, label: 'Safe', color: AppColors.severityLow),
                  _SafetyGuideRow(stars: 5, label: 'Very Safe', color: AppColors.severityLow, isLast: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Comment
            AppTextField(
              label: 'Additional Comment (Optional)',
              hint: 'Describe your experience at this location…',
              controller: _commentController,
              maxLines: 3,
            ),
            const SizedBox(height: 20),

            // Anonymous toggle
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          'Your name will not be shown publicly',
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
              label: 'Submit Rating',
              isLoading: _isLoading,
              onTap: _submit,
              icon: Icons.star_outlined,
            ),
            const SizedBox(height: 20),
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
                color: Colors.amber.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.star_rounded,
                  color: Colors.amber, size: 50),
            ),
            const SizedBox(height: 24),
            const Text(
              'Rating Submitted!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Thank you! Your rating helps update the safety map and informs the community.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 36),
            PrimaryButton(
              label: 'Rate Another Place',
              onTap: _reset,
              icon: Icons.add_location_alt_outlined,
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

class _SafetyGuideRow extends StatelessWidget {
  final int stars;
  final String label;
  final Color color;
  final bool isLast;

  const _SafetyGuideRow({
    required this.stars,
    required this.label,
    required this.color,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 6),
      child: Row(
        children: [
          Row(
            children: List.generate(
              stars,
                  (_) => const Icon(Icons.star_rounded,
                  color: Colors.amber, size: 14),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
                fontSize: 12, color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
