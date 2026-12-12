import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/medication_service.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: MedicationService.instance.watchLogs(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load dose history.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final logs = snapshot.data!.docs;
        if (logs.isEmpty) {
          return const Center(
            child: Text('No doses recorded yet.\nUse “Mark taken” in your schedule.',
                textAlign: TextAlign.center),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: logs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final data = logs[index].data();
            final timestamp = data['takenAt'] as Timestamp?;
            final date = timestamp?.toDate();
            return Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE5F5F2),
                  child: Icon(Icons.check, color: Color(0xFF20A99A)),
                ),
                title: Text(data['medicationName'] as String? ?? 'Medicine',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  '${data['dose'] ?? ''} • ${data['scheduledTime'] ?? ''}\n'
                  '${date == null ? 'Recently recorded' : date.toLocal().toString().substring(0, 16)}',
                ),
                isThreeLine: true,
                trailing: const Text('Taken',
                    style: TextStyle(
                        color: Color(0xFF20A99A),
                        fontWeight: FontWeight.w700)),
              ),
            );
          },
        );
      },
    );
  }
}
