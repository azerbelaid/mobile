import 'package:cloud_firestore/cloud_firestore.dart';

class Medication {
  const Medication({
    required this.id,
    required this.name,
    required this.dose,
    required this.times,
    this.instructions = '',
    this.notes = '',
    this.active = true,
  });

  final String id;
  final String name;
  final String dose;
  final List<String> times;
  final String instructions;
  final String notes;
  final bool active;

  factory Medication.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Medication(
      id: doc.id,
      name: data['name'] as String? ?? '',
      dose: data['dose'] as String? ?? '',
      times: List<String>.from(data['times'] ?? const <String>[]),
      instructions: data['instructions'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      active: data['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'dose': dose,
        'times': times,
        'instructions': instructions,
        'notes': notes,
        'active': active,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
