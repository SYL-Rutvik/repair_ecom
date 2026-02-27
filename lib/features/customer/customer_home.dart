import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

// Import your tab screens
import 'screens/dashboard_tab.dart';
import 'screens/my_requests_tab.dart';
import 'screens/shop_tab.dart';
import 'screens/profile_page.dart';

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  // Current index for the Bottom Navigation Bar
  int _currentIndex = 0;

  // List of screens corresponding to the navigation items
  final List<Widget> _pages = [
    const DashboardTab(), // Index 0
    const MyRequestsTab(), // Index 1
    const ShopTab(), // Index 2
    const ProfilePage(), // Index 3
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // We use IndexedStack so that the state of each page
      // (like scroll position) is preserved when switching tabs.
      body: IndexedStack(index: _currentIndex, children: _pages),

      // Material 3 Navigation Bar
      bottomNavigationBar: NavigationBar(
        elevation: 10,
        backgroundColor: const Color(0xFF0F172A), // Matching your Dark Theme
        indicatorColor: const Color(0xFF2563EB).withOpacity(0.2),
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        // Using LucideIcons to match your Repair Wizard style
        destinations: const [
          NavigationDestination(
            icon: Icon(LucideIcons.home, color: Colors.white60),
            selectedIcon: Icon(LucideIcons.home, color: Color(0xFF2563EB)),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.clipboardList, color: Colors.white60),
            selectedIcon: Icon(
              LucideIcons.clipboardList,
              color: Color(0xFF2563EB),
            ),
            label: 'Requests',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.shoppingBag, color: Colors.white60),
            selectedIcon: Icon(
              LucideIcons.shoppingBag,
              color: Color(0xFF2563EB),
            ),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.user, color: Colors.white60),
            selectedIcon: Icon(LucideIcons.user, color: Color(0xFF2563EB)),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
