// lib/screens/models/emergency_contact.dart

class EmergencyContact {
  final String id;
  final String name;
  final String relationship;
  final String phone;

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phone,
  });

  EmergencyContact copyWith({
    String? id,
    String? name,
    String? relationship,
    String? phone,
  }) {
    return EmergencyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      phone: phone ?? this.phone,
    );
  }
}
