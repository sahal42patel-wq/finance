import 'package:flutter/material.dart';

import '../analytic/analytic_screen.dart';
import '../scan/scan_screen.dart';
import '../ai_assistant/chat_screen.dart'; // AI Chat
// import '../features/profile/profile_screen.dart'; // We'll use Settings for now
import '../settings/settings_screen.dart';
import 'widgets/home_tab.dart'; // Home Dashboard

import '../expenses/add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _getCurrentScreen(),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddExpenseScreen(),
                  ),
                );
              },
              backgroundColor: Theme.of(context).primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analytic',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'AI Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        backgroundColor:
            Theme.of(context).navigationBarTheme.backgroundColor ??
            Theme.of(context).colorScheme.surface,
        elevation: 0,
        indicatorColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }

  Widget _getCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return const HomeTab();
      case 1:
        return const AnalyticScreen();
      case 2:
        return ScanScreen(
          onCancel: () {
            setState(() {
              _currentIndex = 0; // Go back to Home
            });
          },
        );
      case 3:
        return const ChatScreen();
      case 4:
        return const SettingsScreen();
      default:
        return const HomeTab();
    }
  }
}
