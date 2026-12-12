import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 12),
        const CircleAvatar(
          radius: 42,
          backgroundColor: Color(0xFFE5F5F2),
          child: Icon(Icons.person, size: 42, color: Color(0xFF20A99A)),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(user?.email ?? 'My account',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF172B4D))),
        ),
        const SizedBox(height: 28),
        Card(
          child: Column(
            children: const [
              ListTile(
                leading: Icon(Icons.cloud_done_outlined),
                title: Text('Cloud sync'),
                subtitle: Text('Your medicines are stored in your Firebase account.'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.notifications_active_outlined),
                title: Text('Local reminders'),
                subtitle: Text('Reminders are scheduled on this device.'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Health note\n\nMediCare helps you organize reminders and record doses. '
              'It is not a medical device and does not replace advice from a doctor '
              'or pharmacist. Always follow your prescribed instructions.',
              style: TextStyle(height: 1.5, color: Color(0xFF65758B)),
            ),
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () async => AuthService.instance.signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}
