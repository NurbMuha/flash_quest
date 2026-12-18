import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import 'discover_screen.dart';
import 'library_screen.dart';
import 'profile_screen.dart';

/// The main screen with a bottom navigation bar and 3 tabs.
///
/// This is a StatefulWidget because it remembers which tab is selected.
/// Tapping a tab calls setState(), which rebuilds the screen.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedTab = 0;

  void _openTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // When a card is studied on the Study screen, LibraryProvider calls
    // notifyListeners() and this badge updates automatically.
    final dueCount = context.watch<LibraryProvider>().totalDueCount;

    final tabs = [
      LibraryScreen(onBrowseDecks: () => _openTab(1)),
      const DiscoverScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: tabs[_selectedTab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: _openTab,
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: dueCount > 0,
              label: Text('$dueCount'),
              child: const Icon(Icons.style_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: dueCount > 0,
              label: Text('$dueCount'),
              child: const Icon(Icons.style),
            ),
            label: 'Library',
          ),
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
