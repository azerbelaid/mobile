import 'package:flutter/material.dart';

import '../../models/medication.dart';
import '../../services/medication_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/medication_form.dart';

class MedicinesPage extends StatelessWidget {
  const MedicinesPage({super.key});

  Future<void> _openForm(BuildContext context, [Medication? item]) async {
    final result = await showDialog<Medication>(
      context: context,
      builder: (_) => MedicationForm(medication: item),
    );
    if (result != null) {
      await MedicationService.instance.saveMedication(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Medication>>(
      stream: MedicationService.instance.watchMedications(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        NotificationService.instance.refresh(items);

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.add),
            label: const Text('Add medicine'),
          ),
          body: snapshot.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? const Center(
                      child: Text('No medicines added yet.\nTap “Add medicine” to begin.',
                          textAlign: TextAlign.center))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFE5F5F2),
                                child: Icon(Icons.medication,
                                    color: Color(0xFF20A99A)),
                              ),
                              title: Text(item.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  '${item.dose}\n${item.times.join('  •  ')}'
                                  '${item.instructions.isEmpty ? '' : '\n${item.instructions}'}',
                                ),
                              ),
                              isThreeLine: true,
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'edit') {
                                    await _openForm(context, item);
                                  } else if (value == 'delete') {
                                    await MedicationService.instance
                                        .deleteMedication(item.id);
                                  } else if (value == 'toggle') {
                                    await MedicationService.instance
                                        .saveMedication(Medication(
                                      id: item.id,
                                      name: item.name,
                                      dose: item.dose,
                                      times: item.times,
                                      instructions: item.instructions,
                                      notes: item.notes,
                                      active: !item.active,
                                    ));
                                  }
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                      value: 'edit', child: Text('Edit')),
                                  PopupMenuItem(
                                      value: 'toggle',
                                      child: Text(item.active
                                          ? 'Pause reminders'
                                          : 'Activate reminders')),
                                  const PopupMenuItem(
                                      value: 'delete', child: Text('Delete')),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
        );
      },
    );
  }
}
