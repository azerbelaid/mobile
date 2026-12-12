import 'package:flutter/material.dart';

import '../../models/medication.dart';
import '../../services/medication_service.dart';
import '../../services/notification_service.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Medication>>(
      stream: MedicationService.instance.watchMedications(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        NotificationService.instance.refresh(items);
        final active = items.where((item) => item.active).length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF20A99A), Color(0xFF167E83)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('A healthier routine starts here',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 10),
                  const Text('Stay on track.\nOne dose at a time.',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          height: 1.2,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.white),
                      const SizedBox(width: 8),
                      Text('$active active medicines',
                          style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.medication_rounded,
                    value: '${items.length}',
                    label: 'Medicines',
                    color: const Color(0xFFE5F5F2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.alarm_rounded,
                    value: '${items.fold<int>(0, (sum, item) => sum + item.times.length)}',
                    label: 'Daily reminders',
                    color: const Color(0xFFFFF1E4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Your medicines',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172B4D))),
            const SizedBox(height: 10),
            if (snapshot.connectionState == ConnectionState.waiting)
              const Center(child: CircularProgressIndicator())
            else if (items.isEmpty)
              const _EmptyState()
            else
              ...items.take(4).map((item) => Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE5F5F2),
                        child: Icon(Icons.medication, color: Color(0xFF20A99A)),
                      ),
                      title: Text(item.name,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${item.dose} • ${item.times.join(', ')}'),
                      trailing: Icon(
                        item.active ? Icons.notifications_active : Icons.pause,
                        color: const Color(0xFF20A99A),
                      ),
                    ),
                  )),
            const SizedBox(height: 14),
            const Text(
              'Reminder tip: keep your schedule up to date. Follow the instructions '
              'provided by your healthcare professional.',
              style: TextStyle(color: Color(0xFF7B8794), height: 1.4),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: const Color(0xFF172B4D))),
            const SizedBox(height: 14),
            Text(value,
                style:
                    const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(color: Color(0xFF7B8794))),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.medication_outlined,
                size: 42, color: Color(0xFF20A99A)),
            SizedBox(height: 10),
            Text('No medicines yet',
                style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 4),
            Text('Add your first medicine from the Medicines tab.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF7B8794))),
          ],
        ),
      ),
    );
  }
}
