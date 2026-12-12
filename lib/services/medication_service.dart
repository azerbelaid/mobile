import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/medication.dart';

class MedicationService {
  MedicationService._();
  static final MedicationService instance = MedicationService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _medications {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('medications');
  }

  CollectionReference<Map<String, dynamic>> get _logs {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('dose_logs');
  }

  Stream<List<Medication>> watchMedications() {
    return _medications.orderBy('name').snapshots().map(
          (snapshot) => snapshot.docs.map(Medication.fromDoc).toList(),
        );
  }

  Future<void> saveMedication(Medication medication) async {
    if (medication.id.isEmpty) {
      await _medications.add(medication.toMap());
    } else {
      await _medications.doc(medication.id).set(
            medication.toMap(),
            SetOptions(merge: true),
          );
    }
  }

  Future<void> deleteMedication(String id) => _medications.doc(id).delete();

  Future<void> markTaken(Medication medication, String time) async {
    await _logs.add({
      'medicationId': medication.id,
      'medicationName': medication.name,
      'dose': medication.dose,
      'scheduledTime': time,
      'status': 'taken',
      'takenAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchLogs() {
    return _logs.orderBy('takenAt', descending: true).limit(100).snapshots();
  }
}
