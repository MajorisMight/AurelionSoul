import 'package:flutter/material.dart';

import '../features/home/home_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/journal/journal_screen.dart';
import '../features/resources/resources_screen.dart';
import '../features/settings/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const tabs = [
    _NavItem('Home', Icons.home_outlined),
    _NavItem('Progress', Icons.emoji_events_outlined),
    _NavItem('Journal', Icons.edit_outlined),
    _NavItem('Activities', Icons.local_activity),
    _NavItem('Settings', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          HomeScreen(),
          ProgressScreen(),
          JournalScreen(),
          ActivitiesScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: [
          for (final t in tabs)
            NavigationDestination(icon: Icon(t.icon), label: t.label),
        ],
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  const _NavItem(this.label, this.icon);
}


