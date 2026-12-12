import 'package:flutter/material.dart';

import '../models/medication.dart';

class MedicationForm extends StatefulWidget {
  const MedicationForm({super.key, this.medication});

  final Medication? medication;

  @override
  State<MedicationForm> createState() => _MedicationFormState();
}

class _MedicationFormState extends State<MedicationForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _dose;
  late final TextEditingController _instructions;
  late final TextEditingController _notes;
  late List<TimeOfDay> _times;

  @override
  void initState() {
    super.initState();
    final item = widget.medication;
    _name = TextEditingController(text: item?.name ?? '');
    _dose = TextEditingController(text: item?.dose ?? '');
    _instructions = TextEditingController(text: item?.instructions ?? '');
    _notes = TextEditingController(text: item?.notes ?? '');
    _times = item?.times.map((value) {
          final parts = value.split(':');
          return TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 8,
            minute: int.tryParse(parts[1]) ?? 0,
          );
        }).toList() ??
        [const TimeOfDay(hour: 8, minute: 0)];
  }

  @override
  void dispose() {
    _name.dispose();
    _dose.dispose();
    _instructions.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) setState(() => _times.add(picked));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.medication == null ? 'Add medicine' : 'Edit medicine'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Medicine name'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Enter a name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dose,
                  decoration: const InputDecoration(
                      labelText: 'Dose (example: 1 tablet)'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Enter a dose' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _instructions,
                  decoration: const InputDecoration(
                      labelText: 'Instructions (optional)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notes,
                  decoration:
                      const InputDecoration(labelText: 'Notes (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Reminder times',
                      style: Theme.of(context).textTheme.titleSmall),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < _times.length; i++)
                      InputChip(
                        label: Text(_times[i].format(context)),
                        onDeleted: _times.length == 1
                            ? null
                            : () => setState(() => _times.removeAt(i)),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: const Text('Add time'),
                      onPressed: _addTime,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final item = Medication(
              id: widget.medication?.id ?? '',
              name: _name.text.trim(),
              dose: _dose.text.trim(),
              times: _times.map(_formatTime).toSet().toList()..sort(),
              instructions: _instructions.text.trim(),
              notes: _notes.text.trim(),
            );
            Navigator.pop(context, item);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
