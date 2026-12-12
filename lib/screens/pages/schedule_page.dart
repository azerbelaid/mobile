import 'package:flutter/material.dart';

import '../../models/medication.dart';
import '../../services/medication_service.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Medication>>(
      stream: MedicationService.instance.watchMedications(),
      builder: (context, snapshot) {
        final entries = <({String time, Medication medication})>[];
        for (final medicine in snapshot.data ?? <Medication>[]) {
          if (!medicine.active) continue;
          for (final time in medicine.times) {
            entries.add((time: time, medication: medicine));
          }
        }
        entries.sort((a, b) => a.time.compareTo(b.time));

        return snapshot.connectionState == ConnectionState.waiting
            ? const Center(child: CircularProgressIndicator())
            : entries.isEmpty
                ? const Center(
                    child: Text('Your daily schedule will appear here.'))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Today’s reminders',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF172B4D),
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final entry in entries)
                        Card(
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5F5F2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.alarm,
                                color: Color(0xFF20A99A),
                              ),
                            ),
                            title: Text(
                              entry.medication.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(entry.medication.dose),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  entry.time,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF20A99A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                InkWell(
                                  onTap: () async {
                                    await MedicationService.instance.markTaken(
                                      entry.medication,
                                      entry.time,
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Dose recorded in history.'),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text(
                                    'Mark taken',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF52647A),
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
      },
    );
  }
}
