import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/firestore_service.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() => _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  final _firestoreService = FirestoreService();

  void _openAddContactSheet({DocumentSnapshot? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContactFormSheet(
        existing: existing,
        firestoreService: _firestoreService,
      ),
    );
  }

  void _deleteContact(String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Contact',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        content: const Text('Are you sure you want to remove this emergency contact?',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _firestoreService.deleteContact(docId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.sos),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddContactSheet(),
        backgroundColor: AppColors.sos,
        icon: const Icon(Icons.add, color: AppColors.white),
        label: const Text('Add Contact',
            style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.sosLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.sos.withValues(alpha: 0.3)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: AppColors.sos, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'When SOS is triggered, these contacts will receive your location and an emergency alert.',
                    style: TextStyle(fontSize: 13, color: AppColors.sos, height: 1.5),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestoreService.getMyContacts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.sos));
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error loading contacts: ${snapshot.error}',
                        style: const TextStyle(color: AppColors.textSecondary)),
                  );
                }

                final contacts = snapshot.data?.docs ?? [];

                if (contacts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(color: AppColors.sosLight, shape: BoxShape.circle),
                          child: const Icon(Icons.contacts_outlined, color: AppColors.sos, size: 36),
                        ),
                        const SizedBox(height: 16),
                        const Text('No emergency contacts',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        const Text('Add up to 4 contacts who will be\nnotified in an emergency',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: contacts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final doc = contacts[i];
                    final data = doc.data() as Map<String, dynamic>;
                    return _ContactTile(
                      name: data['name'] ?? '',
                      relationship: data['relationship'] ?? '',
                      phone: data['phone'] ?? '',
                      onEdit: () => _openAddContactSheet(existing: doc),
                      onDelete: () => _deleteContact(doc.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

//Contact Tile
class _ContactTile extends StatelessWidget {
  final String name;
  final String relationship;
  final String phone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ContactTile({
    required this.name,
    required this.relationship,
    required this.phone,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: AppColors.sosLight, shape: BoxShape.circle),
            child: Center(
              child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.sos)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(relationship, style: const TextStyle(fontSize: 12, color: AppColors.sos, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(phone, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const Icon(Icons.verified, color: AppColors.safe, size: 18),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textSecondary, size: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (v) {
              if (v == 'edit') onEdit();
              if (v == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit',
                  child: Row(children: [Icon(Icons.edit_outlined, size: 16, color: AppColors.sos), SizedBox(width: 8), Text('Edit')])),
              const PopupMenuItem(value: 'delete',
                  child: Row(children: [Icon(Icons.delete_outline, size: 16, color: AppColors.sos), SizedBox(width: 8), Text('Remove', style: TextStyle(color: AppColors.sos))])),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Contact Form Bottom Sheet ────────────────────────────────────────────────
class _ContactFormSheet extends StatefulWidget {
  final DocumentSnapshot? existing;
  final FirestoreService firestoreService;

  const _ContactFormSheet({this.existing, required this.firestoreService});

  @override
  State<_ContactFormSheet> createState() => _ContactFormSheetState();
}

class _ContactFormSheetState extends State<_ContactFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  String? _selectedRelationship;
  bool _isSaving = false;

  final List<String> _relationships = [
    'Mother', 'Father', 'Sister', 'Brother', 'Friend', 'Colleague', 'Partner', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    final data = widget.existing?.data() as Map<String, dynamic>?;
    _nameCtrl = TextEditingController(text: data?['name'] ?? '');
    _phoneCtrl = TextEditingController(text: data?['phone'] ?? '');
    _selectedRelationship = data?['relationship'];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRelationship == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a relationship')),
      );
      return;
    }

    setState(() => _isSaving = true);

    if (widget.existing != null) {
      await widget.firestoreService.updateContact(
        docId: widget.existing!.id,
        name: _nameCtrl.text.trim(),
        relationship: _selectedRelationship!,
        phone: _phoneCtrl.text.trim(),
      );
    } else {
      await widget.firestoreService.saveContact(
        name: _nameCtrl.text.trim(),
        relationship: _selectedRelationship!,
        phone: _phoneCtrl.text.trim(),
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text(widget.existing != null ? 'Edit Contact' : 'Add Emergency Contact',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            const SizedBox(height: 20),

            AppTextField(
              label: 'Full Name', hint: 'Contact full name',
              controller: _nameCtrl, prefixIcon: Icons.person_outline,
              validator: (v) => (v == null || v.isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Relationship',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedRelationship,
                  hint: const Text('Select relationship'),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.people_outline, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.sos, width: 2)),
                    filled: true, fillColor: AppColors.white,
                  ),
                  items: _relationships.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                  onChanged: (v) => setState(() => _selectedRelationship = v),
                ),
              ],
            ),
            const SizedBox(height: 14),

            AppTextField(
              label: 'Phone Number', hint: '+964 750 000 0000',
              controller: _phoneCtrl, prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) => (v == null || v.isEmpty) ? 'Phone number is required' : null,
            ),
            const SizedBox(height: 20),

            PrimaryButton(
              label: widget.existing != null ? 'Save Changes' : 'Add Contact',
              isLoading: _isSaving,
              onTap: _save,
              icon: Icons.check_circle_outline,
            ),
          ],
        ),
      ),
    );
  }
}