import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  static const Color teal = Color(0xFF00897B);
  static const Color navy = Color(0xFF263238);

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String title,
    required Stream<QuerySnapshot<Map<String, dynamic>>> stream,
  }) {
    return Expanded(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          final count = snapshot.data?.docs.length ?? 0;

          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(icon, color: teal, size: 32),
                const SizedBox(height: 12),
                Text(
                  snapshot.hasError ? '!' : '$count',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _menuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(18),
        leading: Icon(icon, color: teal, size: 30),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: navy,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F8),
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        title: const Text(
          'MediCare Admin',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Welcome, Admin!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Manage your MediCare application.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              _statCard(
                icon: Icons.people,
                title: 'Total Users',
                stream: db.collection('users').snapshots(),
              ),
              const SizedBox(width: 15),
              _statCard(
                icon: Icons.medication,
                title: 'Medicines',
                stream: db.collectionGroup('medications').snapshots(),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            'Management',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 15),
          _menuCard(
            context: context,
            icon: Icons.people_alt_outlined,
            title: 'Manage Users',
            subtitle: 'View registered user accounts',
            onTap: () => _openPage(
              context,
              const AdminUsersPage(),
            ),
          ),
          const SizedBox(height: 12),
          _menuCard(
            context: context,
            icon: Icons.medication_outlined,
            title: 'View Medicines',
            subtitle: 'See medicines saved by all users',
            onTap: () => _openPage(
              context,
              const AdminMedicinesPage(),
            ),
          ),
          const SizedBox(height: 12),
          _menuCard(
            context: context,
            icon: Icons.history,
            title: 'Dose History',
            subtitle: 'See recorded doses from all users',
            onTap: () => _openPage(
              context,
              const AdminHistoryPage(),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registered Users')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _AdminMessage(
              message: 'Unable to load users. Check Firestore permissions.',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          if (users.isEmpty) {
            return const _AdminMessage(
                message: 'No registered user profiles found.');
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index].data();
              final email = user['email']?.toString() ?? 'No email';
              final role = user['role']?.toString() ?? 'User';

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                  title: Text(email),
                  subtitle: Text('Role: $role'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AdminMedicinesPage extends StatelessWidget {
  const AdminMedicinesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Medicines')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collectionGroup('medications')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _AdminMessage(
              message: 'Unable to load medicines. Check Firestore permissions.',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final medicines = snapshot.data!.docs;

          if (medicines.isEmpty) {
            return const _AdminMessage(message: 'No medicines found.');
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: medicines.length,
            itemBuilder: (context, index) {
              final medicine = medicines[index].data();
              final name = medicine['name']?.toString() ?? 'Unnamed medicine';
              final dose = medicine['dose']?.toString() ?? 'Not specified';
              final owner =
                  medicines[index].reference.parent.parent?.id ?? 'Unknown';

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.medication),
                  ),
                  title: Text(name),
                  subtitle: Text('Dose: $dose\nUser ID: $owner'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AdminHistoryPage extends StatelessWidget {
  const AdminHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dose History')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance.collectionGroup('dose_logs').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _AdminMessage(
              message:
                  'Unable to load dose history. Check Firestore permissions.',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final logs = snapshot.data!.docs;

          if (logs.isEmpty) {
            return const _AdminMessage(message: 'No dose records found.');
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index].data();
              final name =
                  log['medicationName']?.toString() ?? 'Unknown medicine';
              final dose = log['dose']?.toString() ?? 'Not specified';
              final status = log['status']?.toString() ?? 'Unknown';
              final owner =
                  logs[index].reference.parent.parent?.id ?? 'Unknown';

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.history),
                  ),
                  title: Text(name),
                  subtitle: Text(
                    'Dose: $dose\nStatus: $status\nUser ID: $owner',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AdminMessage extends StatelessWidget {
  const _AdminMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
