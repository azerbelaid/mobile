import 'package:flutter/material.dart';

import 'pages/dashboard_page.dart';
import 'pages/history_page.dart';
import 'pages/medicines_page.dart';
import 'pages/profile_page.dart';
import 'pages/schedule_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _pages = [
    DashboardPage(),
    MedicinesPage(),
    SchedulePage(),
    HistoryPage(),
    ProfilePage(),
  ];

  static const _titles = [
    'Good day',
    'My medicines',
    'Daily schedule',
    'Dose history',
    'My profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index],
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.medication_outlined), label: 'Medicines'),
          NavigationDestination(
              icon: Icon(Icons.alarm_rounded), label: 'Schedule'),
          NavigationDestination(
              icon: Icon(Icons.history_rounded), label: 'History'),
          NavigationDestination(
              icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
